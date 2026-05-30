import 'package:connex/models/enums/delivery_status.dart';
import 'package:flutter/material.dart';
import 'package:connex/models/conversation/conversation_model.dart';
import 'package:connex/models/contacts/contact_model.dart';

import 'package:connex/models/enums/delivery_via.dart';

class ConversationTile extends StatelessWidget {
  final ConversationModel conversation;
  final ContactModel? contact;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  const ConversationTile({
    super.key,
    required this.conversation,
    this.contact,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Title
    final title = contact?.name ?? conversation.title;

    // Compute initials from name
    final initials = _computeInitials(contact?.name ?? title);

    // Determine online status
    final isOnline = contact != null
        ? contact!.status == ContactStatus.verified
        : false; // fallback if contact not available

    final lastMessage = conversation.lastMessagePreview;
    final time = _formatTime(conversation.lastMessageTime!);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        onLongPress: onLongPress,
        leading: Stack(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.2),
              child: Text(
                initials,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (isOnline)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.greenAccent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.scaffoldBackgroundColor,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Row(
          children: [
            if (lastMessage!.isNotEmpty)
              Expanded(
                child: Row(
                  children: [
                    _deliveryIcon(conversation.lastMessageStatus),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(width: 4),
            Icon(_viaIcon(conversation.via), size: 14),
            const SizedBox(width: 4),
            Text(
              'via ${_viaLabel(conversation.via)}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(time, style: theme.textTheme.bodySmall),
            if (conversation.unreadCount > 0)
              Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${conversation.unreadCount}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// ---------------- Helpers ----------------
  String _computeInitials(String name) {
    if (name.trim().isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  IconData _viaIcon(DeliveryVia via) {
    switch (via) {
      case DeliveryVia.mesh:
        return Icons.wifi_tethering;
      case DeliveryVia.offline:
        return Icons.signal_wifi_off;
      case DeliveryVia.server:
        return Icons.cloud;
    }
  }

  String _viaLabel(DeliveryVia via) {
    switch (via) {
      case DeliveryVia.mesh:
        return 'mesh';
      case DeliveryVia.server:
        return 'server';
      case DeliveryVia.offline:
        return 'offline';
    }
  }

  String _formatTime(DateTime t) {
    final now = DateTime.now();
    final diff = now.difference(t);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }

  Widget _deliveryIcon(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.sending:
        return const Icon(Icons.schedule, size: 16, color: Colors.grey);
      case DeliveryStatus.sent:
        return const Icon(Icons.check, size: 16, color: Colors.grey);
      case DeliveryStatus.delivered:
        return const Icon(Icons.done_all, size: 16, color: Colors.grey);
      case DeliveryStatus.seen:
        return const Icon(Icons.done_all, size: 16, color: Colors.blue);
    }
  }
}
