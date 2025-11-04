// lib/presentation/bloc/post/post_state.dart
import 'package:equatable/equatable.dart';
import 'package:flutter_application_1/data/models/post_model.dart';
// --- ADD THIS IMPORT ---
import 'package:flutter_application_1/data/models/comment_model.dart';

abstract class PostState extends Equatable {
  const PostState();

  @override
  List<Object> get props => [];
}

class PostInitial extends PostState {}

class PostLoading extends PostState {}

class PostsLoaded extends PostState {
  final List<PostModel> posts;
  const PostsLoaded(this.posts);

  @override
  List<Object> get props => [posts];
}

// --- ADD THIS NEW STATE ---
// This will hold the posts for a specific user's profile page
class UserPostsLoaded extends PostState {
  final List<PostModel> posts;
  const UserPostsLoaded(this.posts);

  @override
  List<Object> get props => [posts];
}
// --- END NEW STATE ---

class PostCreated extends PostState {}

class PostLiked extends PostState {} // This state isn't used

class PostError extends PostState {
  final String message;
  const PostError(this.message);

  @override
  List<Object> get props => [message];
}

// --- ADD THESE NEW STATES ---

// This state will show a loading spinner in the comment section
class CommentsLoading extends PostState {}

// This state holds the list of comments for the post
class CommentsLoaded extends PostState {
  final List<CommentModel> comments;
  const CommentsLoaded(this.comments);

  @override
  List<Object> get props => [comments];
}

// This state will show an error in the comment section
class CommentError extends PostState {
  final String message;
  const CommentError(this.message);

  @override
  List<Object> get props => [message];
}