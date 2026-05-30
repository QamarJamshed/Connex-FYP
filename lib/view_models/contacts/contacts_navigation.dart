import '/models/contacts/contact_model.dart';

abstract class ContactsNavigation {
  /// Open chat screen with given contact
  void openChat(ContactModel contact);
}
