import 'package:flutter/material.dart';
import 'package:connex/models/message/message_model.dart';
import 'package:connex/models/enums/delivery_status.dart';
import 'package:intl/intl.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final String currentUserId;

  const MessageBubble({
    super.key,
    required this.message,
    required this.currentUserId,
  });

  bool get isMe => message.fromMe || message.senderId == currentUserId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        margin: EdgeInsets.only(
          top: 6,
          bottom: 6,
          left: isMe ? 40 : 12,
          right: isMe ? 12 : 40,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isMe
              ? theme.colorScheme.primary.withValues(alpha: 0.9)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: isMe
                ? const Radius.circular(14)
                : const Radius.circular(2),
            bottomRight: isMe
                ? const Radius.circular(2)
                : const Radius.circular(14),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Message text
            Text(
              message.content,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isMe
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 4),

            // Time + delivery icon
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(message.timestamp),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color:
                        (isMe
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurface)
                            .withValues(alpha: 0.7),
                    fontSize: 11,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  _buildDeliveryIcon(theme),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryIcon(ThemeData theme) {
    switch (message.status) {
      case DeliveryStatus.sending:
        return Icon(
          Icons.access_time,
          size: 15,
          color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
        );
      case DeliveryStatus.sent:
        return Icon(
          Icons.check,
          size: 16,
          color: theme.colorScheme.onPrimary.withValues(alpha: .7),
        );
      case DeliveryStatus.delivered:
        return Icon(
          Icons.done_all,
          size: 16,
          color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
        );
      case DeliveryStatus.seen:
        return Icon(Icons.done_all, size: 16, color: Colors.blueAccent);
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inDays == 0) {
      return DateFormat.Hm().format(time);
    } else if (diff.inDays < 7) {
      return DateFormat('EEE HH:mm').format(time);
    } else {
      return DateFormat('dd/MM/yyyy').format(time);
    }
  }
}
