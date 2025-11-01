// lib/presentation/bloc/story/story_event.dart
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart'; // <-- ADD THIS IMPORT

abstract class StoryEvent extends Equatable {
  const StoryEvent();

  @override
  List<Object> get props => [];
}

// Event for the main home page story feed
class LoadStoriesEvent extends StoryEvent {}

// Event for a specific user's highlights on their profile
class LoadUserStoriesEvent extends StoryEvent {
  final String userId;
  const LoadUserStoriesEvent(this.userId);

  @override
  List<Object> get props => [userId];
}

// --- ADD THIS NEW EVENT ---
class AddStoryEvent extends StoryEvent {
  final XFile imageFile;
  const AddStoryEvent(this.imageFile);

  @override
  List<Object> get props => [imageFile];
}