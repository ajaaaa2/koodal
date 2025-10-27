// presentation/pages/profile/edit_profile_page.dart

import 'dart:io'; // <-- Add import
import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_event.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart'; // <-- Add import
import '../../../data/models/user_model.dart';
import '../../bloc/profile/profile_bloc.dart';

class EditProfilePage extends StatefulWidget {
  final UserModel user;
  const EditProfilePage({Key? key, required this.user}) : super(key: key);

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _usernameController;
  late TextEditingController _bioController;
  // ... other controllers

  XFile? _pickedImage; // <-- Add state variable for the picked image

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _usernameController = TextEditingController(text: widget.user.username);
    _bioController = TextEditingController(text: widget.user.bio);
    // ...
  }

  // <-- Add helper function to show picker options
  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // <-- Add helper function to pick the image
  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);
    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('Edit Profile', style: textTheme.titleLarge)),
      body: BlocListener<ProfileBloc, ProfileState>(
        // ... listener is fine
        listener: (context, state) {
          if (state is ProfileUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile updated successfully')),
            );
            Navigator.pop(context);
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Profile picture
              Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: theme.colorScheme.primary,
                    // <-- Updated to show picked image
                    backgroundImage: _pickedImage != null
                        ? FileImage(File(_pickedImage!.path))
                        : (widget.user.avatarUrl != null
                                  ? NetworkImage(widget.user.avatarUrl!)
                                  : null)
                              as ImageProvider?,
                    child:
                        (_pickedImage == null && widget.user.avatarUrl == null)
                        ? Text(
                            widget.user.name[0].toUpperCase(),
                            style: textTheme.displayLarge,
                          )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      // <-- Add gesture detector
                      onTap: _showImagePickerOptions, // <-- Call picker
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.colorScheme.background,
                            width: 2,
                          ),
                        ),
                        child: const Icon(Icons.camera_alt, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _showImagePickerOptions, // <-- Call picker
                child: Text(
                  'Change Picture',
                  style: textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // ... all your other TextFields (Name, Bio, etc.) are fine
              // ...
              const SizedBox(height: 40),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: BlocBuilder<ProfileBloc, ProfileState>(
                  builder: (context, state) {
                    return ElevatedButton(
                      // <-- Handle loading state
                      onPressed: state is ProfileLoading
                          ? null
                          : () {
                              final updatedUser = UserModel(
                                id: widget.user.id,
                                name: _nameController.text,
                                username: _usernameController.text,
                                bio: _bioController.text,
                                // Pass through old data
                                avatarUrl: widget.user.avatarUrl.toString(),
                                interests: widget.user.interests,
                                postsCount: widget.user.postsCount,
                                followersCount: widget.user.followersCount,
                                followingCount: widget.user.followingCount,
                              );
                              // <-- Pass the image file to the event
                              context.read<ProfileBloc>().add(
                                UpdateProfileEvent(
                                  updatedUser,
                                  imageFile: _pickedImage,
                                ),
                              );
                            },
                      child: state is ProfileLoading
                          ? const CircularProgressIndicator()
                          : Text(
                              'Save Changes',
                              style: textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    );
                  },
                ),
              ),
              // ... Cancel button is fine
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    //... other controllers
    super.dispose();
  }
}
