// lib/presentation/bloc/story/story_state.dart
import 'package:equatable/equatable.dart';
import 'package:flutter_application_1/data/models/story_model.dart';

abstract class StoryState extends Equatable {
  const StoryState();

  @override
  List<Object> get props => [];
}

class StoryInitial extends StoryState {}

class StoryLoading extends StoryState {}

class StoriesLoaded extends StoryState {
  final List<UserStoryModel> stories;
  const StoriesLoaded(this.stories);

  @override
  List<Object> get props => [stories];
}

// ✅ Add this success state
class StoryAddedSuccess extends StoryState {
  const StoryAddedSuccess();
}

class StoryError extends StoryState {
  final String message;
  const StoryError(this.message);

  @override
  List<Object> get props => [message];
}
