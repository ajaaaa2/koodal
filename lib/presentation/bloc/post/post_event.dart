import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart'; // <-- Add import

abstract class PostEvent extends Equatable {
  const PostEvent();

  @override
  List<Object?> get props => [];
}

class LoadPostsEvent extends PostEvent {}

class CreatePostEvent extends PostEvent {
  final String content;
  final XFile? imageFile; // <-- Must be XFile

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
