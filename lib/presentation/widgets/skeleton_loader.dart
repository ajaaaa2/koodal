import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_application_1/core/utils/constants.dart';

/// A base widget for all skeleton placeholders
class _SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final bool isCircle;
  final double borderRadius;

  const _SkeletonBox({
    this.width,
    required this.height,
    this.isCircle = false,
    this.borderRadius = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[850], // Base color for the skeleton
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// A skeleton placeholder for the Story Bubbles in the Home Page
class StoryItemSkeleton extends StatelessWidget {
  const StoryItemSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // The Shimmer widget provides the animation
    return Shimmer.fromColors(
      baseColor: Colors.grey[850]!,
      highlightColor: Colors.grey[800]!,
      child: Padding(
        // Use the same padding as your real _StoryItem
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.smallPadding / 1.33,
        ), // 6
        child: Column(
          children: const [
            _SkeletonBox(height: 70, isCircle: true),
            SizedBox(height: AppConstants.smallPadding / 2), // 4
            _SkeletonBox(width: 70, height: 11),
          ],
        ),
      ),
    );
  }
}

/// A skeleton placeholder for the Post Cards in the Home Page
class PostCardSkeleton extends StatelessWidget {
  const PostCardSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // The Shimmer widget provides the animation
    return Shimmer.fromColors(
      baseColor: Colors.grey[850]!,
      highlightColor: Colors.grey[800]!,
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header (matches PostCard header)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const _SkeletonBox(height: 36, isCircle: true),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _SkeletonBox(width: 100, height: 14),
                      SizedBox(height: 4),
                      _SkeletonBox(width: 50, height: 11),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8), // Space before image

            // Image (matches PostCard image)
            const _SkeletonBox(width: double.infinity, height: 400),

            // Bottom Text (matches likes and caption)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _SkeletonBox(width: 80, height: 14),
                  SizedBox(height: 8),
                  _SkeletonBox(width: 200, height: 14),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}