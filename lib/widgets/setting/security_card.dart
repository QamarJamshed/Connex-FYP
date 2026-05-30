// lib/widgets/settings/security_card.dart

import 'package:flutter/material.dart';

class SecurityCard extends StatelessWidget {
  final bool biometricEnabled;
  final bool twoStepEnabled;

  final ValueChanged<bool> onBiometricChanged;
  final ValueChanged<bool> onTwoStepChanged;

  final VoidCallback onOpenBlocked;
  final VoidCallback onOpenSessions;

  const SecurityCard({
    super.key,
    required this.biometricEnabled,
    required this.twoStepEnabled,
    required this.onBiometricChanged,
    required this.onTwoStepChanged,
    required this.onOpenBlocked,
    required this.onOpenSessions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.onSurface.withValues(alpha: 0.04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(text, colors),
          const SizedBox(height: 12),

          _buildToggleRow(
            theme,
            icon: Icons.fingerprint,
            title: 'Biometric lock',
            subtitle: 'Use fingerprint or face to unlock the app',
            value: biometricEnabled,
            onChanged: onBiometricChanged,
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          _buildToggleRow(
            theme,
            icon: Icons.verified_user_outlined,
            title: 'Two-Step Verification',
            subtitle: 'Extra security for your account',
            value: twoStepEnabled,
            onChanged: onTwoStepChanged,
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          _buildNavigationRow(
            theme,
            icon: Icons.block,
            title: 'Blocked Contacts',
            onTap: onOpenBlocked,
          ),

          const SizedBox(height: 12),

          _buildNavigationRow(
            theme,
            icon: Icons.devices,
            title: 'Session Activity',
            onTap: onOpenSessions,
          ),
        ],
      ),
    );
  }

  // -----------------------
  // Header
  // -----------------------
  Widget _buildHeader(TextTheme text, ColorScheme colors) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.lock_outline, color: colors.primary, size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          'Security & Privacy',
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  // -----------------------
  // Toggle row
  // -----------------------
  Widget _buildToggleRow(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final text = theme.textTheme;
    final colors = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, color: colors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: text.bodySmall?.copyWith(
                  color: text.bodySmall?.color?.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: colors.primary,
        ),
      ],
    );
  }

  // -----------------------
  // Navigation row
  // -----------------------
  Widget _buildNavigationRow(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final text = theme.textTheme;
    final colors = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest.withValues(alpha: 0.02),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: colors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: text.bodySmall?.color?.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}
