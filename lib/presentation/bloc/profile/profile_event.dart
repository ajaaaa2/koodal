import 'package:equatable/equatable.dart';
import 'package:flutter_application_1/data/models/user_model.dart';
import 'package:image_picker/image_picker.dart'; // <-- Add import

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class LoadProfileEvent extends ProfileEvent {
  final String userId;
  const LoadProfileEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class UpdateProfileEvent extends ProfileEvent {
  final UserModel user;
  final XFile? imageFile; // <-- Add this file property

  // Update the constructor
  const UpdateProfileEvent(this.user, {this.imageFile});

  @override
  List<Object?> get props => [user, imageFile];
}

class FollowUserEvent extends ProfileEvent {
  final String userId;
  const FollowUserEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}