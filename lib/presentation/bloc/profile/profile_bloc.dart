import 'package:flutter_application_1/data/models/user_model.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_event.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(ProfileInitial()) {
    on<LoadProfileEvent>(_onLoadProfile);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<FollowUserEvent>(_onFollowUser);
  }

  Future<void> _onLoadProfile(
    LoadProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      // In a real app, you'd fetch this from your API
      final user = UserModel(
        id: event.userId,
        name: 'Anya Sharma',
        username: '@anya_explore',
        bio:
            'Adventurer, tech enthusiast, and aspiring photographer. Always seeking new perspectives and connections in the digital world.',
        avatarUrl: 'https://picsum.photos/id/237/200/200', // Example avatar
        interests: ['Tech', 'Gaming', 'AI', 'Travel', 'Photography'],
        postsCount: 124,
        followersCount: 5200,
        followingCount: 387,
      );
      emit(ProfileLoaded(user));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    try {
      String? newAvatarUrl = event.user.avatarUrl; // Keep old one by default

      // 1. If a new image was provided, "upload" it
      if (event.imageFile != null) {
        // In a real app:
        // newAvatarUrl = await _myApi.uploadImage(event.imageFile!);

        // For simulation, we'll just delay and return a fake URL
        await Future.delayed(const Duration(seconds: 1));
        newAvatarUrl = 'https://picsum.photos/200/300'; // Fake new URL
      }

      // 2. Create the final user model with the new URL
      final updatedUser = event.user.copyWith(
        avatarUrl: newAvatarUrl.toString(),
      );

      // 3. Emit the states
      emit(ProfileUpdated()); // Signal for the snackbar
      emit(ProfileLoaded(updatedUser)); // Emit the user with the new URL
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onFollowUser(
    FollowUserEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      // This should also be optimistic
      await Future.delayed(const Duration(milliseconds: 500));
      // Handle follow/unfollow logic
      // 1. Get current ProfileLoaded state
      // 2. Map user model, update followersCount
      // 3. Emit new ProfileLoaded state immediately
      // 4. Call API in background
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }
}
