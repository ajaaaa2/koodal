
import 'package:flutter/material.dart';

class CachedAvatar extends StatelessWidget {
  final String? imageUrl;
  final String fallbackText;
  final double radius;
  final List<Color>? gradientColors;

  const CachedAvatar({
    Key? key,
    this.imageUrl,
    required this.fallbackText,
    this.radius = 20,
    this.gradientColors,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: gradientColors != null
            ? LinearGradient(colors: gradientColors!)
            : null,
      ),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        child: imageUrl != null
            ? CircleAvatar(
                radius: radius - 2,
                backgroundImage: NetworkImage(imageUrl!),
                onBackgroundImageError: (_, __) {},
                child: Container(), // Shows while loading
              )
            : CircleAvatar(
                radius: radius - 2,
                backgroundColor: Colors.transparent,
                child: Text(
                  fallbackText.isNotEmpty ? fallbackText[0].toUpperCase() : '?',
                  style: TextStyle(
                    fontSize: radius * 0.8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
      ),
    );
  }
}