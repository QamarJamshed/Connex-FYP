import 'package:flutter/material.dart';

class EmptyChatsWidget extends StatelessWidget {
  final VoidCallback onStartNewChat;
  const EmptyChatsWidget({super.key, required this.onStartNewChat});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 120.0,
              width: 120.0,
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Icon(
                Icons.chat_bubble_outline,
                size: 56.0,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 18.0),
            Text('No chats yet', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8.0),
            Text(
              'Start a conversation by adding unique id or scanning QR code. Your messages will appear here.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodyMedium?.color?.withValues(
                  alpha: 0.7,
                ),
              ),
            ),
            const SizedBox(height: 20.0),
            ElevatedButton.icon(
              onPressed: onStartNewChat,
              icon: const Icon(Icons.person_add),
              label: const Text('Start your first chat'),
            ),
          ],
        ),
      ),
    );
  }
}
