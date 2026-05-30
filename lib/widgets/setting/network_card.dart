import 'package:flutter/material.dart';

class NetworkCard extends StatelessWidget {
  final bool gatewayMode;
  final bool bluetoothMesh;
  final bool wifiDirect;

  final ValueChanged<bool> onGatewayModeChanged;
  final ValueChanged<bool> onBluetoothMeshChanged;
  final ValueChanged<bool> onWifiDirectChanged;

  const NetworkCard({
    super.key,
    required this.gatewayMode,
    required this.bluetoothMesh,
    required this.wifiDirect,
    required this.onGatewayModeChanged,
    required this.onBluetoothMeshChanged,
    required this.onWifiDirectChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.onSurface.withValues(alpha: 0.04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(colors, text),
          const SizedBox(height: 12),

          _buildToggleRow(
            theme,
            icon: Icons.cloud_circle_outlined,
            title: 'Gateway Mode',
            subtitle: 'Allow this device to relay messages for others',
            value: gatewayMode,
            onChanged: onGatewayModeChanged,
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          _buildToggleRow(
            theme,
            icon: Icons.bluetooth,
            title: 'Bluetooth Mesh',
            subtitle: 'Enable short-range mesh networking',
            value: bluetoothMesh,
            onChanged: onBluetoothMeshChanged,
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          _buildToggleRow(
            theme,
            icon: Icons.wifi_tethering,
            title: 'Wi-Fi Direct',
            subtitle: 'Enable Wi-Fi Direct connections',
            value: wifiDirect,
            onChanged: onWifiDirectChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ColorScheme colors, TextTheme text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.wifi, color: colors.primary, size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          'Network',
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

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
              const SizedBox(height: 4),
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
