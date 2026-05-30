import 'dart:async';
import 'package:connex/models/enums/add_contact_result.dart';
import 'package:connex/services/user/user_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '/models/contacts/contact_model.dart';
import '/repositories/contact/contacts_repository.dart';

/// ViewModel for the "Add Contact" screen
class AddContactViewModel extends ChangeNotifier {
  final ContactsRepository _repository;
  final UserService _userService;

  AddContactViewModel(this._repository, this._userService);

  /// Stream controller to emit results after contact is added
  final _resultController = StreamController<AddContactResult>.broadcast();
  Stream<AddContactResult> get results => _resultController.stream;

  /// Controllers for manual input
  final uidController = TextEditingController();
  final nameController = TextEditingController();

  bool _loading = false;
  bool get loading => _loading;

  bool _isScanning = false;
  bool get isScanning => _isScanning;

  String? _scannedUid;
  bool get hasScannedUid => _scannedUid != null;

  ContactModel? _lastAddedContact;
  ContactModel? get lastAddedContact => _lastAddedContact;

  // -------------------------
  // VALIDATION
  // -------------------------
  bool get canSubmit {
    final name = nameController.text.trim();

    if (hasScannedUid) return name.isNotEmpty;

    final uid = uidController.text.trim();
    return uid.startsWith('CX-') && uid.length == 11 && name.isNotEmpty;
  }

  // -------------------------
  // CLIPBOARD
  // -------------------------
  Future<void> pasteUid() async {
    final data = await Clipboard.getData('text/plain');
    if (data?.text == null) throw Exception('Clipboard empty');
    uidController.text = data!.text!.trim();
    notifyListeners();
  }

  // -------------------------
  // ADD CONTACT
  // -------------------------
  Future<void> addManualContact() => _addContact();
  Future<void> addQrContact() => _addContact();

  Future<void> _addContact() async {
    if (!canSubmit) return;

    _loading = true;
    notifyListeners();

    final enteredId = hasScannedUid ? _scannedUid! : uidController.text.trim();
    final myId = await _userService.getCurrentUserId();

    final result = await _repository.addContact(
      enteredId: enteredId,
      //need fix here
      currentUserId: '',
      displayName: nameController.text.trim(),
      transport: ContactTransport.internet,
    );
    if (result == AddContactResult.added ||
        result == AddContactResult.addedSelf) {
      _lastAddedContact = ContactModel(
        id: enteredId,
        name: nameController.text.trim(),
        transport: ContactTransport.internet,
      );
    }
    _resultController.add(result);

    _loading = false;
    notifyListeners();

    if (result != AddContactResult.alreadyExists) {
      _resetState();
    }
  }

  void undoLastAdd() {
    if (_lastAddedContact == null) return;
    _repository.removeContact(_lastAddedContact!.id);
    _lastAddedContact = null;
  }

  void resetAfterAdd() {
    _isScanning = false;
    _scannedUid = null;
    uidController.clear();
    nameController.clear();
    notifyListeners();
  }

  // -------------------------
  // QR SCANNING FLOW
  // -------------------------
  void startQrScan() {
    _isScanning = true;
    notifyListeners();
  }

  void setUidFromQR(String value) {
    _scannedUid = value.trim();
    uidController.text = _scannedUid!;
    _isScanning = false;
    notifyListeners();
  }

  // -------------------------
  // MANUAL INPUT UPDATES
  // -------------------------
  void updateUid(String value) {
    uidController.text = value.trim();
    notifyListeners();
  }

  void updateName(String value) {
    nameController.text = value;
    notifyListeners();
  }

  // -------------------------
  // HELPERS
  // -------------------------
  void _resetState() {
    _isScanning = false;
    _scannedUid = null;
    uidController.clear();
    nameController.clear();
  }

  /// Builds initials from name for avatars
  String buildInitials(String name) {
    final parts = name.split(' ').where((e) => e.isNotEmpty);
    return parts.map((e) => e[0]).take(2).join().toUpperCase();
  }

  @override
  void dispose() {
    _resultController.close();
    uidController.dispose();
    nameController.dispose();
    super.dispose();
  }
}
