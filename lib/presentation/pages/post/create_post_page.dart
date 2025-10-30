// presentation/pages/post/create_post_page.dart

import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../bloc/post/post_bloc.dart';
import '../../bloc/post/post_event.dart';
import '../../bloc/post/post_state.dart';

// ** 1. ADD PROFILE BLOC IMPORTS **
import 'package:flutter_application_1/presentation/bloc/profile/profile_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';

class ModernCreatePostPage extends StatefulWidget {
  const ModernCreatePostPage({Key? key}) : super(key: key);
  // ... (rest of stateful widget is fine)
  @override
  State<ModernCreatePostPage> createState() => _ModernCreatePostPageState();
}

class _ModernCreatePostPageState extends State<ModernCreatePostPage> {
  // ... (all state variables and methods are fine)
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
      // ... (rest of app bar is fine)
      listener: (context, state) {
        if (state is PostCreated) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Post created successfully! 🎉'),
              backgroundColor: Color(0xFF4ECDC4),
            ),
          );
        } else if (state is PostError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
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
                final canPost =
                    _textController.text.isNotEmpty ||
                    _selectedImages.isNotEmpty;
                return Container(
                  margin: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: canPost
                        ? const LinearGradient(
                            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                          )
                        : null,
                    color: canPost ? null : const Color(0xFF2D2D2D),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ElevatedButton(
                    onPressed: (state is PostLoading || !canPost)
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                    child: state is PostLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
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
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ** 2. WRAP USER INFO IN BLOCBUILDER **
                    BlocBuilder<ProfileBloc, ProfileState>(
                      builder: (context, state) {
                        // Set defaults
                        String userName = 'Your Name';
                        String userInitials = 'Y';
                        String? userAvatarUrl;

                        if (state is ProfileLoaded) {
                          // Use real data if available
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
                                  colors: [
                                    Color(0xFF667eea),
                                    Color(0xFF764ba2),
                                  ],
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
                                // ** 3. USE DYNAMIC AVATAR DATA **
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
                                // ** 4. USE DYNAMIC NAME DATA **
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
                      // ... (rest of text field is fine)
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
                      // ... (rest of image grid is fine)
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: _selectedImages.length == 1 ? 1 : 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1,
                        ),
                        itemCount: _selectedImages.length,
                        itemBuilder: (context, index) {
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.file(
                                  io.File(_selectedImages[index].path),
                                  fit: BoxFit.cover,
                                ),
                              ),
                              // Gradient Overlay
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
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
                              // Remove Button
                              Positioned(
                                top: 8,
                                right: 8,
                                child: GestureDetector(
                                  onTap: () => _removeImage(index),
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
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
                        padding: const EdgeInsets.only(top: 12),
                        child: OutlinedButton.icon(
                          onPressed: _pickImages,
                          icon: const Icon(Icons.add_photo_alternate),
                          label: const Text('Add more images'),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey.shade800),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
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
              // ... (rest of file is identical)
              padding: const EdgeInsets.all(16),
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
                        color: const Color(0xFF4ECDC4),
                        onTap: _pickImages,
                      ),
                      const SizedBox(width: 12),
                      _ToolbarButton(
                        icon: Icons.camera_alt_outlined,
                        label: 'Camera',
                        color: const Color(0xFF667eea),
                        onTap: _pickFromCamera,
                      ),
                      const SizedBox(width: 12),
                      _ToolbarButton(
                        icon: Icons.gif_box_outlined,
                        label: 'GIF',
                        color: const Color(0xFFFF6B6B),
                        onTap: () {},
                      ),
                      const SizedBox(width: 12),
                      _ToolbarButton(
                        icon: Icons.location_on_outlined,
                        label: 'Location',
                        color: const Color(0xFFf093fb),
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

  // ... (rest of file, _showPrivacyOptions, dispose, _ToolbarButton, _PrivacyOption)
  void _showPrivacyOptions() {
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
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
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
              ? const Color(0xFF667eea).withOpacity(0.2)
              : const Color(0xFF121212),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isSelected ? const Color(0xFF667eea) : Colors.grey.shade600,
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
          ? const Icon(Icons.check_circle, color: Color(0xFF667eea))
          : null,
      onTap: onTap,
    );
  }
}
