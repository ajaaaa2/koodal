// lib/presentation/pages/auth/interests_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/pages/home/main_navigation.dart';
import 'package:flutter_application_1/core/widgets/gradient_button.dart';
import 'package:flutter_application_1/core/utils/constants.dart';

// --- 1. ADD IMPORTS ---
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_event.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';
// --------------------

class ModernInterestsPage extends StatefulWidget {
  const ModernInterestsPage({Key? key}) : super(key: key);

  @override
  State<ModernInterestsPage> createState() => _ModernInterestsPageState();
}

class _ModernInterestsPageState extends State<ModernInterestsPage>
    with TickerProviderStateMixin {
  // ... (State variables and lists are unchanged)
  final Set<String> _selectedInterests = {};
  late AnimationController _controller;

  final List<InterestItem> _interests = [
    InterestItem(
      'Gaming',
      Icons.sports_esports,
      AppConstants.purpleGradient[0],
    ),
    InterestItem('Music', Icons.music_note, AppConstants.pinkGradient[0]),
    InterestItem('Travel', Icons.flight, AppConstants.tealGradient[0]),
    InterestItem('Photography', Icons.camera_alt, AppConstants.pinkGradient[1]),
    InterestItem('Fitness', Icons.fitness_center, AppConstants.tealGradient[1]),
    InterestItem('Food', Icons.restaurant, AppConstants.pinkGradient[0]),
    InterestItem('Art', Icons.palette, AppConstants.purpleGradient[0]),
    InterestItem('Movies', Icons.movie, AppConstants.pinkGradient[1]),
    InterestItem('Reading', Icons.menu_book, AppConstants.tealGradient[0]),
    InterestItem('Tech', Icons.computer, AppConstants.purpleGradient[1]),
    InterestItem('Fashion', Icons.shopping_bag, AppConstants.pinkGradient[1]),
    InterestItem(
      'Sports',
      Icons.sports_basketball,
      AppConstants.tealGradient[1],
    ),
    InterestItem(
      'Cooking',
      Icons.local_dining,
      const Color(0xFFFF8E53),
    ), // This one wasn't in constants
    InterestItem('Dancing', Icons.music_note, AppConstants.pinkGradient[0]),
    InterestItem('Nature', Icons.nature, AppConstants.tealGradient[0]),
    InterestItem('Pets', Icons.pets, AppConstants.pinkGradient[1]),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      // --- USE CONSTANT ---
      duration: AppConstants.shortDuration,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleInterest(String interest) {
    setState(() {
      if (_selectedInterests.contains(interest)) {
        _selectedInterests.remove(interest);
      } else {
        _selectedInterests.add(interest);
        _controller.forward(from: 0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // --- 2. GET PROFILE STATE ---
    final profileState = context.watch<ProfileBloc>().state;
    final canContinue = _selectedInterests.length >= 3;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F0F0F), Color(0xFF1A1A1A), Color(0xFF0F0F0F)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                // --- USE CONSTANT ---
                padding: const EdgeInsets.all(AppConstants.largePadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Progress Bar
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              // --- USE CONSTANT ---
                              gradient: const LinearGradient(
                                colors: AppConstants.purpleGradient,
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        // --- USE CONSTANT ---
                        const SizedBox(width: AppConstants.smallPadding),
                        Expanded(
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade800,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Title
                    const Text(
                      'Choose Your\nInterests',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.2,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Subtitle
                    Text(
                      'Select at least 3 interests to personalize your experience',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade400,
                        height: 1.5,
                      ),
                    ),
                    // --- USE CONSTANT ---
                    const SizedBox(height: AppConstants.smallPadding),

                    // Counter
                    Container(
                      padding: const EdgeInsets.symmetric(
                        // --- USE CONSTANT ---
                        horizontal: AppConstants.defaultPadding,
                        vertical: AppConstants.smallPadding,
                      ),
                      decoration: BoxDecoration(
                        gradient: _selectedInterests.length >= 3
                            // --- USE CONSTANT ---
                            ? const LinearGradient(
                                colors: AppConstants.purpleGradient,
                              )
                            : null,
                        color: _selectedInterests.length >= 3
                            ? null
                            : Colors.grey.shade900,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_selectedInterests.length}/3 selected',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _selectedInterests.length >= 3
                              ? Colors.white
                              : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Interests Grid
              Expanded(
                child: GridView.builder(
                  // --- USE CONSTANT ---
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.largePadding,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.5,
                    // --- USE CONSTANT ---
                    crossAxisSpacing: AppConstants.defaultPadding,
                    mainAxisSpacing: AppConstants.defaultPadding,
                  ),
                  itemCount: _interests.length,
                  itemBuilder: (context, index) {
                    final interest = _interests[index];
                    final isSelected = _selectedInterests.contains(
                      interest.name,
                    );

                    return _InterestCard(
                      interest: interest,
                      isSelected: isSelected,
                      onTap: () => _toggleInterest(interest.name),
                    );
                  },
                ),
              ),

              // Continue Button
              Padding(
                // --- USE CONSTANT ---
                padding: const EdgeInsets.all(AppConstants.largePadding),
                child: Column(
                  children: [
                    if (!canContinue)
                      Padding(
                        // --- USE CONSTANT ---
                        padding: const EdgeInsets.only(
                          bottom: AppConstants.defaultPadding,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 16,
                              color: Colors.grey.shade600,
                            ),
                            // --- USE CONSTANT ---
                            const SizedBox(width: AppConstants.smallPadding),
                            Text(
                              'Select ${3 - _selectedInterests.length} more to continue',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    GradientButton(
                      // --- 3. UPDATE ONPRESSED LOGIC ---
                      onPressed: canContinue
                          ? () {
                              if (profileState is ProfileLoaded) {
                                final user = profileState.user;
                                // Create updated user with selected interests
                                final updatedUser = user.copyWith(
                                  interests: _selectedInterests.toList(),
                                );
                                // Dispatch event to save interests
                                context.read<ProfileBloc>().add(
                                      UpdateProfileEvent(updatedUser),
                                    );
                                
                                // Navigate to the main app
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => MainNavigation(),
                                  ),
                                );
                              } else {
                                // Show error if profile somehow isn't loaded
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Could not find user profile. Please try again.'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          : null,
                      // --- END OF UPDATE ---
                      // --- USE CONSTANT ---
                      gradientColors: AppConstants.purpleGradient,
                      child: const Text('Continue'),
                    ),
                    // --- USE CONSTANT ---
                    const SizedBox(height: AppConstants.defaultPadding),
                    TextButton(
                      onPressed: () {
                        Navigator.of(
                          context,
                        ).popUntil((route) => route.isFirst);
                      },
                      child: Text(
                        'Skip for now',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InterestItem {
  // ... (Class is unchanged)
  final String name;
  final IconData icon;
  final Color color;

  InterestItem(this.name, this.icon, this.color);
}

class _InterestCard extends StatelessWidget {
  // ... (Widget constructor is unchanged)
  final InterestItem interest;
  final bool isSelected;
  final VoidCallback onTap;

  const _InterestCard({
    required this.interest,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        // --- USE CONSTANT ---
        duration: AppConstants.shortDuration,
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [interest.color, interest.color.withOpacity(0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(20), // Could be a constant
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey.shade800,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: interest.color.withOpacity(0.4),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            // Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedScale(
                    scale: isSelected ? 1.1 : 1.0,
                    // --- USE CONSTANT ---
                    duration: AppConstants.shortDuration,
                    child: Icon(
                      interest.icon,
                      size: 40,
                      color: isSelected ? Colors.white : interest.color,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    interest.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),

            // Checkmark
            if (isSelected)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  // --- USE CONSTANT ---
                  padding: const EdgeInsets.all(
                    AppConstants.smallPadding / 2,
                  ), // 4
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        // --- USE CONSTANT ---
                        blurRadius: AppConstants.smallPadding, // 8
                      ),
                    ],
                  ),
                  child: Icon(Icons.check, size: 16, color: interest.color),
                ),
              ),
          ],
        ),
      ),
    );
  }
}