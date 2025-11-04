// lib/presentation/bloc/story/story_bloc.dart
import 'dart:convert'; // <-- ADD
import 'package:flutter_application_1/core/services/auth_storage.dart'; // <-- ADD
import 'package:flutter_application_1/core/utils/constants.dart'; // <-- ADD
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/data/models/story_model.dart';
import 'package:image_picker/image_picker.dart';
import 'story_event.dart';
import 'story_state.dart';
import 'package:http/http.dart' as http; // <-- ADD
import 'package:http_parser/http_parser.dart'; // <-- ADD

class StoryBloc extends Bloc<StoryEvent, StoryState> {
  // --- ADD HTTP AND AUTH ---
  final http.Client _httpClient = http.Client();
  final AuthStorage _authStorage = AuthStorage();
  // -------------------------

  StoryBloc() : super(StoryInitial()) {
    on<LoadStoriesEvent>(_onLoadStories);
    on<LoadUserStoriesEvent>(_onLoadUserStories);
    on<AddStoryEvent>(_onAddStory);
  }

  // --- MOCK DATA (Only for Highlights) ---
  final List<UserStoryModel> _mockHighlights = [
    const UserStoryModel(
      userId: 'mock_user_1', // <-- ADD MOCK ID
      username: 'Travel',
      avatarUrl: 'https://picsum.photos/seed/700/200/200',
      stories: [
        StoryModel(imageUrl: 'https://picsum.photos/seed/travel1/600/800'),
        StoryModel(imageUrl: 'https://picsum.photos/seed/travel2/600/800'),
      ],
    ),
    const UserStoryModel(
      userId: 'mock_user_2', // <-- ADD MOCK ID
      username: 'Food',
      avatarUrl: 'https://picsum.photos/seed/701/200/200',
      stories: [
        StoryModel(imageUrl: 'https://picsum.photos/seed/food1/600/800'),
      ],
    ),
  ];

  // --- 1. REPLACE _onLoadStories ---
  Future<void> _onLoadStories(
    LoadStoriesEvent event,
    Emitter<StoryState> emit,
  ) async {
    emit(StoryLoading());
    try {
      final token = await _authStorage.getToken();
      if (token == null) return emit(const StoryError('Not authenticated'));

      final response = await _httpClient.get(
        Uri.parse('${AppConstants.baseUrl}/posts/stories'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        // Backend returns a flat list of stories, but our UI
        // expects them grouped by user. We must process this.
        final Map<String, UserStoryModel> userStoriesMap = {};

        for (var storyJson in data) {
          final userJson = storyJson['User'];
          if (userJson == null) continue;

          final userId = userJson['id'].toString();
          final story = StoryModel(imageUrl: storyJson['mediaUrl']);

          if (userStoriesMap.containsKey(userId)) {
            // Add story to existing user
            userStoriesMap[userId]!.stories.add(story);
          } else {
            // Create new user entry
            userStoriesMap[userId] = UserStoryModel(
              userId: userId, // <-- THIS IS THE FIX
              username: userJson['name'] ?? 'Unknown',
              avatarUrl: userJson['profilePic'] ??
                  'https://picsum.photos/seed/default/200/200',
              stories: [story],
            );
          }
        }
        emit(StoriesLoaded(userStoriesMap.values.toList()));
      } else {
        emit(StoryError(
            jsonDecode(response.body)['message'] ?? 'Failed to load stories'));
      }
    } catch (e) {
      emit(StoryError(e.toString()));
    }
  }

  // --- 2. LEAVE _onLoadUserStories (Highlights) as MOCK ---
  // The backend does not have an endpoint for user-specific "highlights"
  Future<void> _onLoadUserStories(
    LoadUserStoriesEvent event,
    Emitter<StoryState> emit,
  ) async {
    emit(StoryLoading());
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      emit(StoriesLoaded(_mockHighlights));
    } catch (e) {
      emit(StoryError(e.toString()));
    }
  }

  // --- 3. REPLACE _onAddStory ---
  Future<void> _onAddStory(
    AddStoryEvent event,
    Emitter<StoryState> emit,
  ) async {
    // The UI handles the optimistic update.
    // We just need to make the API call.
    try {
      final token = await _authStorage.getToken();
      if (token == null) return emit(const StoryError('Not authenticated'));

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${AppConstants.baseUrl}/posts/stories'),
      );
      
      request.headers.addAll({'Authorization': 'Bearer $token'});

      request.files.add(
        await http.MultipartFile.fromPath(
          'media', // Matches backend
          event.imageFile.path,
          contentType: MediaType('image', 'jpeg'), // Adjust as needed
        ),
      );

      final response = await request.send();

      if (response.statusCode != 201) {
        // Handle error
        final responseBody = await response.stream.bytesToString();
        emit(StoryError(
            jsonDecode(responseBody)['message'] ?? 'Failed to post story'));
        // Revert UI (tricky, for now just log error)
        add(LoadStoriesEvent()); // Refresh stories to show correct state
      } else {
         // Success. We'll just refresh the stories.
         add(LoadStoriesEvent());
      }
    } catch (e) {
      emit(StoryError(e.toString()));
      // Revert UI
      add(LoadStoriesEvent());
    }
  }
}