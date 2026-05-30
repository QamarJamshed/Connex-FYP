import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrCodeSheet extends StatelessWidget {
  final String id;
  final String name;
  const QrCodeSheet({super.key, required this.id, required this.name});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = '{"id:$id","name:$name"}';
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24.0, 16.0, 24.0, 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 6.0,
              width: 72.0,
              decoration: BoxDecoration(
                color: theme.dividerColor.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(4.0),
              ),
            ),
            const SizedBox(height: 16.0),

            Text(
              "Your Connex QR Code",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20.0),

            Card(
              elevation: 0.0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: QrImageView(
                  data: data,
                  version: QrVersions.auto,
                  size: 180.0,
                  backgroundColor: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 12.0),
            Text(
              "let others scan this to connect with you",
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodyMedium?.color?.withValues(
                  alpha: 0.7,
                ),
              ),
            ),
            const SizedBox(height: 12.0),
          ],
        ),
      ),
    );
  }
}
