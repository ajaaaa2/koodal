import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/pages/home/main_navigation.dart';
import 'package:flutter_application_1/presentation/pages/profile/edit_profile_page.dart';

class ModernInterestsPage extends StatefulWidget {
  const ModernInterestsPage({Key? key}) : super(key: key);

  @override
  State<ModernInterestsPage> createState() => _ModernInterestsPageState();
}

class _ModernInterestsPageState extends State<ModernInterestsPage>
    with TickerProviderStateMixin {
  final Set<String> _selectedInterests = {};
  late AnimationController _controller;

  final List<InterestItem> _interests = [
    InterestItem('Gaming', Icons.sports_esports, const Color(0xFF667eea)),
    InterestItem('Music', Icons.music_note, const Color(0xFFf093fb)),
    InterestItem('Travel', Icons.flight, const Color(0xFF4ECDC4)),
    InterestItem('Photography', Icons.camera_alt, const Color(0xFFFF6B6B)),
    InterestItem('Fitness', Icons.fitness_center, const Color(0xFF44A08D)),
    InterestItem('Food', Icons.restaurant, const Color(0xFFf093fb)),
    InterestItem('Art', Icons.palette, const Color(0xFF667eea)),
    InterestItem('Movies', Icons.movie, const Color(0xFFFF6B6B)),
    InterestItem('Reading', Icons.menu_book, const Color(0xFF4ECDC4)),
    InterestItem('Tech', Icons.computer, const Color(0xFF764ba2)),
    InterestItem('Fashion', Icons.shopping_bag, const Color(0xFFf5576c)),
    InterestItem('Sports', Icons.sports_basketball, const Color(0xFF44A08D)),
    InterestItem('Cooking', Icons.local_dining, const Color(0xFFFF8E53)),
    InterestItem('Dancing', Icons.music_note, const Color(0xFFf093fb)),
    InterestItem('Nature', Icons.nature, const Color(0xFF4ECDC4)),
    InterestItem('Pets', Icons.pets, const Color(0xFFFF6B6B)),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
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
                padding: const EdgeInsets.all(24),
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
                              gradient: const LinearGradient(
                                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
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
                    const SizedBox(height: 8),

                    // Counter
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: _selectedInterests.length >= 3
                            ? const LinearGradient(
                                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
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
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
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
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    if (!canContinue)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 16,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 8),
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
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          gradient: canContinue
                              ? const LinearGradient(
                                  colors: [
                                    Color(0xFF667eea),
                                    Color(0xFF764ba2),
                                  ],
                                )
                              : null,
                          color: canContinue ? null : Colors.grey.shade900,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: canContinue
                              ? [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF667eea,
                                    ).withOpacity(0.5),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                        child: ElevatedButton(
                          onPressed: canContinue
                              ? () {
                                  // Navigate to main app
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => MainNavigation(),
                                    ),
                                  );
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            disabledBackgroundColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: canContinue
                                  ? Colors.white
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () {
                        // Skip to main app
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const MainNavigation(), // MainNavigation
                          ),
                        );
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
  final String name;
  final IconData icon;
  final Color color;

  InterestItem(this.name, this.icon, this.color);
}

class _InterestCard extends StatelessWidget {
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
        duration: const Duration(milliseconds: 300),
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
          borderRadius: BorderRadius.circular(20),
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
                    duration: const Duration(milliseconds: 300),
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
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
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
