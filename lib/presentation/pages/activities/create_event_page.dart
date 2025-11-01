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
// --- 1. IMPORT THE NEW WIDGET ---
import 'package:flutter_application_1/core/widgets/modern_text_field.dart';

class CreateEventPage extends StatefulWidget {
  // ... (StatefulWidget is unchanged)
  const CreateEventPage({Key? key}) : super(key: key);

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  // ... (State variables and methods are unchanged)
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  XFile? _pickedImage;
  final Set<String> _selectedCategories = {};
  final List<String> _allCategories = [
    'Tech', 'Gaming', 'Outdoor', 'Music', 'Art', 'AI', 'Food', 'Sports',
  ];

  Future<void> _pickImage() async {
    // ... (Method is unchanged)
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
    }
  }

  Future<void> _selectDateTime(BuildContext context) async {
    // ... (Method is unchanged)
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null && pickedDate != _selectedDate) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: _selectedTime,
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
    // ... (Method is unchanged)
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
    });
  }

  void _submitEvent() {
    // ... (Method is unchanged)
    if (_formKey.currentState!.validate() &&
        _selectedCategories.isNotEmpty &&
        _pickedImage != null) {
      final finalDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );
      final newEvent = EventModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        description: _descriptionController.text,
        dateTime: finalDateTime,
        location: _locationController.text,
        organizer: 'Your Name', 
        categories: _selectedCategories.toList(),
        imageUrl: _pickedImage!.path,
      );
      context.read<EventBloc>().add(CreateEventEvent(newEvent));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields and select an image/category.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<EventBloc, EventState>(
      listener: (context, state) {
        // ... (BlocListener is unchanged)
        if (state is EventCreated) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Event created successfully! 🎉'),
              backgroundColor: AppConstants.tealGradient[0],
            ),
          );
        } else if (state is EventError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error creating event: ${state.message}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          // ... (AppBar is unchanged)
          title: const Text(
            'Create New Event',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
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
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.largePadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ... (Image Picker is unchanged)
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade800, width: 1),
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
                                    gradient: const LinearGradient(
                                      colors: AppConstants.purpleGradient,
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
                                const Text(
                                  'Upload Event Cover Image',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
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
                const SizedBox(height: 32),

                // --- 2. USE THE NEW WIDGET ---
                ModernTextField(
                  controller: _titleController,
                  label: 'Event Title',
                  hintText: 'Enter the event title',
                  icon: Icons.title,
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter a title' : null,
                ),
                const SizedBox(height: AppConstants.defaultPadding),
                ModernTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  hintText: 'What is the event about?',
                  icon: Icons.notes_outlined,
                  maxLines: 4,
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter a description' : null,
                ),
                const SizedBox(height: AppConstants.defaultPadding),
                ModernTextField(
                  controller: _locationController,
                  label: 'Location or URL',
                  hintText: 'Enter a physical address or URL',
                  icon: Icons.location_on_outlined,
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter a location' : null,
                ),
                const SizedBox(height: AppConstants.largePadding),

                // --- Date & Time Picker ---
                _SectionHeader(label: 'Date & Time'),
                Container(
                  // ... (Date/Time picker is unchanged)
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                    border: Border.all(color: Colors.grey.shade800, width: 1),
                  ),
                  child: ListTile(
                    leading:  Icon(
                      Icons.calendar_today_outlined,
                      color: AppConstants.tealGradient[0],
                    ),
                    title: const Text(
                      'Event Date & Time',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      DateFormat('MMM d, yyyy  •  h:mm a').format(
                        _selectedDate.add(
                          Duration(
                            hours: _selectedTime.hour,
                            minutes: _selectedTime.minute,
                          ),
                        ),
                      ),
                      style: TextStyle(color: Colors.grey.shade400),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _selectDateTime(context),
                  ),
                ),
                const SizedBox(height: AppConstants.largePadding),

                // --- Category Picker ---
                _SectionHeader(label: 'Select Categories (1+)'),
                Wrap(
                  // ... (Wrap is unchanged)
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
                              : Border.all(color: Colors.grey.shade800),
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
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Re-usable helper widget
class _SectionHeader extends StatelessWidget {
  // ... (Widget is unchanged)
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 12),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.grey.shade400,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }
}

// --- 3. DELETE THE _ModernEditTextField WIDGET ---