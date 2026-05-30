import 'dart:async';

/// Stub service for Wi-Fi Direct mesh communication
class MeshWifiDirectService {
  final StreamController<bool> _enabledController =
      StreamController.broadcast();

  bool _enabled = false;
  bool get isEnabled => _enabled;

  /// Stream to observe Wi-Fi Direct status
  Stream<bool> get enabledStream => _enabledController.stream;

  /// Enable or disable Wi-Fi Direct
  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    _enabledController.add(_enabled);
    // Here you would add real Wi-Fi Direct enabling logic
    await Future.delayed(const Duration(milliseconds: 100));
  }

  void dispose() {
    _enabledController.close();
  }
}
