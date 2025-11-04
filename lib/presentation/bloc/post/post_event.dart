// lib/presentation/bloc/post/post_event.dart
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

abstract class PostEvent extends Equatable {
  const PostEvent();

  @override
  List<Object?> get props => [];
}

class LoadPostsEvent extends PostEvent {}

// --- ADD THIS NEW EVENT ---
class LoadUserPostsEvent extends PostEvent {
  final String userId;
  const LoadUserPostsEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}
// --- END NEW EVENT ---

class LoadCommentsEvent extends PostEvent {
  final String postId;
  const LoadCommentsEvent(this.postId);

  @override
  List<Object?> get props => [postId];
}

class CreatePostEvent extends PostEvent {
  final String content;
  final XFile? imageFile;

  const CreatePostEvent(this.content, {this.imageFile});

  @override
  List<Object?> get props => [content, imageFile];
}

class LikePostEvent extends PostEvent {
  final String postId;
  const LikePostEvent(this.postId);

  @override
  List<Object?> get props => [postId];
}

class CommentPostEvent extends PostEvent {
  final String postId;
  final String comment;
  const CommentPostEvent(this.postId, this.comment);

  @override
  List<Object?> get props => [postId, comment];
}