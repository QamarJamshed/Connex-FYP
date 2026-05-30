import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../view_models/setting/settings_view_model.dart';
import '../../widgets/setting/profile_card.dart';
import '../../widgets/setting/network_card.dart';
import '../../widgets/setting/preferences_card.dart';
import '../../widgets/setting/security_card.dart';
import '../../widgets/setting/help_card.dart';
import '../../widgets/setting/logout_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with AutomaticKeepAliveClientMixin {
  bool _loaded = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_loaded) return;
    _loaded = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SettingsViewModel>().loadSettings();
    });
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    final vm = context.read<SettingsViewModel>();

    // Show progress overlay
    final overlayEntry = OverlayEntry(
      builder: (_) => Container(
        color: Colors.black38,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(),
      ),
    );

    Overlay.of(context).insert(overlayEntry);

    // Perform logout
    await vm.logout();

    // Remove progress overlay safely
    overlayEntry.remove();

    // Navigate safely using microtask
    if (mounted) {
      Future.microtask(() {
        // ignore: use_build_context_synchronously
        Navigator.of(context).pushReplacementNamed('/setup-profile');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final theme = Theme.of(context);

    return Consumer<SettingsViewModel>(
      builder: (context, vm, child) {
        if (vm.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return Container(
          color: theme.scaffoldBackgroundColor,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            physics: const BouncingScrollPhysics(),
            children: [
              ProfileCard(
                displayName: vm.displayName ?? '',
                uniqueId: vm.uniqueId ?? '',
                onProfileTap: () {},
              ),
              const SizedBox(height: 18),

              NetworkCard(
                gatewayMode: vm.gatewayModeEnabled,
                bluetoothMesh: vm.bluetoothMeshEnabled,
                wifiDirect: vm.wifiDirectEnabled,
                onGatewayModeChanged: vm.setGatewayMode,
                onBluetoothMeshChanged: vm.setBluetoothMesh,
                onWifiDirectChanged: vm.setWifiDirect,
              ),
              const SizedBox(height: 18),

              PreferencesCard(
                isDarkMode: vm.isDarkMode,
                notifications: vm.notificationsEnabled,
                readReceipts: vm.readReceiptsEnabled,
                deliveryReports: vm.deliveryReportsEnabled,
                highQualityMedia: vm.highQualityMedia,
                onDarkModeChanged: vm.setDarkMode,
                onNotificationsChanged: vm.setNotifications,
                onReadReceiptsChanged: vm.setReadReceipts,
                onDeliveryReportsChanged: vm.setDeliveryReports,
                onHighQualityMediaChanged: vm.setHighQualityMedia,
              ),
              const SizedBox(height: 18),

              SecurityCard(
                biometricEnabled: vm.biometricEnabled,
                twoStepEnabled: vm.twoStepEnabled,
                onBiometricChanged: vm.setBiometricEnabled,
                onTwoStepChanged: vm.setTwoStepEnabled,
                onOpenBlocked: () => vm.openBlockedUsers(context),
                onOpenSessions: () => vm.openActiveSessions(context),
              ),
              const SizedBox(height: 18),

              HelpCard(
                onHelpCenter: () => vm.openHelpCenter(context),
                onReport: () => vm.reportIssue(context),
                onContact: () => vm.contactSupport(context),
                appVersion: context.select(
                  (SettingsViewModel s) => s.appVersion,
                ),
              ),
              const SizedBox(height: 22),

              LogoutCard(onLogoutPressed: _confirmLogout),
            ],
          ),
        );
      },
    );
  }
}
