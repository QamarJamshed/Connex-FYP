import 'package:connex/repositories/conversation_repository.dart';
import 'package:connex/repositories/user/user_repository.dart';
import 'package:connex/services/local_storage/local_storage_service.dart';
import 'package:connex/services/mesh/mesh_contacts_service.dart';
import 'package:connex/services/mesh/mesh_wifi_direct_service.dart';
import 'package:connex/view_models/setting/settings_view_model.dart';
import 'package:provider/provider.dart';
import '../view_models/navigations/navigations_view_model.dart';

class ViewModelProviders {
  static List<ChangeNotifierProvider> providers = [
    // ---------------- SETTINGS ----------------
    ChangeNotifierProvider<SettingsViewModel>(
      create: (context) => SettingsViewModel(
        userRepository: context.read<UserRepository>(),
        localStorageService: context.read<LocalStorageService>(),
        meshContactsService: context.read<MeshContactsService>(),
        conversationRepository: context.read<ConversationRepository>(),
        meshWifiDirectService: context.read<MeshWifiDirectService>(),
      ),
    ),
    // ---------------- NAVIGATION ----------------
    ChangeNotifierProvider(create: (_) => NavigationViewModel()),
  ];
}
