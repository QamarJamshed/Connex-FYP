import 'dart:async';
import '/models/contacts/contact_model.dart';

/// MeshContactsService handles scanning and broadcasting contacts
class MeshContactsService {
  final StreamController<List<ContactModel>> _nearbyController =
      StreamController.broadcast();
  final StreamController<List<ContactModel>> _onlineController =
      StreamController.broadcast();

  bool _scanning = false;

  /// Real-time stream of online contacts
  Stream<List<ContactModel>> onlineContactsStream() => _onlineController.stream;

  /// Real-time stream of nearby contacts
  Stream<List<ContactModel>> nearbyContactsStream() => _nearbyController.stream;

  /// Starts nearby contact discovery (BLE / Mesh)
  void startScan() {
    if (_scanning) return;
    _scanning = true;

    Timer.periodic(const Duration(seconds: 2), (timer) async {
      if (!_scanning) {
        timer.cancel();
        return;
      }

      // Fetch nearby contacts from backend or Mesh
      final contacts = await fetchNearbyContacts();
      _nearbyController.add(contacts);
    });
  }

  /// Stops scanning
  void stopScan() {
    _scanning = false;
  }

  /// Simulate fetching nearby contacts from Mesh or BLE
  Future<List<ContactModel>> fetchNearbyContacts() async {
    return [];
  }

  /// Stream online contacts from server
  void updateOnlineContacts(List<ContactModel> contacts) {
    _onlineController.add(contacts);
  }

  /// Add a contact to backend
  Future<void> addContact(ContactModel contact) async {}

  void dispose() {
    _nearbyController.close();
    _onlineController.close();
  }
}
