import 'package:flutter/material.dart';

class HelpCard extends StatelessWidget {
  final VoidCallback onHelpCenter;
  final VoidCallback onReport;
  final VoidCallback onContact;
  final String? appVersion;

  const HelpCard({
    super.key,
    required this.onHelpCenter,
    required this.onReport,
    required this.onContact,
    this.appVersion,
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

          _buildNavigationRow(
            theme,
            icon: Icons.question_mark_outlined,
            title: 'Help Center',
            onTap: onHelpCenter,
          ),

          const SizedBox(height: 12),

          _buildNavigationRow(
            theme,
            icon: Icons.report_outlined,
            title: 'Report a Problem',
            onTap: onReport,
          ),

          const SizedBox(height: 12),

          _buildNavigationRow(
            theme,
            icon: Icons.mail_outline,
            title: 'Contact Support',
            onTap: onContact,
          ),

          if (appVersion != null) ...[
            const SizedBox(height: 12),
            Divider(color: theme.dividerColor.withValues(alpha: 0.08)),
            const SizedBox(height: 10),
            Text('App version: $appVersion', style: text.bodySmall),
          ],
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
          child: Icon(Icons.help_outline, color: colors.primary, size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          'Help & Support',
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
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
