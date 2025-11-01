// lib/presentation/pages/auth/profile_setup_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_application_1/presentation/bloc/auth/auth_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/auth/auth_state.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_event.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';
import 'package:flutter_application_1/core/widgets/gradient_button.dart';
import 'package:flutter_application_1/core/widgets/modern_text_field.dart';
import 'package:flutter_application_1/core/widgets/loading_widget.dart';
import 'package:flutter_application_1/core/utils/constants.dart';
import 'package:flutter_application_1/presentation/pages/auth/interests_page.dart';
import 'package:flutter_application_1/data/models/user_model.dart';

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({Key? key}) : super(key: key);

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  late TextEditingController _nameController;
  XFile? _pickedImage;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();

    // Get the authenticated user's ID
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      // Load the profile created during sign-up
      context.read<ProfileBloc>().add(LoadProfileEvent(authState.userId));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  Icons.photo_camera,
                  color: AppConstants.purpleGradient[0],
                ),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.photo_library,
                  color: AppConstants.tealGradient[0],
                ),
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

  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 70,
    );
    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
    }
  }

  void _saveAndContinue(UserModel currentUser) {
    final updatedUser = currentUser.copyWith(name: _nameController.text.trim());
    context.read<ProfileBloc>().add(
      UpdateProfileEvent(updatedUser, imageFile: _pickedImage),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Setup Your Profile',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false, // No back button
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileUpdated) {
            // Profile was updated, now move to Interests page
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ModernInterestsPage(),
              ),
            );
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ProfileLoaded) {
            // Fill the text field once when the profile loads
            if (!_isInitialized) {
              _nameController.text = state.user.name;
              _isInitialized = true;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.largePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  // Avatar Picker
                  Stack(
                    children: [
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppConstants.purpleGradient[0],
                            width: 3,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 70,
                          backgroundColor: const Color(0xFF1E1E1E),
                          backgroundImage: _pickedImage != null
                              ? FileImage(File(_pickedImage!.path))
                              : (state.user.avatarUrl != null
                                        ? NetworkImage(state.user.avatarUrl!)
                                        : null)
                                    as ImageProvider?,
                          child:
                              (_pickedImage == null &&
                                  state.user.avatarUrl == null)
                              ? const Icon(
                                  Icons.person,
                                  size: 70,
                                  color: Colors.grey,
                                )
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _showImagePickerOptions,
                          child: Container(
                            padding: const EdgeInsets.all(
                              AppConstants.smallPadding,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: AppConstants.purpleGradient,
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Theme.of(
                                  context,
                                ).scaffoldBackgroundColor,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: _showImagePickerOptions,
                    child: Text(
                      'Upload a Profile Picture',
                      style: TextStyle(
                        color: AppConstants.purpleGradient[0],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Name Field
                  ModernTextField(
                    controller: _nameController,
                    label: 'Your Name',
                    hintText: 'Enter your full name',
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 40),

                  // Save button
                  GradientButton(
                    onPressed: () => _saveAndContinue(state.user),
                    isLoading:
                        state is ProfileLoading, // Show spinner on button
                    gradientColors: AppConstants.purpleGradient,
                    child: const Text('Save and Continue'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ModernInterestsPage(),
                        ),
                      );
                    },
                    child: const Text(
                      'Skip for now',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            );
          }

          // Show loading spinner while fetching the initial profile
          return const LoadingWidget(message: 'Loading your profile...');
        },
      ),
    );
  }
}
