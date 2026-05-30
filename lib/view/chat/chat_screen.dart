import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/repositories/conversation_repository.dart';
import '/repositories/contact/contacts_repository.dart';
import '/services/local_storage/local_storage_service.dart';
import '/view_models/chat/chat_view_model.dart';
import '/widgets/chat/chat_input.dart';
import '/widgets/chat/message_bubble.dart';

class ChatScreen extends StatelessWidget {
  final String peerId;
  const ChatScreen({super.key, required this.peerId});

  @override
  Widget build(BuildContext context) {
    final conversationRepo = context.read<ConversationRepository>();
    final contactsRepo = context.read<ContactsRepository>();
    final storage = context.read<LocalStorageService>();

    return ChangeNotifierProvider(
      create: (_) => ChatViewModel(
        peerId: peerId,
        conversationRepository: conversationRepo,
        contactsRepository: contactsRepo,
        storage: storage,
      ),
      child: const _ChatView(),
    );
  }
}

class _ChatView extends StatefulWidget {
  const _ChatView();

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final vm = context.read<ChatViewModel>();
    vm.onNewMessage = _scrollToBottom;
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ChatViewModel>();
    final theme = Theme.of(context);

    if (vm.conversation == null || vm.currentUserId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        toolbarHeight: 72,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: _ChatTitle(vm: vm),
      ),
      body: Column(
        children: [
          Expanded(
            child: vm.messages.isEmpty
                ? Center(
                    child: Text(
                      'No messages yet — say hi 👋',
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                : ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                    physics: const BouncingScrollPhysics(),
                    itemCount: vm.messages.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    itemBuilder: (_, i) => MessageBubble(
                      message: vm.messages[i],
                      currentUserId: vm.currentUserId!,
                    ),
                  ),
          ),
          ChatInput(onSend: vm.sendMessage, canSend: vm.canSendMessage),
        ],
      ),
    );
  }
}

class _ChatTitle extends StatelessWidget {
  final ChatViewModel vm;
  const _ChatTitle({required this.vm});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final avatarText = vm.avatarText;
    final titleText =
        vm.contact?.name ?? vm.conversation?.title ?? 'Loading...';

    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.2),
          child: Text(
            avatarText,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titleText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(
                    vm.connectionIcon,
                    size: 14,
                    color: theme.textTheme.bodySmall?.color,
                  ),
                  const SizedBox(width: 4),
                  Text(vm.connectionText, style: theme.textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
