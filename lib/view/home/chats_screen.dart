import 'package:connex/models/conversation/conversation_model.dart';
import 'package:connex/services/local_storage/local_storage_service.dart';
import 'package:connex/services/user/user_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:connex/repositories/contact/contacts_repository.dart';
import 'package:connex/repositories/conversation_repository.dart';
import 'package:connex/view_models/navigations/navigations_view_model.dart';
import 'package:connex/view_models/home/chats_screen_view_model.dart';
import 'package:connex/view/contacts/add_contact_sheet_wrapper.dart';
import 'package:connex/widgets/home/conversation_tile.dart';
import 'package:connex/widgets/home/empty_chats_widget.dart';
import '../chat/chat_screen.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final conversationRepo = context.read<ConversationRepository>();
    final contactsRepo = context.read<ContactsRepository>();
    final navigationVM = context.read<NavigationViewModel>();
    final localStorageService = context.read<LocalStorageService>();

    return ChangeNotifierProvider(
      create: (_) => ChatsScreenViewModel(
        conversationRepository: conversationRepo,
        contactsRepository: contactsRepo,
        navigationVM: navigationVM,
        localStorageService: localStorageService,
      ),
      child: const _ChatsView(),
    );
  }
}

class _ChatsView extends StatefulWidget {
  const _ChatsView();

  @override
  State<_ChatsView> createState() => _ChatsViewState();
}

class _ChatsViewState extends State<_ChatsView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final vm = context.watch<ChatsScreenViewModel>();
    final theme = Theme.of(context);

    return Container(
      color: theme.scaffoldBackgroundColor,
      child: RefreshIndicator(
        onRefresh: vm.refresh,
        child: vm.isLoading
            ? const Center(child: CircularProgressIndicator())
            : vm.filteredConversations.isEmpty
            ? EmptyChatsWidget(
                onStartNewChat: () async {
                  final result = await showModalBottomSheet<String>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    barrierColor: Colors.black54,
                    builder: (_) => AddContactSheetWrapper(
                      repository: context.read<ContactsRepository>(),
                      userService: context.read<UserService>(),
                    ),
                  );

                  if (result == null || result.trim().isEmpty) return;

                  if (!mounted) return;

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(peerId: result.trim()),
                    ),
                  );
                },
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                itemCount: vm.filteredConversations.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final convo = vm.filteredConversations[i];
                  final contact = vm.getContactForConversation(convo.peerId);

                  return ConversationTile(
                    conversation: convo,
                    contact: contact,
                    onTap: () async {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(peerId: convo.peerId),
                        ),
                      );
                    },
                    onLongPress: () {
                      _showConversationActions(context, vm, convo);
                    },
                  );
                },
              ),
      ),
    );
  }
}

void _showConversationActions(
  BuildContext context,
  ChatsScreenViewModel vm,
  ConversationModel convo,
) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete chat'),
              onTap: () async {
                Navigator.pop(context);

                await vm.deleteConversation(convo.conversationId);
              },
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.cleaning_services),
              title: const Text('Clear chat'),
              onTap: () async {
                Navigator.pop(context);
                await vm.clearConversation(convo.conversationId);
              },
            ),
          ],
        ),
      );
    },
  );
}
