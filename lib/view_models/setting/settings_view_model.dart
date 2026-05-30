import 'package:connex/repositories/conversation_repository.dart';
import 'package:connex/repositories/user/user_repository.dart';
import 'package:connex/services/local_storage/local_storage_service.dart';
import 'package:connex/services/mesh/mesh_contacts_service.dart';
import 'package:connex/services/mesh/mesh_wifi_direct_service.dart';

import 'package:flutter/material.dart';

class SettingsViewModel extends ChangeNotifier {
  // -----------------------------
  // Repositories / Services
  // -----------------------------
  final UserRepository _userRepository;
  final LocalStorageService _localStorageService;
  final MeshContactsService _meshContactsService;
  final MeshWifiDirectService _meshWifiDirectService;

  SettingsViewModel({
    required UserRepository userRepository,
    required LocalStorageService localStorageService,
    required MeshContactsService meshContactsService,
    required ConversationRepository conversationRepository,
    required MeshWifiDirectService meshWifiDirectService,
  }) : _userRepository = userRepository,
       _localStorageService = localStorageService,
       _meshContactsService = meshContactsService,
       _meshWifiDirectService = meshWifiDirectService;

  // -----------------------------
  // Lifecycle & internal state
  // -----------------------------
  bool _initialized = false;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoggingOut = false;
  bool get isLoggingOut => _isLoggingOut;

  // -----------------------------
  // Profile (ProfileCard)
  // -----------------------------
  bool _hasProfile = false;
  bool get hasProfile => _hasProfile;

  String? _displayName;
  String? get displayName => _displayName;

  String? _fullName;
  String? get fullName => _fullName;

  String? _uniqueId;
  String? get uniqueId => _uniqueId;

  // -----------------------------
  // Preferences (PreferencesCard)
  // -----------------------------
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  bool _readReceiptsEnabled = true;
  bool get readReceiptsEnabled => _readReceiptsEnabled;

  bool _deliveryReportsEnabled = true;
  bool get deliveryReportsEnabled => _deliveryReportsEnabled;

  bool _highQualityMedia = false;
  bool get highQualityMedia => _highQualityMedia;

  // -----------------------------
  // Network (NetworkCard)
  // -----------------------------
  bool _gatewayModeEnabled = false;
  bool get gatewayModeEnabled => _gatewayModeEnabled;

  bool _bluetoothMeshEnabled = false;
  bool get bluetoothMeshEnabled => _bluetoothMeshEnabled;

  bool _wifiDirectEnabled = false;
  bool get wifiDirectEnabled => _wifiDirectEnabled;

  // -----------------------------
  // Security
  // -----------------------------
  bool _biometricEnabled = false;
  bool get biometricEnabled => _biometricEnabled;

  bool _twoStepEnabled = false;
  bool get twoStepEnabled => _twoStepEnabled;

  // -----------------------------
  // App info
  // -----------------------------
  String? _appVersion;
  String? get appVersion => _appVersion;

  // -----------------------------
  // Internal helper
  // -----------------------------
  void _update(VoidCallback fn) {
    fn();
    notifyListeners();
  }

  // -----------------------------
  // Lifecycle: Load Settings
  // -----------------------------
  Future<void> loadSettings() async {
    if (_initialized) return;
    _initialized = true;

    _update(() => _isLoading = true);

    // Load profile
    final user = await _userRepository.getCurrentUser();
    if (user != null) {
      setProfile(
        displayName: user.name,
        fullName: user.username,
        uniqueId: user.id,
      );
    }

    // Load preferences
    _isDarkMode = await _localStorageService.getDarkMode() ?? false;
    _notificationsEnabled =
        await _localStorageService.getNotifications() ?? true;
    _readReceiptsEnabled = await _localStorageService.getReadReceipts() ?? true;
    _deliveryReportsEnabled =
        await _localStorageService.getDeliveryReports() ?? true;
    _highQualityMedia =
        await _localStorageService.getHighQualityMedia() ?? false;

    // Load security settings
    _biometricEnabled = await _localStorageService.getBiometric() ?? false;
    _twoStepEnabled = await _localStorageService.getTwoStep() ?? false;

    // Load network toggles from storage (optional, ready for backend)
    _wifiDirectEnabled = await _localStorageService.getWifiDirect() ?? false;
    // Bluetooth Mesh and Gateway only in-memory for now

    _update(() => _isLoading = false);
  }

  // -----------------------------
  // Preferences setters
  // -----------------------------
  void setDarkMode(bool enabled) {
    _update(() => _isDarkMode = enabled);
    _localStorageService.setDarkMode(enabled);
  }

  void setNotifications(bool enabled) {
    _update(() => _notificationsEnabled = enabled);
    _localStorageService.setNotifications(enabled);
  }

  void setReadReceipts(bool enabled) {
    _update(() => _readReceiptsEnabled = enabled);
    _localStorageService.setReadReceipts(enabled);
  }

  void setDeliveryReports(bool enabled) {
    _update(() => _deliveryReportsEnabled = enabled);
    _localStorageService.setDeliveryReports(enabled);
  }

  void setHighQualityMedia(bool enabled) {
    _update(() => _highQualityMedia = enabled);
    _localStorageService.setHighQualityMedia(enabled);
  }

  void setBiometricEnabled(bool enabled) {
    _update(() => _biometricEnabled = enabled);
    _localStorageService.setBiometric(enabled);
  }

  void setTwoStepEnabled(bool enabled) {
    _update(() => _twoStepEnabled = enabled);
    _localStorageService.setTwoStep(enabled);
  }

  // -----------------------------
  // Network setters
  // -----------------------------
  void setGatewayMode(bool enabled) {
    _update(() {
      _gatewayModeEnabled = enabled;
      if (enabled && !_bluetoothMeshEnabled && !_wifiDirectEnabled) {
        _bluetoothMeshEnabled = true;
      }
    });
  }

  void setBluetoothMesh(bool enabled) {
    _update(() => _bluetoothMeshEnabled = enabled);
    if (enabled) {
      _meshContactsService.startScan();
    } else {
      _meshContactsService.stopScan();
      if (!_wifiDirectEnabled) _gatewayModeEnabled = false;
    }
  }

  Future<void> setWifiDirect(bool enabled) async {
    _update(() => _wifiDirectEnabled = enabled);
    await _meshWifiDirectService.setEnabled(enabled);
    _localStorageService.setWifiDirect(enabled);
  }

  // -----------------------------
  // Security Actions (for SecurityCard)
  // -----------------------------
  Future<void> openBlockedUsers(BuildContext context) async {
    // Stub: Show a dialog saying feature not implemented yet
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Blocked Users'),
        content: const Text(
          'Blocked users functionality is not implemented yet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> openActiveSessions(BuildContext context) async {
    // Stub: Show a dialog saying feature not implemented yet
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Active Sessions'),
        content: const Text(
          'Active sessions functionality is not implemented yet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // -----------------------------
  // HelpCard Actions (for HelpCard)
  // -----------------------------
  Future<void> openHelpCenter(BuildContext context) async {
    // Stub: Show a dialog saying feature not implemented yet
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Help Center'),
        content: const Text('Help center is not implemented yet.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> reportIssue(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report'),
        content: const Text(
          'Report issue functionality is not implemented yet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> contactSupport(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Contact Support'),
        content: const Text(
          'Contact support functionality is not implemented yet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // -----------------------------
  // Logout
  // -----------------------------
  Future<void> logout() async {
    if (_isLoggingOut) return;

    _update(() => _isLoggingOut = true);

    // Stop mesh scanning
    _meshContactsService.stopScan();

    // Clear only user-specific data, NOT onboarding
    await _localStorageService.clearSecureStorage();

    _update(() => _isLoggingOut = false);
  }

  // -----------------------------
  // Profile setters
  // -----------------------------
  void setProfile({String? displayName, String? fullName, String? uniqueId}) {
    _update(() {
      _displayName = displayName;
      _fullName = fullName;
      _uniqueId = uniqueId;
      _hasProfile = displayName != null || fullName != null || uniqueId != null;
    });
  }

  // -----------------------------
  // App version
  // -----------------------------
  void setAppVersion(String version) => _update(() => _appVersion = version);
}
