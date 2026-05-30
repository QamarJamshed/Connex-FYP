import 'package:connex/models/conversation/conversation_model.dart';
import 'package:connex/repositories/conversation_repository.dart';
import 'package:connex/repositories/onboarding/onboarding_repository.dart';
import 'package:connex/services/local_storage/local_storage_service.dart';
import 'package:connex/view/setting/settings_screen.dart';
import 'package:connex/view_models/navigations/navigations_view_model.dart';
import 'package:connex/view_models/onboarding/onboarding_viewmodel.dart';
import 'package:connex/view_models/splash/splash_screen_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:connex/repositories/user/user_repository.dart';
import 'package:connex/view/chat/chat_screen.dart';
import 'package:connex/view/contacts/contacts_screen.dart';
import 'package:connex/view/home/main_navigation/main_navigation_screen.dart';
import 'package:connex/view/onboarding/onboarding_screen.dart';
import 'package:connex/view/setup_profile/setup_profile_screen.dart';
import 'package:connex/view/splash/splash_screen.dart';

import 'package:connex/view_models/setup_profile/setup_profile_view_model.dart';

class AppRoutes extends ChangeNotifier {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const setupProfile = '/setup-profile';
  static const home = '/home';
  static const chat = '/chat';
  static const contact = '/contacts';

  static Map<String, WidgetBuilder> routes = {
    splash: (context) => ChangeNotifierProvider(
      create: (_) => SplashViewModel(
        context.read<LocalStorageService>(),
        context.read<UserRepository>(),
      ),
      child: const SplashScreen(),
    ),

    onboarding: (context) => ChangeNotifierProvider(
      create: (_) => OnboardingViewModel(context.read<OnboardingRepository>()),
      child: const OnboardingScreen(),
    ),

    home: (context) => ChangeNotifierProvider(
      create: (_) => NavigationViewModel(),
      child: const MainNavigationScreen(),
    ),

    contact: (_) => const ContactsScreen(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case setupProfile:
        return MaterialPageRoute(
          builder: (context) => ChangeNotifierProvider(
            create: (_) =>
                SetupProfileViewModel(context.read<UserRepository>()),
            child: const SetupProfileScreen(),
          ),
        );

      case chat:
        final arg = settings.arguments;
        late final String peerId;

        if (arg is ConversationModel) {
          peerId = arg.peerId;
          return MaterialPageRoute(
            builder: (context) => ChatScreen(peerId: peerId),
          );
        } else if (arg is String) {
          // If a conversationId string is passed, fetch the conversation asynchronously
          return MaterialPageRoute(
            builder: (context) {
              final conversationRepo = Provider.of<ConversationRepository>(
                context,
                listen: false,
              );

              return FutureBuilder<ConversationModel>(
                future: conversationRepo.createOrFetchConversation(arg),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Scaffold(
                      body: Center(child: CircularProgressIndicator()),
                    );
                  } else if (snapshot.hasError) {
                    return Scaffold(
                      body: Center(
                        child: Text(
                          'Failed to load conversation: ${snapshot.error}',
                        ),
                      ),
                    );
                  } else if (!snapshot.hasData) {
                    return const Scaffold(
                      body: Center(child: Text('Conversation not found')),
                    );
                  }

                  final conversation = snapshot.data!;
                  return ChatScreen(peerId: conversation.peerId);
                },
              );
            },
          );
        } else {
          throw Exception(
            'ChatScreen requires a ConversationModel or conversationId (String).',
          );
        }

        // ignore: dead_code
        return null;
      case '/settings':
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
    }
    return null;
  }
}
