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
    on<LoadUserPostsEvent>(_onLoadUserPosts); // <-- ADD THIS
    on<CreatePostEvent>(_onCreatePost);
    on<LikePostEvent>(_onLikePost);
    on<LoadCommentsEvent>(_onLoadComments);
    on<CommentPostEvent>(_onCommentPost);
  }

  // --- 2. REPLACE _onLoadPosts ---
  Future<void> _onLoadPosts(
    LoadPostsEvent event,
    Emitter<PostState> emit,
  ) async {
    emit(PostLoading());
    try {
      final token = await _authStorage.getToken();
      if (token == null) {
        emit(const PostError('Not authenticated'));
        return;
      }

      // This endpoint gets the main feed for the logged-in user
      final response = await _httpClient.get(
        Uri.parse('${AppConstants.baseUrl}/posts'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final posts = data
            .map((postJson) => PostModel.fromJson(postJson))
            .toList();
        _posts = posts;
        emit(PostsLoaded(_posts));
      } else {
        emit(
          PostError(
            jsonDecode(response.body)['message'] ?? 'Failed to load posts',
          ),
        );
      }
    } catch (e) {
      emit(PostError(e.toString()));
    }
  }

  // --- ADD THIS NEW HANDLER ---
  Future<void> _onLoadUserPosts(
    LoadUserPostsEvent event,
    Emitter<PostState> emit,
  ) async {
    emit(PostLoading()); // Use the general loading state
    try {
      final token = await _authStorage.getToken();
      if (token == null) {
        emit(const PostError('Not authenticated'));
        return;
      }

      // This endpoint gets posts for a *specific* user
      final response = await _httpClient.get(
        Uri.parse('${AppConstants.baseUrl}/posts/user/${event.userId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final posts = data
            .map((postJson) => PostModel.fromJson(postJson))
            .toList();
        emit(UserPostsLoaded(posts)); // Emit the new state
      } else {
        emit(
          PostError(
            jsonDecode(response.body)['message'] ?? 'Failed to load user posts',
          ),
        );
      }
    } catch (e) {
      emit(PostError(e.toString()));
    }
  }
  // --- END OF NEW HANDLER ---

  // --- 3. REPLACE _onCreatePost ---
  Future<void> _onCreatePost(
    CreatePostEvent event,
    Emitter<PostState> emit,
  ) async {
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
        add(LoadPostsEvent()); // Refresh the main feed
      } else {
        final responseBody = await response.stream.bytesToString();
        emit(
          PostError(
            jsonDecode(responseBody)['message'] ?? 'Failed to create post',
          ),
        );
      }
    } catch (e) {
      emit(PostError(e.toString()));
    }
  }

  // --- 4. _onLikePost (with toggle fix) ---
  Future<void> _onLikePost(LikePostEvent event, Emitter<PostState> emit) async {
    bool isLiking = false; // Flag to track if we're liking or unliking
    bool originalIsLiked = false;
    int originalLikesCount = 0;

    // Optimistic UI update
    final List<PostModel> updatedPosts = _posts.map((post) {
      if (post.id == event.postId) {
        // Store original values for potential revert
        originalIsLiked = post.isLiked;
        originalLikesCount = post.likesCount;

        // Toggle the like status and update the count
        final bool newIsLiked = !post.isLiked;
        final int newLikesCount = newIsLiked
            ? post.likesCount + 1
            : (post.likesCount > 0
                  ? post.likesCount - 1
                  : 0); // Don't go below 0

        isLiking = newIsLiked; // Set our flag

        return post.copyWith(isLiked: newIsLiked, likesCount: newLikesCount);
      }
      return post;
    }).toList();

    _posts = updatedPosts;
    emit(PostsLoaded(_posts));

    // --- THIS LOGIC IS NOW FIXED ---
    // Call API in the background
    try {
      final token = await _authStorage.getToken();
      if (token == null) throw Exception('Not authenticated');

      final uri = Uri.parse(
        '${AppConstants.baseUrl}/posts/${event.postId}/like',
      );

      if (isLiking) {
        // --- This is a LIKE action ---
        await _httpClient.post(
          uri,
          headers: {'Authorization': 'Bearer $token'},
        );
      } else {
        // --- This is an UNLIKE action ---
        // (Assuming backend supports DELETE on the same endpoint for unlike)
        await _httpClient.delete(
          uri,
          headers: {'Authorization': 'Bearer $token'},
        );
      }
    } catch (e) {
      print('LikePostEvent failed: $e');
      // Reverting state:
      final List<PostModel> revertedPosts = _posts.map((post) {
        if (post.id == event.postId) {
          // Revert to original stored values
          return post.copyWith(
            isLiked: originalIsLiked,
            likesCount: originalLikesCount,
          );
        }
        return post;
      }).toList();
      _posts = revertedPosts;
      emit(PostsLoaded(_posts));
    }
  }

  // --- 5. THIS IS THE FIX ---
  Future<void> _onLoadComments(
    LoadCommentsEvent event,
    Emitter<PostState> emit,
  ) async {
    // Emit the current posts list first, so the PostCard can build.
    emit(PostsLoaded(_posts));
    emit(CommentsLoading()); // Show a spinner in the comment section
    try {
      final token = await _authStorage.getToken();
      if (token == null) {
        emit(const CommentError('Not authenticated'));
        return;
      }

      // Assumes your backend has: GET /api/posts/:postId/comments
      final response = await _httpClient.get(
        Uri.parse('${AppConstants.baseUrl}/posts/${event.postId}/comments'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> commentsData = jsonDecode(response.body);
        final comments = commentsData
            .map((json) => CommentModel.fromJson(json))
            .toList();
        _comments = comments; // Cache them

        emit(CommentsLoaded(comments));
      } else {
        emit(
          CommentError(
            jsonDecode(response.body)['message'] ?? 'Failed to load comments',
          ),
        );
      }
    } catch (e) {
      emit(CommentError(e.toString()));
    }
  }
  // --- END OF FIX ---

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
      if (authState != null) {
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
        avatarUrl: currentUserName,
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
        return post.copyWith(commentsCount: post.commentsCount + 1);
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
