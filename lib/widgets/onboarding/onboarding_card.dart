import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class OnboardingCard extends StatelessWidget {
  final String iconPath; // use String path instead of IconData
  final String title;
  final String description;

  const OnboardingCard({
    super.key,
    required this.iconPath,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // --- SVG Icon ---
            SvgPicture.asset(
              iconPath,
              width: 48,
              height: 48,
              colorFilter: ColorFilter.mode(
                isDark ? Colors.white : theme.colorScheme.primary,
                BlendMode.srcIn,
              ),
            ),

            const SizedBox(height: 20.0),

            // --- Title ---
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 10.0),

            // --- Description ---
            Text(
              description,
              style: theme.textTheme.bodyMedium?.copyWith(
                // ignore: deprecated_member_use
                color: theme.textTheme.bodyMedium?.color?.withOpacity(0.4),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
