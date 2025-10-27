import 'dart:io' as io; // <-- 1. PREFIXED IMPORT
import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_event.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({Key? key}) : super(key: key);

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final TextEditingController _textController = TextEditingController();
  XFile? _pickedImage;

  // --- Image Picker Logic (same as before) ---
  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);
    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
    }
  }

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
  // --- End Image Picker Logic ---

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return BlocListener<PostBloc, PostState>(
      listener: (context, state) {
        if (state is PostCreated) {
          // If post is created, go back to the home page
          Navigator.pop(context);
        } else if (state is PostError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Create Post', style: textTheme.titleLarge),
          actions: [
            // Post Button
            BlocBuilder<PostBloc, PostState>(
              builder: (context, state) {
                return TextButton(
                  onPressed: (state is PostLoading || _textController.text.isEmpty)
                      ? null // Disable if loading or no text
                      : () {
                          // This line (96) will now work
                          context.read<PostBloc>().add(
                                CreatePostEvent(
                                  _textController.text,
                                  imageFile: _pickedImage,
                                ),
                              );
                        },
                  child: state is PostLoading
                      ? const CircularProgressIndicator(strokeWidth: 2)
                      : Text(
                          'Post',
                          style: textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                );
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Text Input
              TextField(
                controller: _textController,
                decoration: InputDecoration(
                  hintText: "What's on your mind?",
                  border: InputBorder.none,
                  hintStyle: textTheme.bodyLarge
                      ?.copyWith(color: theme.textTheme.bodyMedium?.color),
                ),
                maxLines: 8,
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),

              // Image Preview
              if (_pickedImage != null)
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        io.File(_pickedImage!.path), // <-- 2. USE PREFIX
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    IconButton(
                      icon: const CircleAvatar(
                        backgroundColor: Colors.black54,
                        child: Icon(Icons.close, color: Colors.white, size: 18),
                      ),
                      onPressed: () {
                        setState(() {
                          _pickedImage = null;
                        });
                      },
                    ),
                  ],
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        // Bottom toolbar
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: theme.dividerColor)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              IconButton(
                icon: Icon(Icons.add_photo_alternate,
                    color: theme.colorScheme.primary),
                onPressed: _showImagePickerOptions,
              ),
              // You could add other icons here
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
}