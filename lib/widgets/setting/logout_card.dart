// lib/widgets/settings/logout_card.dart

import 'package:flutter/material.dart';

class LogoutCard extends StatelessWidget {
  final VoidCallback onLogoutPressed;

  const LogoutCard({super.key, required this.onLogoutPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;

    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onLogoutPressed,
        icon: Icon(Icons.logout, color: colors.onError),
        label: Text(
          'Sign Out',
          style: text.bodyLarge?.copyWith(
            color: colors.onError,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: colors.error,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
