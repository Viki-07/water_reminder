import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Common background scaffold wrapper
    // We assume the child is the specific screen content (usually a Scaffold or just the body)
    // Actually, Scaffolds usually control their own backgroundColor.
    // If we want the background *behind* everything, we might need a specific structure.
    // The HydrationScreen used a Stack with Positioned.fill for background.
    // We can wrap the child in a Stack.

    return Stack(
      children: [
        // Background Gradient
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.4, 1.0],
                colors: [
                  Colors.white,
                  Color(0xFFF0F9FA), // Very light teal
                  Color(0xFFE6F4F6), // Light teal for bottom
                ],
              ),
            ),
          ),
        ),

        // Subtle radial glow behind the ring/top-right
        Positioned(
          top: -100,
          right: -100,
          child: Container(
            width: 400.w,
            height: 400.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  theme.colorScheme.primary.withOpacity(0.15),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // The Screen Content
        Positioned.fill(child: child),
      ],
    );
  }
}
