import 'package:flutter_application_1/data/models/post_model.dart';

abstract class PostState {}

class PostInitial extends PostState {}

class PostLoading extends PostState {}

class PostsLoaded extends PostState {
  final List<PostModel> posts;
  PostsLoaded(this.posts);
}

class PostCreated extends PostState {}

class PostLiked extends PostState {}

class PostError extends PostState {
  final String message;
  PostError(this.message);
}