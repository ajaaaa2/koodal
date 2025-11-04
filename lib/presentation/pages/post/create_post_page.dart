import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../bloc/post/post_bloc.dart';
import '../../bloc/post/post_event.dart';
import '../../bloc/post/post_state.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';
import 'package:flutter_application_1/core/widgets/gradient_button.dart';
import 'package:flutter_application_1/core/utils/constants.dart';

class ModernCreatePostPage extends StatefulWidget {
  // ... (Widget is unchanged)
  const ModernCreatePostPage({Key? key}) : super(key: key);
  @override
  State<ModernCreatePostPage> createState() => _ModernCreatePostPageState();
}

class _ModernCreatePostPageState extends State<ModernCreatePostPage> {
  // ... (State variables and methods are unchanged)
  final TextEditingController _textController = TextEditingController();
  final List<XFile> _selectedImages = [];
  String selectedPrivacy = 'Public';

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images);
      });
    }
  }

  Future<void> _pickFromCamera() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _selectedImages.add(image);
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PostBloc, PostState>(
      listener: (context, state) {
        if (state is PostCreated) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            // --- FIX: Removed const ---
            SnackBar(
              content: const Text('Post created successfully! 🎉'),
              backgroundColor: AppConstants.tealGradient[0],
            ),
          );
        } else if (state is PostError) {
          // ... (Error handling is unchanged)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          // ... (AppBar is unchanged)
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Create Post',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          actions: [
            BlocBuilder<PostBloc, PostState>(
              builder: (context, state) {
                // ... (Button is unchanged)
                final canPost =
                    _textController.text.isNotEmpty ||
                    _selectedImages.isNotEmpty;
                final bool isLoading = state is PostLoading;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppConstants.smallPadding, 
                    horizontal: AppConstants.smallPadding
                  ),
                  child: GradientButton(
                    // --- THIS IS THE FIX ---
                    // Pass null to width, so the button sizes itself
                    // inside the AppBar.
                    width: null,
                    // ---
                    onPressed: (isLoading || !canPost)
                        ? null
                        : () {
                            context.read<PostBloc>().add(
                                  CreatePostEvent(
                                    _textController.text,
                                    imageFile: _selectedImages.isNotEmpty
                                        ? _selectedImages[0]
                                        : null,
                                  ),
                                );
                          },
                    isLoading: isLoading,
                    gradientColors: AppConstants.purpleGradient,
                    height: 40, 
                    borderRadius: 20,
                    child: const Text(
                      'Post',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BlocBuilder<ProfileBloc, ProfileState>(
                      builder: (context, state) {
                        // ... (BlocBuilder is unchanged)
                        String userName = 'Your Name';
                        String userInitials = 'Y';
                        String? userAvatarUrl;

                        if (state is ProfileLoaded) {
                          userName = state.user.name;
                          userInitials = state.user.name.isNotEmpty
                              ? state.user.name[0]
                              : '?';
                          userAvatarUrl = state.user.avatarUrl;
                        }

                        return Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: AppConstants.purpleGradient,
                                ),
                              ),
                              child: Container(
                                margin: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Theme.of(
                                    context,
                                  ).scaffoldBackgroundColor,
                                ),
                                child: Center(
                                  child: userAvatarUrl != null
                                      ? CircleAvatar(
                                          backgroundImage: NetworkImage(
                                            userAvatarUrl,
                                          ),
                                        )
                                      : Text(
                                          userInitials.toUpperCase(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  userName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                GestureDetector(
                                  onTap: () => _showPrivacyOptions(),
                                  child: Row(
                                    children: [
                                      Text(
                                        selectedPrivacy,
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        size: 18,
                                        color: Colors.grey.shade600,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Text Input
                    TextField(
                      // ... (TextField is unchanged)
                      controller: _textController,
                      maxLines: null,
                      decoration: InputDecoration(
                        hintText: "What's on your mind?",
                        hintStyle: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 18,
                        ),
                        border: InputBorder.none,
                      ),
                      style: const TextStyle(fontSize: 18, height: 1.5),
                      onChanged: (value) => setState(() {}),
                    ),
                    const SizedBox(height: 20),

                    // Image Preview Grid
                    if (_selectedImages.isNotEmpty)
                      GridView.builder(
                        // ... (GridView is unchanged)
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: _selectedImages.length == 1 ? 1 : 2,
                          crossAxisSpacing: AppConstants.smallPadding,
                          mainAxisSpacing: AppConstants.smallPadding,
                          childAspectRatio: 1,
                        ),
                        itemCount: _selectedImages.length,
                        itemBuilder: (context, index) {
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                                child: Image.file(
                                  io.File(_selectedImages[index].path),
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withOpacity(0.3),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                top: AppConstants.smallPadding,
                                right: AppConstants.smallPadding,
                                child: GestureDetector(
                                  onTap: () => _removeImage(index),
                                  child: Container(
                                    padding: const EdgeInsets.all(AppConstants.smallPadding / 1.33), // 6
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                    // Add More Images Button
                    if (_selectedImages.isNotEmpty &&
                        _selectedImages.length < 4)
                      Padding(
                        // ... (Button is unchanged)
                        padding: const EdgeInsets.only(top: 12),
                        child: OutlinedButton.icon(
                          onPressed: _pickImages,
                          icon: const Icon(Icons.add_photo_alternate),
                          label: const Text('Add more images'),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey.shade800),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Bottom Toolbar
            Container(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                border: Border(
                  top: BorderSide(color: Colors.grey.shade900, width: 1),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _ToolbarButton(
                        icon: Icons.image_outlined,
                        label: 'Photo',
                        color: AppConstants.tealGradient[0],
                        onTap: _pickImages,
                      ),
                      const SizedBox(width: 12),
                      _ToolbarButton(
                        icon: Icons.camera_alt_outlined,
                        label: 'Camera',
                        color: AppConstants.purpleGradient[0],
                        onTap: _pickFromCamera,
                      ),
                      const SizedBox(width: 12),
                      _ToolbarButton(
                        icon: Icons.gif_box_outlined,
                        label: 'GIF',
                        color: AppConstants.pinkGradient[1],
                        onTap: () {},
                      ),
                      const SizedBox(width: 12),
                      _ToolbarButton(
                        icon: Icons.location_on_outlined,
                        label: 'Location',
                        color: AppConstants.pinkGradient[0],
                        onTap: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPrivacyOptions() {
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
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade800,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Who can see your post?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              _PrivacyOption(
                icon: Icons.public,
                title: 'Public',
                subtitle: 'Anyone can see this post',
                isSelected: selectedPrivacy == 'Public',
                onTap: () {
                  setState(() => selectedPrivacy = 'Public');
                  Navigator.pop(context);
                },
              ),
              _PrivacyOption(
                icon: Icons.people,
                title: 'Friends',
                subtitle: 'Only your friends can see',
                isSelected: selectedPrivacy == 'Friends',
                onTap: () {
                  setState(() => selectedPrivacy = 'Friends');
                  Navigator.pop(context);
                },
              ),
              _PrivacyOption(
                icon: Icons.lock,
                title: 'Only Me',
                subtitle: 'Only you can see this post',
                isSelected: selectedPrivacy == 'Only Me',
                onTap: () {
                  setState(() => selectedPrivacy = 'Only Me');
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
}

class _ToolbarButton extends StatelessWidget {
  // ... (Widget is unchanged)
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ToolbarButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.buttonRadius), // 12
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrivacyOption extends StatelessWidget {
  // ... (Widget constructor is unchanged)
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _PrivacyOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppConstants.purpleGradient[0].withOpacity(0.2)
              : const Color(0xFF121212),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isSelected ? AppConstants.purpleGradient[0] : Colors.grey.shade600,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
      ),
      trailing: isSelected
          // --- FIX: Removed const ---
          ? Icon(Icons.check_circle, color: AppConstants.purpleGradient[0])
          : null,
      onTap: onTap,
    );
  }
}