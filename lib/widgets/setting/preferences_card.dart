// lib/widgets/settings/preferences_card.dart
// Design ref: /mnt/data/setting2.png

import 'package:flutter/material.dart';

class PreferencesCard extends StatelessWidget {
  final bool isDarkMode;
  final bool notifications;
  final bool readReceipts;
  final bool deliveryReports;
  final bool highQualityMedia;

  final ValueChanged<bool> onDarkModeChanged;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<bool> onReadReceiptsChanged;
  final ValueChanged<bool> onDeliveryReportsChanged;
  final ValueChanged<bool> onHighQualityMediaChanged;

  const PreferencesCard({
    super.key,
    required this.isDarkMode,
    required this.notifications,
    required this.readReceipts,
    required this.deliveryReports,
    required this.highQualityMedia,
    required this.onDarkModeChanged,
    required this.onNotificationsChanged,
    required this.onReadReceiptsChanged,
    required this.onDeliveryReportsChanged,
    required this.onHighQualityMediaChanged,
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
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.tune, color: colors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                'Preferences',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _toggleRow(
            theme,
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            subtitle: 'Use app dark theme',
            value: isDarkMode,
            onChanged: onDarkModeChanged,
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          _toggleRow(
            theme,
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Message & connection alerts',
            value: notifications,
            onChanged: onNotificationsChanged,
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          _toggleRow(
            theme,
            icon: Icons.done_all_outlined,
            title: 'Read Receipts',
            subtitle: 'Send/receive read receipts',
            value: readReceipts,
            onChanged: onReadReceiptsChanged,
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          _toggleRow(
            theme,
            icon: Icons.assignment_turned_in_outlined,
            title: 'Delivery Reports',
            subtitle: 'Message delivery confirmations',
            value: deliveryReports,
            onChanged: onDeliveryReportsChanged,
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          _toggleRow(
            theme,
            icon: Icons.high_quality,
            title: 'High Quality Media',
            subtitle: 'Download media in high quality',
            value: highQualityMedia,
            onChanged: onHighQualityMediaChanged,
          ),
        ],
      ),
    );
  }

  Widget _toggleRow(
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
}
