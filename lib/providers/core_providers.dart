import 'package:provider/provider.dart';

import '../services/local_storage/local_storage_service.dart';
import '../services/mesh/mesh_ble_service.dart';
import '../services/mesh/mesh_contacts_service.dart';
import '../services/mesh/mesh_wifi_direct_service.dart';
import '../services/user/user_service.dart';
import '../repositories/user/user_repository.dart';

class CoreProviders {
  static List<Provider> providers = [
    Provider<LocalStorageService>(create: (_) => LocalStorageService()),

    Provider<UserService>(
      create: (context) => UserServiceImpl(context.read<LocalStorageService>()),
    ),

    Provider<UserRepository>(
      create: (context) => UserRepository(context.read<UserService>()),
    ),

    Provider<MeshBleService>(create: (_) => MeshBleService()),

    Provider<MeshContactsService>(create: (_) => MeshContactsService()),

    Provider<MeshWifiDirectService>(create: (_) => MeshWifiDirectService()),
  ];
}
