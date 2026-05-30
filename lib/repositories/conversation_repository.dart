import 'dart:async';
import 'package:connex/models/conversation/conversation_model.dart';
import 'package:connex/models/enums/delivery_status.dart';
import 'package:connex/models/enums/delivery_via.dart';
import 'package:connex/models/message/message_model.dart';
import 'package:connex/repositories/contact/contacts_repository.dart';
import 'package:connex/services/local_storage/local_storage_service.dart';
import 'package:connex/services/mesh/mesh_ble_service.dart';

abstract class ConversationRepository {
  Stream<List<ConversationModel>> get conversationsStream;

  Future<ConversationModel> createOrFetchConversation(String peerId);
  Future<void> addMessage(MessageModel message);
  Future<void> deleteConversation(String conversationId);

  Future<List<ConversationModel>> fetchConversations({String? query});
  Future<ConversationModel?> fetchConversation(String peerId);
  Future<void> refreshConversations();
  Future<void> clearConversation(String conversationId);
}

class MeshConversationRepository implements ConversationRepository {
  final LocalStorageService storage;
  final MeshBleService mesh;
  final ContactsRepository contactsRepository;

  final StreamController<List<ConversationModel>> _controller =
      StreamController.broadcast();

  MeshConversationRepository({
    required this.storage,
    required this.mesh,
    required this.contactsRepository,
  }) {
    _bindMesh();
  }

  // -------------------- User Management --------------------
  Future<String> _requireMyId() async {
    final user = await storage.ensureDebugUser();
    return user.id;
  }

  String _buildConversationId(String a, String b) {
    final ids = [a, b]..sort();
    return ids.join('_');
  }

  // -------------------- Mesh Listener --------------------
  void _bindMesh() {
    mesh.incomingMessagesStream().listen((msg) async {
      final myId = await _requireMyId();

      if (msg.senderId == myId) return;

      final convoId = _buildConversationId(myId, msg.senderId);

      final incoming = msg.copyWith(
        conversationId: convoId,
        receiverId: myId,
        fromMe: false,
      );

      await storage.saveIncomingMessage(incoming);
      await _updateConversation(msg.senderId, incoming);

      _controller.add(await storage.getConversations());
    });
  }

  // -------------------- Conversation Update --------------------
  Future<void> _updateConversation(String peerId, MessageModel lastMsg) async {
    final myId = await _requireMyId();
    if (peerId == myId) {
      // Prevent self-conversation
      return;
    }

    final convoId = _buildConversationId(myId, peerId);
    var convo = storage.getConversation(convoId);

    if (convo == null) {
      convo = ConversationModel(
        conversationId: convoId,
        peerId: peerId,
        title: peerId,
        lastMessagePreview: lastMsg.content,
        lastMessageTime: lastMsg.timestamp,
        unreadCount: lastMsg.fromMe ? 0 : 1,
        via: lastMsg.via,
        lastMessageStatus: DeliveryStatus.sending,
      );
    } else {
      convo = convo.copyWith(
        lastMessagePreview: lastMsg.content,
        lastMessageTime: lastMsg.timestamp,
        unreadCount: lastMsg.fromMe ? convo.unreadCount : convo.unreadCount + 1,
        via: lastMsg.via,
        lastMessageStatus: lastMsg.status,
      );
    }

    await storage.saveConversation(convo);
  }

  // -------------------- ConversationRepository --------------------
  @override
  Stream<List<ConversationModel>> get conversationsStream => _controller.stream;

  @override
  Future<ConversationModel> createOrFetchConversation(String peerId) async {
    final myId = await _requireMyId();
    final convoId = _buildConversationId(myId, peerId);
    var convo = storage.getConversation(convoId);

    if (convo == null) {
      // Create offline-first conversation
      convo = ConversationModel(
        conversationId: convoId,
        peerId: peerId,
        title: peerId,
        lastMessagePreview: '',
        lastMessageTime: DateTime.now(),
        unreadCount: 0,
        via: DeliveryVia.offline,
        lastMessageStatus: DeliveryStatus.sending, // Until mesh delivers
      );
      await storage.saveConversation(convo);
    }

    _controller.add(await storage.getConversations());
    return convo;
  }

  @override
  Future<void> addMessage(MessageModel message) async {
    await storage.saveOutgoingMessage(message);

    // final myId = await _requireMyId();
    final peerId = message.fromMe ? message.receiverId : message.senderId;
    await _updateConversation(peerId, message);

    _controller.add(await storage.getConversations());

    if (message.via != DeliveryVia.offline) {
      try {
        await mesh.sendMessage(message.conversationId, message);
      } catch (_) {}
    }
  }

  @override
  Future<void> deleteConversation(String conversationId) async {
    await storage.deleteConversation(conversationId);
    _controller.add(await storage.getConversations());
  }

  @override
  Future<List<ConversationModel>> fetchConversations({String? query}) async {
    final convos = await storage.getConversations();
    if (query == null || query.isEmpty) return convos;

    return convos
        .where((c) => c.title.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Future<ConversationModel?> fetchConversation(String peerId) async {
    final myId = await _requireMyId();
    final convoId = _buildConversationId(myId, peerId);
    return storage.getConversation(convoId);
  }

  @override
  Future<void> clearConversation(String conversationId) async {
    await storage.clearConversationMessages(conversationId);

    // Notify listeners so UI refreshes immediately
    _controller.add(await storage.getConversations());
  }

  @override
  Future<void> refreshConversations() async {
    _controller.add(await storage.getConversations());
  }
}
