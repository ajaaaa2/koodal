// lib/presentation/bloc/profile/profile_bloc.dart

// --- 1. ADD IMPORTS ---
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/core/services/auth_storage.dart';
import 'package:flutter_application_1/core/utils/constants.dart';
import 'package:http_parser/http_parser.dart';
// ----------------------

import 'package:flutter_application_1/presentation/bloc/profile/profile_event.dart';
import 'package:flutter_application_1/data/models/user_model.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  
  // --- 2. REMOVE MOCK DB AND ADD SERVICES ---
  final AuthStorage _authStorage = AuthStorage();
  final http.Client _httpClient = http.Client();
  // ------------------------------------------

  ProfileBloc() : super(ProfileInitial()) {
    on<LoadProfileEvent>(_onLoadProfile);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<FollowUserEvent>(_onFollowUser);
  }

  // --- 3. REPLACE _onLoadProfile ---
  Future<void> _onLoadProfile(
    LoadProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    try {
      final token = await _authStorage.getToken();
      if (token == null) {
        emit(ProfileError('Not authenticated'));
        return;
      }

      // Call your backend's GET /api/users/:id endpoint
      final response = await _httpClient.get(
        Uri.parse('${AppConstants.baseUrl}/users/${event.userId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Send the token
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = UserModel.fromJson(data); // Use our new factory
        emit(ProfileLoaded(user));
      } else {
        emit(ProfileError(jsonDecode(response.body)['message'] ?? 'User not found'));
      }
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  // --- 4. REPLACE _onUpdateProfile ---
  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    try {
      final token = await _authStorage.getToken();
      if (token == null) {
        emit(ProfileError('Not authenticated'));
        return;
      }

      // Your backend uses 'PUT /api/users/:id' for updates
      var request = http.MultipartRequest(
        'PUT',
        Uri.parse('${AppConstants.baseUrl}/users/${event.user.id}'),
      );

      // Add headers
      request.headers.addAll({
        'Authorization': 'Bearer $token',
      });

      // Add text fields (matching your backend controller)
      request.fields['name'] = event.user.name;
      request.fields['bio'] = event.user.bio ?? '';
      request.fields['location'] = ''; // Add location if you have it
      // Add interests (backend expects JSON array)
      request.fields['interests'] = jsonEncode(event.user.interests);

      // Add image file if it was picked
      if (event.imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'profilePic', // This MUST match your backend's upload.single('profilePic')
            event.imageFile!.path,
            contentType: MediaType('image', 'jpeg'), // Or png, etc.
          ),
        );
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final updatedUser = UserModel.fromJson(jsonDecode(responseBody));
        emit(ProfileUpdated()); // To show snackbar
        emit(ProfileLoaded(updatedUser)); // To update UI
      } else {
        emit(ProfileError(jsonDecode(responseBody)['message'] ?? 'Update failed'));
      }
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  // --- 5. REPLACE _onFollowUser ---
  Future<void> _onFollowUser(
    FollowUserEvent event,
    Emitter<ProfileState> emit,
  ) async {
    final currentState = state;
    if (currentState is ProfileLoaded) {
      // Optimistic update: update the UI immediately
      final updatedUser = currentState.user.copyWith(
        isFollowing: !currentState.user.isFollowing,
        // We'll manage follower counts on the client for now
        followersCount: currentState.user.isFollowing
            ? currentState.user.followersCount - 1
            : currentState.user.followersCount + 1,
      );
      emit(ProfileLoaded(updatedUser));

      // Then, make the API call in the background
      try {
        final token = await _authStorage.getToken();
        // Call your backend's POST /api/users/connect/:id endpoint
        await _httpClient.post(
          Uri.parse('${AppConstants.baseUrl}/users/connect/${event.userId}'),
          headers: {
            'Authorization': 'Bearer $token',
          },
        );
        // Note: Your backend creates a 'pending' request. 
        // Our UI shows 'isFollowing'. This logic can be refined later.
        // For now, the API call is made.
      } catch (e) {
        // If API fails, revert to the old state
        emit(currentState);
        // Optionally show an error
      }
    }
  }
}