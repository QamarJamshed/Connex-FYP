import 'package:connex/models/enums/add_contact_result.dart';
import '/models/contacts/contact_model.dart';

abstract class ContactsRepository {
  /// Stored contacts (Hive)
  Stream<List<ContactModel>> contactsStream();

  /// Nearby contacts discovered via mesh (ephemeral)
  Stream<List<ContactModel>> nearbyContactsStream();

  void startNearbyScan();
  void stopNearbyScan();

  Future<AddContactResult> addContact({
    required String enteredId,
    required String currentUserId,
    required String displayName,
    ContactTransport transport,
  });

  Future<void> removeContact(String contactId);
  Future<ContactModel?> getContact(String contactId);
}
