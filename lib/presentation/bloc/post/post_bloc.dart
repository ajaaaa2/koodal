import 'package:flutter_application_1/data/models/post_model.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_event.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  PostBloc() : super(PostInitial()) {
    on<LoadPostsEvent>(_onLoadPosts);
    on<CreatePostEvent>(_onCreatePost);
    on<LikePostEvent>(_onLikePost);
    on<CommentPostEvent>(_onCommentPost);
  }

  Future<void> _onLoadPosts(LoadPostsEvent event, Emitter<PostState> emit) async {
    emit(PostLoading());
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final posts = [
        PostModel(
          id: '1',
          userId: 'user1',
          username: 'Oskar Kantee',
          content:
              'Just completed an intense core workout with the Companio fitness challenge!',
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
          likesCount: 156,
          commentsCount: 24,
          sharesCount: 8,
          isLiked: false,
        ),
        PostModel(
          id: '2',
          userId: 'user2',
          username: 'Elara Vance',
          content: 'Exploring new virtual worlds in Companio Gaming Hub!',
          imageUrl: 'https://picsum.photos/seed/picsum/400/300', // Example image
          timestamp: DateTime.now().subtract(const Duration(hours: 3)),
          likesCount: 245,
          commentsCount: 58,
          sharesCount: 12,
          isLiked: true,
        ),
        PostModel(
          id: '3',
          userId: 'user3',
          username: 'Dr. Aris Thorne',
          content: 'Fascinating discussion in the AI & Ethics group today!',
          timestamp: DateTime.now().subtract(const Duration(hours: 5)),
          likesCount: 98,
          commentsCount: 15,
          sharesCount: 5,
          isLiked: false,
        ),
      ];
      emit(PostsLoaded(posts));
    } catch (e) {
      emit(PostError(e.toString()));
    }
  }

  Future<void> _onCreatePost(CreatePostEvent event, Emitter<PostState> emit) async {
    // Show loading on the Create Post page, not the home page
    emit(PostLoading());
    try {
      String? newImageUrl;

      // 1. "Upload" image if it exists
      if (event.imageFile != null) {
        // In a real app:
        // newImageUrl = await _myApi.uploadImage(event.imageFile!);
        
        // Simulation:
        await Future.delayed(const Duration(seconds: 1));
        newImageUrl = 'https://picsum.photos/400/300'; // Fake URL
      }

      // 2. "Create" the post
      // In a real app:
      // await _myApi.createPost(content: event.content, imageUrl: newImageUrl);
      
      // Simulation:
      await Future.delayed(const Duration(seconds: 1));

      // 3. Emit success and reload the post list
      emit(PostCreated());
      add(LoadPostsEvent()); // <-- This reloads the feed
    } catch (e) {
      emit(PostError(e.toString()));
    }
  }

  Future<void> _onLikePost(LikePostEvent event, Emitter<PostState> emit) async {
    final currentState = state;
    if (currentState is PostsLoaded) {
      // Create a new list by mapping over the old one
      final List<PostModel> updatedPosts = currentState.posts.map((post) {
        if (post.id == event.postId) {
          // Return a *copy* of the post with the new values
          return post.copyWith(
            isLiked: !post.isLiked, // Toggle the like
            likesCount: post.isLiked
                ? post.likesCount - 1 // It was liked, so unlike it
                : post.likesCount + 1, // It was not liked, so like it
          );
        }
        return post;
      }).toList();

      // Emit the new state *immediately* with the updated list
      emit(PostsLoaded(updatedPosts));

      // Now, make the (simulated) API call in the background.
      try {
        await Future.delayed(const Duration(milliseconds: 500));
        // In a real app, if this API call fails, you
        // could re-emit the original `currentState` to
        // roll back the change.
      } catch (e) {
        // Handle API error
        emit(PostError(e.toString()));
      }
    }
  }

  Future<void> _onCommentPost(CommentPostEvent event, Emitter<PostState> emit) async {
    // This should also be optimistic
    final currentState = state;
    if (currentState is PostsLoaded) {
      final List<PostModel> updatedPosts = currentState.posts.map((post) {
        if (post.id == event.postId) {
          return post.copyWith(
            commentsCount: post.commentsCount + 1,
          );
        }
        return post;
      }).toList();

      // Emit immediately
      emit(PostsLoaded(updatedPosts));

      // Call API in background
      try {
        await Future.delayed(const Duration(milliseconds: 500));
        // API call to post comment
      } catch (e) {
        emit(PostError(e.toString()));
      }
    }
  }
}