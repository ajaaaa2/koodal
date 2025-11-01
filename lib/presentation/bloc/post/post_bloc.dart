// lib/presentation/bloc/post/post_bloc.dart
import 'dart:convert';
import 'package:flutter_application_1/core/services/auth_storage.dart';
import 'package:flutter_application_1/core/utils/constants.dart';
import 'package:flutter_application_1/data/models/post_model.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_event.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/data/models/comment_model.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  // --- 1. ADD HTTP CLIENT AND AUTH STORAGE ---
  final http.Client _httpClient = http.Client();
  final AuthStorage _authStorage = AuthStorage();
  
  List<PostModel> _posts = [];
  List<CommentModel> _comments = []; // Internal cache for comments

  PostBloc() : super(PostInitial()) {
    on<LoadPostsEvent>(_onLoadPosts);
    on<CreatePostEvent>(_onCreatePost);
    on<LikePostEvent>(_onLikePost);
    on<LoadCommentsEvent>(_onLoadComments);
    on<CommentPostEvent>(_onCommentPost);
  }

  // --- 2. REPLACE _onLoadPosts ---
  Future<void> _onLoadPosts(
      LoadPostsEvent event, Emitter<PostState> emit) async {
    emit(PostLoading());
    try {
      final token = await _authStorage.getToken();
      if (token == null) {
        emit(const PostError('Not authenticated'));
        return;
      }

      final response = await _httpClient.get(
        Uri.parse('${AppConstants.baseUrl}/posts'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final posts = data.map((postJson) => PostModel.fromJson(postJson)).toList();
        _posts = posts;
        emit(PostsLoaded(_posts));
      } else {
        emit(PostError(jsonDecode(response.body)['message'] ?? 'Failed to load posts'));
      }
    } catch (e) {
      emit(PostError(e.toString()));
    }
  }

  // --- 3. REPLACE _onCreatePost ---
  Future<void> _onCreatePost(
      CreatePostEvent event, Emitter<PostState> emit) async {
    emit(PostLoading());
    try {
      final token = await _authStorage.getToken();
      if (token == null) {
        emit(const PostError('Not authenticated'));
        return;
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${AppConstants.baseUrl}/posts'),
      );
      
      request.headers.addAll({'Authorization': 'Bearer $token'});
      request.fields['content'] = event.content;

      if (event.imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'media', // Backend expects 'media'
            event.imageFile!.path,
            contentType: MediaType('image', 'jpeg'), // Adjust as needed
          ),
        );
      }
      
      final response = await request.send();

      if (response.statusCode == 201) {
        emit(PostCreated());
        add(LoadPostsEvent()); // Refresh the feed
      } else {
        final responseBody = await response.stream.bytesToString();
        emit(PostError(jsonDecode(responseBody)['message'] ?? 'Failed to create post'));
      }
    } catch (e) {
      emit(PostError(e.toString()));
    }
  }

  // --- 4. REPLACE _onLikePost ---
  Future<void> _onLikePost(LikePostEvent event, Emitter<PostState> emit) async {
    // Optimistic UI update
    final List<PostModel> updatedPosts = _posts.map((post) {
      if (post.id == event.postId) {
        // Backend doesn't track *who* liked, just increments.
        // We'll toggle `isLiked` locally and update the count.
        final bool newIsLiked = !post.isLiked;
        final int newLikesCount = newIsLiked ? post.likesCount + 1 : post.likesCount - 1;
        
        // The backend *only* increments, it doesn't decrement.
        // For simplicity, we'll match the backend and only increment.
        // A real app would need a more complex backend.
        
        return post.copyWith(
          isLiked: true, // We'll just set it to true
          likesCount: post.likesCount + 1, // And increment
        );
      }
      return post;
    }).toList();

    _posts = updatedPosts;
    emit(PostsLoaded(_posts));

    // Call API in the background
    try {
      final token = await _authStorage.getToken();
      await _httpClient.post(
        Uri.parse('${AppConstants.baseUrl}/posts/${event.postId}/like'),
        headers: {'Authorization': 'Bearer $token'},
      );
      // We don't need to re-emit, the optimistic update is fine.
    } catch (e) {
      // If API fails, we could revert the state, but for now we'll just log.
      print('LikePostEvent failed: $e');
    }
  }

  // --- 5. REPLACE _onLoadComments ---
  Future<void> _onLoadComments(
    LoadCommentsEvent event,
    Emitter<PostState> emit,
  ) async {
    // This BLoC state is designed to show posts *and* comments.
    // Emit the current posts list first.
    emit(PostsLoaded(_posts));
    emit(CommentsLoading());
    try {
      // The backend's GET /api/posts already includes comments.
      // We'll find the post in our cached list.
      final post = _posts.firstWhere((p) => p.id == event.postId, orElse: () {
        // This should not happen if navigated from the feed
        throw Exception('Post not found in cache');
      });

      // Now, we need to get the *actual* comment data.
      // The `post` object only has the *count*.
      // We will re-fetch all posts (inefficient, but matches backend API)
      // and then extract the comments for *this* post.
      
      final token = await _authStorage.getToken();
      final response = await _httpClient.get(
        Uri.parse('${AppConstants.baseUrl}/posts'),
        headers: {'Authorization': 'Bearer $token'},
      );
      
      if (response.statusCode != 200) {
         emit(const CommentError('Failed to load comments'));
         return;
      }
      
      final List<dynamic> data = jsonDecode(response.body);
      final postJson = data.firstWhere((p) => p['id'].toString() == event.postId, orElse: () => null);

      if (postJson == null || postJson['Comments'] == null) {
        emit(const CommentsLoaded([])); // No comments
        return;
      }
      
      final List<dynamic> commentsData = postJson['Comments'];
      final comments = commentsData.map((json) => CommentModel.fromJson(json)).toList();
      _comments = comments; // Cache them
      
      emit(CommentsLoaded(comments));
    } catch (e) {
      emit(CommentError(e.toString()));
    }
  }

  // --- 6. REPLACE _onCommentPost ---
  Future<void> _onCommentPost(
    CommentPostEvent event,
    Emitter<PostState> emit,
  ) async {
    final currentState = state;
    String? currentUserId = await _authStorage.getUserId();
    String currentUserName = "You"; // Fallback
    
    // Get user's name from an already loaded post (a bit of a hack)
    if (_posts.isNotEmpty) {
       final authState = await _authStorage.getUserId();
       if(authState != null){
          // This is not reliable, but it's the best we can do
          // without a full 'ProfileBloc' lookup.
       }
    }

    // Optimistically update CommentsLoaded state
    if (currentState is CommentsLoaded) {
      final newComment = CommentModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        postId: event.postId,
        username: currentUserName, 
        avatarSeed: currentUserName,
        content: event.comment,
        timestamp: DateTime.now(),
      );
      
      final updatedComments = List<CommentModel>.from(currentState.comments)
        ..add(newComment);
      _comments = updatedComments;
      emit(CommentsLoaded(_comments));
    }

    // Optimistically update post count in the main feed
    final List<PostModel> updatedPosts = _posts.map((post) {
      if (post.id == event.postId) {
        return post.copyWith(
          commentsCount: post.commentsCount + 1,
        );
      }
      return post;
    }).toList();

    _posts = updatedPosts;
    emit(PostsLoaded(_posts));

    // Call API in background
    try {
      final token = await _authStorage.getToken();
      await _httpClient.post(
        Uri.parse('${AppConstants.baseUrl}/posts/${event.postId}/comment'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'commentText': event.comment, // Backend expects commentText
        }),
      );
      // Successfully posted, we could re-load comments to get the real one
      add(LoadCommentsEvent(event.postId));
    } catch (e) {
      emit(CommentError(e.toString()));
      // Revert state if needed
      if (currentState is CommentsLoaded) {
        emit(CommentsLoaded(currentState.comments));
      }
    }
  }
}