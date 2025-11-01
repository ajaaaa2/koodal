import 'package:flutter/material.dart';
import 'dart:math' as math;

import 'package:flutter_application_1/presentation/pages/auth/login_page.dart';
import 'package:flutter_application_1/core/widgets/gradient_button.dart';
import 'package:flutter_application_1/core/utils/constants.dart';

class ModernWelcomePage extends StatefulWidget {
  const ModernWelcomePage({Key? key}) : super(key: key);

  @override
  State<ModernWelcomePage> createState() => _ModernWelcomePageState();
}

class _ModernWelcomePageState extends State<ModernWelcomePage>
    with TickerProviderStateMixin {
  // ... (State variables are unchanged)
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: 'Connect with\nLike-Minded People',
      description:
          'Discover and connect with people who share your passions and interests',
      icon: Icons.people_rounded,
      // --- USE CONSTANT ---
      gradient: AppConstants.purpleGradient,
    ),
    OnboardingData(
      title: 'Share Your\nMoments',
      description:
          'Post photos, videos, and stories to share your life with friends',
      icon: Icons.photo_camera_rounded,
      // --- USE CONSTANT ---
      gradient: AppConstants.pinkGradient,
    ),
    OnboardingData(
      title: 'Join Events &\nActivities',
      description:
          'Discover exciting events and activities happening around you',
      icon: Icons.event_rounded,
      // --- USE CONSTANT ---
      gradient: AppConstants.tealGradient,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      // --- USE CONSTANT ---
      duration: AppConstants.longDuration,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _nextPage() {
    // ... (Method is unchanged)
    if (_currentPage < _pages.length - 1) {
      setState(() => _currentPage++);
      _animationController.reset();
      _animationController.forward();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ModernLoginPage()),
      );
    }
  }

  void _skip() {
    // ... (Method is unchanged)
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const ModernLoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentData = _pages[_currentPage];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: currentData.gradient,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Skip Button
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  // --- USE CONSTANT ---
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: TextButton(
                    onPressed: _skip,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              Expanded(
                // ... (Expanded content is unchanged)
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _AnimatedCircle(
                          icon: currentData.icon,
                          gradient: currentData.gradient,
                        ),
                        const SizedBox(height: 60),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            currentData.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.2,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            currentData.description,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.9),
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Page Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (index) => _PageIndicator(isActive: index == _currentPage),
                ),
              ),
              const SizedBox(height: 40),

              // Next Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: currentData.gradient[0],
                      shape: RoundedRectangleBorder(
                        // --- USE CONSTANT ---
                        borderRadius: BorderRadius.circular(AppConstants.buttonRadius * 2.33), // 28
                      ),
                      elevation: 8,
                      shadowColor: Colors.black.withOpacity(0.3),
                    ),
                    child: Text(
                      _currentPage == _pages.length - 1
                          ? 'Get Started'
                          : 'Next',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

// ... (All the code from the top of the file down to the OnboardingData class is correct)
// ... (Keep all imports, _ModernWelcomePageState, build method, etc.)

class OnboardingData {
  final String title;
  final String description;
  final IconData icon;
  final List<Color> gradient;

  OnboardingData({
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
  });
}

// --- FIX: This should be a StatefulWidget ---
class _AnimatedCircle extends StatefulWidget {
  final IconData icon;
  final List<Color> gradient;

  const _AnimatedCircle({required this.icon, required this.gradient});

  @override
  State<_AnimatedCircle> createState() => _AnimatedCircleState();
}

// --- FIX: This state is correct as-is ---
class _AnimatedCircleState extends State<_AnimatedCircle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Animated rings
        ...List.generate(3, (index) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.scale(
                scale: 1 + (_controller.value * 0.5) + (index * 0.2),
                child: Opacity(
                  opacity: (1 - _controller.value) * (0.3 - index * 0.1),
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              );
            },
          );
        }),

        // Main icon circle
        Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          // --- FIX: Access widget properties with `widget.` ---
          child: Icon(widget.icon, size: 90, color: widget.gradient[0]),
        ),
      ],
    );
  }
}

class _PageIndicator extends StatelessWidget {
  // ... (This widget is correct and unchanged)
  final bool isActive;

  const _PageIndicator({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppConstants.shortDuration,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: isActive ? 32 : 8,
      height: AppConstants.smallPadding,
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.white.withOpacity(0.4),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}