import 'package:flutter/material.dart';
import '/models/contacts/contact_model.dart';

class ContactTile extends StatelessWidget {
  final ContactModel contact;
  final VoidCallback? onTap;

  const ContactTile({super.key, required this.contact, this.onTap});

  /// Computes online status from ContactStatus
  bool get _isOnline => contact.status == ContactStatus.verified;

  /// Computes initials from name
  String get _initials {
    final parts = contact.name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              // Avatar + Online / Offline Indicator
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: theme.colorScheme.primary,
                    child: Text(
                      _initials,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (_isOnline)
                    Positioned(
                      bottom: -1,
                      right: -1,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: _getOnlineStatusColor(),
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
              const SizedBox(width: 12),

              // Main Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      contact.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),

                    // Transport / offline info
                    Row(
                      children: [
                        Icon(
                          _isOnline
                              ? _transportIcon(contact.transport)
                              : Icons.signal_wifi_off,
                          color: _isOnline
                              ? theme.colorScheme.primary
                              : theme.colorScheme.error,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _isOnline
                              ? _transportLabel(contact.transport)
                              : 'Offline',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: _isOnline
                                ? theme.textTheme.bodySmall?.color
                                : theme.colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Status (Pending/Verified)
                    if (contact.status == ContactStatus.pending)
                      _statusRow(
                        Icons.pending_actions,
                        "Pending",
                        theme.colorScheme.secondary,
                      ),
                    if (contact.status == ContactStatus.verified)
                      _statusRow(
                        Icons.check_circle,
                        "Verified",
                        theme.colorScheme.primary,
                      ),
                  ],
                ),
              ),

              // Chat Action
              IconButton(
                icon: Icon(
                  Icons.chat_bubble_outline,
                  color: theme.colorScheme.primary.withValues(alpha: 0.8),
                ),
                onPressed: onTap,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusRow(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(color: color, fontSize: 12)),
      ],
    );
  }

  // Transport helpers
  IconData _transportIcon(ContactTransport t) {
    switch (t) {
      case ContactTransport.internet:
        return Icons.wifi;
      case ContactTransport.gateway:
        return Icons.router;
      case ContactTransport.mesh:
        return Icons.bluetooth;
    }
  }

  String _transportLabel(ContactTransport t) {
    switch (t) {
      case ContactTransport.internet:
        return "Internet";
      case ContactTransport.gateway:
        return "Gateway";
      case ContactTransport.mesh:
        return "Mesh Network";
    }
  }

  Color _getOnlineStatusColor() {
    switch (contact.transport) {
      case ContactTransport.mesh:
        return Colors.blue;
      case ContactTransport.gateway:
        return Colors.orange;
      case ContactTransport.internet:
        return Colors.green;
    }
  }
}
