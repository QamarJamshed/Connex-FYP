import 'package:provider/provider.dart';
import 'package:hive/hive.dart';

import '../models/contacts/contact_model.dart';

import '../repositories/contact/contacts_repository.dart';
import '../repositories/contact/hive_contacts_repository.dart';
import '../repositories/conversation_repository.dart';
import '../repositories/onboarding/onboarding_repository.dart';

import '../services/local_storage/local_storage_service.dart';
import '../services/mesh/mesh_ble_service.dart';
import '../services/mesh/mesh_contacts_service.dart';

class RepositoryProviders {
  static List<Provider> providers = [
    // ---------------- CONTACTS ----------------
    Provider<ContactsRepository>(
      create: (context) => HiveContactsRepository(
        context.read<MeshContactsService>(),
        Hive.box<ContactModel>('contacts'),
      ),
    ),

    // ---------------- CONVERSATIONS ----------------
    Provider<ConversationRepository>(
      create: (context) => MeshConversationRepository(
        storage: context.read<LocalStorageService>(),
        mesh: context.read<MeshBleService>(),
        contactsRepository: context.read<ContactsRepository>(),
      ),
    ),

    // ---------------- ONBOARDING ----------------
    Provider<OnboardingRepository>(
      create: (context) =>
          OnboardingRepository(context.read<LocalStorageService>()),
    ),
  ];
}
