import 'dart:async';
import 'package:connex/models/enums/add_contact_result.dart';
import 'package:hive/hive.dart';
import '/models/contacts/contact_model.dart';
import '/services/mesh/mesh_contacts_service.dart';
import 'contacts_repository.dart';

class HiveContactsRepository implements ContactsRepository {
  final MeshContactsService _meshService;
  final Box<ContactModel> _box;

  StreamSubscription<List<ContactModel>>? _nearbySub;

  HiveContactsRepository(this._meshService, this._box);

  // -----------------------------
  // STORED CONTACTS (Hive)
  // -----------------------------
  @override
  Stream<List<ContactModel>> contactsStream() async* {
    yield _readSorted();
    yield* _box.watch().map((_) => _readSorted());
  }

  List<ContactModel> _readSorted() {
    final list = _box.values.toList();

    list.sort((a, b) {
      if (a.isSelf) return -1;
      if (b.isSelf) return 1;
      return a.name.compareTo(b.name);
    });

    return list;
  }

  // -----------------------------
  // NEARBY CONTACTS (Mesh only)
  // -----------------------------
  @override
  Stream<List<ContactModel>> nearbyContactsStream() {
    return _meshService.nearbyContactsStream();
  }

  @override
  void startNearbyScan() {
    _meshService.startScan();
  }

  @override
  void stopNearbyScan() {
    _meshService.stopScan();
    _nearbySub?.cancel();
    _nearbySub = null;
  }

  // -----------------------------
  // CONTACT MANAGEMENT
  // -----------------------------
  @override
  Future<AddContactResult> addContact({
    required String enteredId,
    required String currentUserId,
    required String displayName,

    //need to fix this like it show the transport status in realtime
    ContactTransport transport = ContactTransport.mesh,
  }) async {
    //  Duplicate check
    if (_box.containsKey(enteredId)) {
      return AddContactResult.alreadyExists;
    }

    //  Self contact
    if (enteredId == currentUserId) {
      final selfContact = ContactModel(
        id: enteredId,
        name: "You",
        transport: ContactTransport.internet,
        status: ContactStatus.verified,
        isSelf: true,
      );

      await _box.put(enteredId, selfContact);
      return AddContactResult.addedSelf;
    }

    //  Normal contact
    final contact = ContactModel(
      id: enteredId,
      name: displayName, // temporary until discovered
      transport: transport,
      status: ContactStatus.pending,
    );

    await _box.put(enteredId, contact);
    return AddContactResult.added;
  }

  @override
  Future<void> removeContact(String contactId) async {
    final contact = _box.get(contactId);

    if (contact?.isSelf == true) {
      return; // silently block
    }

    await _box.delete(contactId);
  }

  @override
  Future<ContactModel?> getContact(String contactId) async {
    return _box.get(contactId);
  }

  void dispose() {
    _nearbySub?.cancel();
  }
}
