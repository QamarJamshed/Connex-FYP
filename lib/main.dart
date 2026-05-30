import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'app/app_routes.dart';

import 'models/contacts/contact_model.dart';
import 'models/conversation/conversation_model.dart';
import 'models/enums/delivery_status.dart';
import 'models/enums/delivery_via.dart';
import 'models/message/message_model.dart';

import 'providers/core_providers.dart';
import 'providers/repository_providers.dart';
import 'providers/viewmodel_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ------------------ HIVE ------------------
  await Hive.initFlutter();
  Hive.registerAdapter(ConversationModelAdapter());
  Hive.registerAdapter(MessageModelAdapter());
  Hive.registerAdapter(DeliveryStatusAdapter());
  Hive.registerAdapter(DeliveryViaAdapter());
  Hive.registerAdapter(ContactTransportAdapter());
  Hive.registerAdapter(ContactStatusAdapter());
  Hive.registerAdapter(ContactModelAdapter());

  await Hive.openBox<ContactModel>('contacts');
  await Hive.openBox<ConversationModel>('conversations');
  await Hive.openBox<MessageModel>('messages');

  // ------------------ RUN APP ------------------
  runApp(
    MultiProvider(
      providers: [
        ...CoreProviders.providers,
        ...RepositoryProviders.providers,
        ...ViewModelProviders.providers,
      ],
      child: const ConnexApp(),
    ),
  );
}

class ConnexApp extends StatelessWidget {
  const ConnexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Connex',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: AppRoutes.routes,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
