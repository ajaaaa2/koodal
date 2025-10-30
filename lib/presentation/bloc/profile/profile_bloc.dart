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
    String? newAvatarUrl = event.user.avatarUrl;

    if (event.imageFile != null) {
      await Future.delayed(const Duration(seconds: 1));
      newAvatarUrl = 'https://picsum.photos/200/300';
    }

    // ✅ FIXED: Only update avatarUrl, keep other fields unchanged
    final updatedUser = event.user.copyWith(
      avatarUrl: newAvatarUrl,
    );

    emit(ProfileUpdated());
    emit(ProfileLoaded(updatedUser));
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
      // Handle follow/unfollow logic (Placeholder)
      // 1. Get current ProfileLoaded state
      // 2. Map user model, update followersCount
      // 3. Emit new ProfileLoaded state immediately
      // 4. Call API in background
      print('Simulating follow/unfollow for user ${event.userId}');
      // In a real app you would check the current state and update counts
      // For now, we don't change the state here.
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }
}
