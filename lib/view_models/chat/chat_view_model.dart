import 'dart:async';
import 'package:flutter/material.dart';
import '/models/contacts/contact_model.dart';
import '/models/conversation/conversation_model.dart';
import '/models/message/message_model.dart';
import '/models/enums/delivery_via.dart';
import '/models/enums/delivery_status.dart';
import '/repositories/conversation_repository.dart';
import '/repositories/contact/contacts_repository.dart';
import '/services/local_storage/local_storage_service.dart';

class ChatViewModel extends ChangeNotifier {
  final String peerId;
  final ConversationRepository conversationRepository;
  final ContactsRepository contactsRepository;
  final LocalStorageService storage;

  ChatViewModel({
    required this.peerId,
    required this.conversationRepository,
    required this.contactsRepository,
    required this.storage,
  }) {
    _init();
  }

  // ----------------- STATE -----------------
  ContactModel? contact;
  ConversationModel? conversation;
  List<MessageModel> messages = [];
  String? currentUserId;
  bool canSendMessage = false;

  StreamSubscription<List<ConversationModel>>? _convoSub;

  // ----------------- INITIALIZATION -----------------
  Future<void> _init() async {
    currentUserId = (await storage.getUserModel())?.id;

    // Load contact
    contact = await contactsRepository.getContact(peerId);

    // Load or create conversation
    conversation = await conversationRepository.fetchConversation(peerId);

    // If conversation doesn't exist, create it
    conversation ??= await storage.getOrCreateConversation(peerId);

    // Load initial messages
    messages = storage.getMessages(conversation!.conversationId);

    canSendMessage = currentUserId != null;

    // Listen to updates
    _convoSub = conversationRepository.conversationsStream.listen((convosList) {
      final convos = convosList.where(
        (c) => c.conversationId == conversation?.conversationId,
      );
      if (convos.isNotEmpty) {
        conversation = convos.first;

        if (conversation != null) {
          messages = storage.getMessages(conversation!.conversationId);
          notifyListeners();
          _scrollToBottom?.call();
        }
      }
    });

    notifyListeners();
    _scrollToBottom?.call();
  }

  @override
  void dispose() {
    _convoSub?.cancel();
    super.dispose();
  }

  // ----------------- SCROLL CALLBACK -----------------
  VoidCallback? _scrollToBottom;
  set onNewMessage(VoidCallback callback) => _scrollToBottom = callback;

  // ----------------- SEND MESSAGE -----------------
  Future<void> sendMessage(String content) async {
    if (!canSendMessage || content.trim().isEmpty || currentUserId == null) {
      return;
    }
    conversation ??= await storage.getOrCreateConversation(peerId);

    final convo = await storage.getOrCreateConversation(peerId);
    final msg = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      conversationId: convo.conversationId,
      senderId: currentUserId!,
      receiverId: peerId,
      content: content.trim(),
      timestamp: DateTime.now(),
      fromMe: true,
      status: DeliveryStatus.sending,
      via: DeliveryVia.offline, // Will be updated when sent via mesh/internet
    );

    // Save outgoing message
    await conversationRepository.addMessage(msg);

    // Update local list
    messages.add(msg);
    notifyListeners();

    _scrollToBottom?.call();
  }

  // ----------------- CONNECTION STATUS -----------------
  IconData get connectionIcon {
    if (contact == null) return Icons.help_outline;

    switch (contact!.status) {
      case ContactStatus.verified:
        return Icons.circle;
      case ContactStatus.pending:
      case ContactStatus.offline:
        return Icons.circle_outlined;
    }
  }

  String get connectionText {
    if (contact == null) return 'Unknown';

    switch (contact!.status) {
      case ContactStatus.verified:
        return 'Online';
      case ContactStatus.pending:
        return 'Pending';
      case ContactStatus.offline:
        return 'Offline';
    }
  }

  // ----------------- HELPER: Avatar Text -----------------
  String get avatarText {
    if (contact != null) {
      final parts = contact!.name.trim().split(' ');
      if (parts.length == 1) return parts[0][0].toUpperCase();
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return '?';
  }
}
