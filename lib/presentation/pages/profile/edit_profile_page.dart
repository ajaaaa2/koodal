import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_event.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/user_model.dart';
import '../../bloc/profile/profile_bloc.dart';
import 'package:flutter_application_1/core/widgets/gradient_button.dart';
import 'package:flutter_application_1/core/utils/constants.dart';
// --- 1. IMPORT THE NEW WIDGET ---
import 'package:flutter_application_1/core/widgets/modern_text_field.dart';

class EditProfilePage extends StatefulWidget {
  // ... (StatefulWidget is unchanged)
  final UserModel user;
  const EditProfilePage({Key? key, required this.user}) : super(key: key);

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // ... (State variables and methods are unchanged)
  late TextEditingController _nameController;
  late TextEditingController _usernameController;
  late TextEditingController _bioController;
  XFile? _pickedImage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _usernameController = TextEditingController(text: widget.user.username);
    _bioController = TextEditingController(text: widget.user.bio);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _showImagePickerOptions() {
    // ... (Method is unchanged)
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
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
    // ... (Method is unchanged)
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);
    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
    }
  }

  void _saveChanges() {
    // ... (Method is unchanged)
    final updatedUser = widget.user.copyWith(
      name: _nameController.text,
      username: _usernameController.text,
      bio: _bioController.text,
    );
    context.read<ProfileBloc>().add(
      UpdateProfileEvent(updatedUser, imageFile: _pickedImage),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // ... (AppBar is unchanged)
        title: const Text(
          'Edit Profile',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) {
          // ... (BlocListener is unchanged)
          if (state is ProfileUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Profile updated successfully!'),
                backgroundColor: AppConstants.tealGradient[0],
              ),
            );
            Navigator.pop(context);
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.largePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ... (Profile picture Stack is unchanged)
              Stack(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppConstants.purpleGradient[0],
                        width: 3,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: const Color(0xFF1E1E1E),
                      backgroundImage: _pickedImage != null
                          ? FileImage(File(_pickedImage!.path))
                          : (widget.user.avatarUrl != null
                                    ? NetworkImage(widget.user.avatarUrl!)
                                    : null)
                                as ImageProvider?,
                      child:
                          (_pickedImage == null &&
                              widget.user.avatarUrl == null)
                          ? Text(
                              widget.user.name.isNotEmpty
                                  ? widget.user.name[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                              ),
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
                            color: Theme.of(context).scaffoldBackgroundColor,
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
              const SizedBox(height: AppConstants.smallPadding),
              TextButton(
                onPressed: _showImagePickerOptions,
                child: Text(
                  'Change Picture',
                  style: TextStyle(
                    color: AppConstants.purpleGradient[0],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // --- 2. USE THE NEW WIDGET ---
              ModernTextField(
                controller: _nameController,
                label: 'Name',
                hintText: 'Enter your name', // Hint text is good practice
                icon: Icons.person_outline,
              ),
              const SizedBox(height: AppConstants.defaultPadding),
              ModernTextField(
                controller: _usernameController,
                label: 'Username',
                hintText: 'Enter your username',
                icon: Icons.alternate_email,
              ),
              const SizedBox(height: AppConstants.defaultPadding),
              ModernTextField(
                controller: _bioController,
                label: 'Bio',
                hintText: 'Tell us about yourself...',
                icon: Icons.edit_outlined,
                maxLines: 4,
              ),
              const SizedBox(height: 40),

              // Save button
              BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  // ... (Button is unchanged)
                  final bool isLoading = state is ProfileLoading;
                  return GradientButton(
                    onPressed: isLoading ? null : _saveChanges,
                    isLoading: isLoading,
                    gradientColors: AppConstants.purpleGradient,
                    child: const Text('Save Changes'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 3. DELETE THE _ModernEditTextField WIDGET ---
