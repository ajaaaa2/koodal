import 'package:flutter/material.dart';

class GradientButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final List<Color> gradientColors;
  final bool isLoading;
  final double height;
  final double borderRadius;
  // --- 1. width property (already nullable, which is correct) ---
  final double? width;

  const GradientButton({
    Key? key,
    required this.onPressed,
    required this.child,
    required this.gradientColors,
    this.isLoading = false,
    this.height = 56.0,
    this.borderRadius = 28.0,
    // --- 2. FIX: SET default width to null ---
    this.width, // Was 'this.width = double.infinity'
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Use the first gradient color for the shadow
    final shadowColor = gradientColors.isNotEmpty
        ? gradientColors[0].withOpacity(0.5)
        : Colors.transparent;
    
    // Determine if the button is enabled
    final bool isEnabled = onPressed != null && !isLoading;

    return SizedBox(
      // --- 3. USE THE width PROPERTY ---
      width: width,
      height: height,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          // Use gradient only if enabled
          gradient: isEnabled
              ? LinearGradient(colors: gradientColors)
              : null,
          // Use a disabled color if not enabled
          color: isEnabled ? null : Colors.grey.shade900,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: isEnabled
              ? [
                  BoxShadow(
                    color: shadowColor,
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 24, // Consistent size for the spinner
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                )
              : DefaultTextStyle(
                  // Ensure text style is consistent
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isEnabled ? Colors.white : Colors.grey.shade700,
                  ),
                  child: child,
                ),
        ),
      ),
    );
  }
}