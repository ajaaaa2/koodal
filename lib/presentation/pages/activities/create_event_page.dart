import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/event_model.dart';
import 'package:flutter_application_1/presentation/bloc/event/event_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/event/event_event.dart';
import 'package:flutter_application_1/presentation/bloc/event/event_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:flutter_application_1/core/widgets/gradient_button.dart';
import 'package:flutter_application_1/core/utils/constants.dart';
import 'package:flutter_application_1/core/widgets/modern_text_field.dart';

class CreateEventPage extends StatefulWidget {
  const CreateEventPage({Key? key}) : super(key: key);

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  // Controllers
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  // Focus nodes for better UX
  final _titleFocusNode = FocusNode();
  final _descriptionFocusNode = FocusNode();
  final _locationFocusNode = FocusNode();
  
  // Date/Time
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  
  // Image
  XFile? _pickedImage;
  
  // Categories
  final Set<String> _selectedCategories = {};
  final List<String> _allCategories = [
    'Tech', 'Gaming', 'Outdoor', 'Music', 'Art', 'AI', 'Food', 'Sports',
  ];
  
  // Validation error flags
  bool _imageError = false;
  bool _categoryError = false;

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85, // Compress image to reduce size
    );
    if (image != null) {
      setState(() {
        _pickedImage = image;
        _imageError = false; // Reset error when image is picked
      });
    }
  }

  Future<void> _selectDateTime(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    
    if (pickedDate != null) {
      final isToday = pickedDate.year == DateTime.now().year &&
                      pickedDate.month == DateTime.now().month &&
                      pickedDate.day == DateTime.now().day;
      
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: isToday ? TimeOfDay.now() : _selectedTime,
      );
      
      if (pickedTime != null) {
        setState(() {
          _selectedDate = pickedDate;
          _selectedTime = pickedTime;
        });
      }
    }
  }

  void _toggleCategory(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        // Limit to maximum 5 categories
        if (_selectedCategories.length >= 5) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Maximum 5 categories allowed'),
              backgroundColor: Colors.orange.shade700,
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
        _selectedCategories.add(category);
      }
      _categoryError = false; // Reset error when category is selected
    });
  }

  void _submitEvent() {
    // Check image first
    if (_pickedImage == null) {
      setState(() => _imageError = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('📸 Please upload an event cover image'),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    
    // Check categories
    if (_selectedCategories.isEmpty) {
      setState(() => _categoryError = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('🏷️ Please select at least one category'),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    
    // Validate form fields
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('⚠️ Please fill in all required fields'),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    
    // Validate date is in future
    final finalDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    
    if (finalDateTime.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('⏰ Event time must be in the future'),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    
    // All validation passed, create event
    final newEvent = EventModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dateTime: finalDateTime,
      location: _locationController.text.trim(),
      organizer: 'Your Name', // TODO: Replace with actual user name from auth/profile
      categories: _selectedCategories.toList(),
      imageUrl: _pickedImage!.path,
    );
    
    context.read<EventBloc>().add(CreateEventEvent(newEvent));
  }

  Future<bool> _onWillPop() async {
    // Check if any field has data
    if (_titleController.text.isNotEmpty || 
        _descriptionController.text.isNotEmpty ||
        _locationController.text.isNotEmpty ||
        _pickedImage != null ||
        _selectedCategories.isNotEmpty) {
      
      final shouldPop = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Discard Event?'),
          content: const Text('Your changes will be lost.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Discard',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );
      return shouldPop ?? false;
    }
    return true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _titleFocusNode.dispose();
    _descriptionFocusNode.dispose();
    _locationFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<EventBloc, EventState>(
      listener: (context, state) {
        if (state is EventCreated) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Event created successfully! 🎉'),
              backgroundColor: AppConstants.tealGradient[0],
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state is EventError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error creating event: ${state.message}'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: WillPopScope(
        onWillPop: _onWillPop,
        child: Scaffold(
          appBar: AppBar(
            title: const Text(
              'Create New Event',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            backgroundColor: theme.scaffoldBackgroundColor,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () async {
                final shouldPop = await _onWillPop();
                if (shouldPop && mounted) {
                  Navigator.pop(context);
                }
              },
            ),
            actions: [
              BlocBuilder<EventBloc, EventState>(
                builder: (context, state) {
                  final bool isLoading = state is EventLoading;
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppConstants.smallPadding,
                      horizontal: AppConstants.smallPadding,
                    ),
                    child: GradientButton(
                      onPressed: isLoading ? null : _submitEvent,
                      isLoading: isLoading,
                      gradientColors: AppConstants.purpleGradient,
                      height: 40,
                      borderRadius: 20,
                      child: const Text(
                        'Create',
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
          body: BlocBuilder<EventBloc, EventState>(
            builder: (context, state) {
              final isLoading = state is EventLoading;
              
              return AbsorbPointer(
                absorbing: isLoading,
                child: Opacity(
                  opacity: isLoading ? 0.6 : 1.0,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppConstants.largePadding),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Image Picker
                          Tooltip(
                            message: 'Upload event cover image',
                            child: GestureDetector(
                              onTap: _pickImage,
                              child: Semantics(
                                label: 'Upload event cover image button',
                                button: true,
                                child: Container(
                                  height: 200,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E1E1E),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: _imageError 
                                          ? Colors.red 
                                          : Colors.grey.shade800,
                                      width: _imageError ? 2 : 1,
                                    ),
                                    image: _pickedImage != null
                                        ? DecorationImage(
                                            image: FileImage(File(_pickedImage!.path)),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                  child: _pickedImage == null
                                      ? Center(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: _imageError 
                                                        ? [Colors.red.shade400, Colors.red.shade600]
                                                        : AppConstants.purpleGradient,
                                                  ),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.add_a_photo_outlined,
                                                  color: Colors.white,
                                                  size: 28,
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              Text(
                                                _imageError 
                                                    ? 'Image Required *'
                                                    : 'Upload Event Cover Image *',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 15,
                                                  color: _imageError ? Colors.red : null,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Tap to choose from gallery',
                                                style: TextStyle(
                                                  color: Colors.grey.shade400,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Form Fields
                          ModernTextField(
                            controller: _titleController,
                            label: 'Event Title *',
                            hintText: 'Enter the event title',
                            icon: Icons.title,
                            validator: (value) => value == null || value.trim().isEmpty
                                ? 'Please enter a title'
                                : null,
                          ),
                          const SizedBox(height: AppConstants.defaultPadding),
                          ModernTextField(
                            controller: _descriptionController,
                            label: 'Description *',
                            hintText: 'What is the event about?',
                            icon: Icons.notes_outlined,
                            maxLines: 4,
                            validator: (value) => value == null || value.trim().isEmpty
                                ? 'Please enter a description'
                                : null,
                          ),
                          const SizedBox(height: AppConstants.defaultPadding),
                          ModernTextField(
                            controller: _locationController,
                            label: 'Location or URL *',
                            hintText: 'Enter a physical address or URL',
                            icon: Icons.location_on_outlined,
                            validator: (value) => value == null || value.trim().isEmpty
                                ? 'Please enter a location'
                                : null,
                          ),
                          const SizedBox(height: AppConstants.largePadding),

                          // Date & Time Picker
                          _SectionHeader(label: 'Date & Time'),
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1E1E),
                              borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                              border: Border.all(color: Colors.grey.shade800, width: 1),
                            ),
                            child: ListTile(
                              leading: Icon(
                                Icons.calendar_today_outlined,
                                color: AppConstants.tealGradient[0],
                              ),
                              title: const Text(
                                'Event Date & Time',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                DateFormat('MMM d, yyyy  •  h:mm a').format(
                                  DateTime(
                                    _selectedDate.year,
                                    _selectedDate.month,
                                    _selectedDate.day,
                                    _selectedTime.hour,
                                    _selectedTime.minute,
                                  ),
                                ),
                                style: TextStyle(color: Colors.grey.shade400),
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => _selectDateTime(context),
                            ),
                          ),
                          const SizedBox(height: AppConstants.largePadding),

                          // Category Picker
                          _SectionHeader(
                            label: 'Select Categories (1-5) *',
                            hasError: _categoryError,
                          ),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: _allCategories.map((category) {
                              final isSelected = _selectedCategories.contains(category);
                              return GestureDetector(
                                onTap: () => _toggleCategory(category),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: isSelected
                                        ? const LinearGradient(
                                            colors: AppConstants.purpleGradient,
                                          )
                                        : null,
                                    color: isSelected ? null : const Color(0xFF1E1E1E),
                                    border: isSelected
                                        ? null
                                        : Border.all(
                                            color: _categoryError 
                                                ? Colors.red.shade700
                                                : Colors.grey.shade800,
                                          ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    category,
                                    style: TextStyle(
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.grey.shade400,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          if (_selectedCategories.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8, left: 12),
                              child: Text(
                                '${_selectedCategories.length}/5 categories selected',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ),
                          const SizedBox(height: 32),

                          // Submit Button at Bottom
                          BlocBuilder<EventBloc, EventState>(
                            builder: (context, state) {
                              final bool isLoading = state is EventLoading;
                              return SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: GradientButton(
                                  onPressed: isLoading ? null : _submitEvent,
                                  isLoading: isLoading,
                                  gradientColors: AppConstants.purpleGradient,
                                  borderRadius: 16,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Icon(Icons.add_circle_outline, size: 22),
                                      SizedBox(width: 8),
                                      Text(
                                        'Create Event',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// Re-usable helper widget
class _SectionHeader extends StatelessWidget {
  final String label;
  final bool hasError;
  
  const _SectionHeader({
    required this.label,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 12),
      child: Text(
        label,
        style: TextStyle(
          color: hasError ? Colors.red : Colors.grey.shade400,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }
}