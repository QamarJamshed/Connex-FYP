//To controll hte blue,wifi and gateway enable functions
abstract class MeshControlService {
  bool get bluetoothEnabled;
  bool get wifiDirectEnabled;
  bool get gatewayEnabled;

  Future<void> enableBluetooth(bool enabled);
  Future<void> enableWifiDirect(bool enabled);
  Future<void> enableGateway(bool enabled);
  Future<void> stopAll();
}
