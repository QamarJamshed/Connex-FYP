import 'dart:async';
import 'dart:convert';
import 'package:connex/models/enums/delivery_status.dart';
import 'package:flutter/services.dart';
import 'package:connex/models/contacts/contact_model.dart';
import 'package:connex/models/conversation/conversation_model.dart';
import 'package:connex/models/enums/delivery_via.dart';
import 'package:connex/models/message/message_model.dart';

class MeshBleService {
  // ---------------- Method & Event Channels ----------------
  static const MethodChannel _methodChannel = MethodChannel(
    'connex/ble_method_channel',
  );

  static const EventChannel _eventChannel = EventChannel(
    'connex/ble_event_channel',
  );
  final _incomingController = StreamController<MessageModel>.broadcast();
  final _contactsController = StreamController<List<ContactModel>>.broadcast();

  MeshBleService() {
    // Listen for native events (messages / contacts)
    // _eventChannel.receiveBroadcastStream().listen((event) {
    //   if (event is Map) {
    //     _handleNativeEvent(event);
    //   }
    // });
    _listenIncoming();
  }

  // ---------------- Stream getters ----------------
  Stream<MessageModel> incomingMessagesStream() =>
      _incomingController.stream.asBroadcastStream();

  void _listenIncoming() {
    _eventChannel.receiveBroadcastStream().listen((rawData) {
      try {
        final bytes = rawData as List<int>;
        final jsonStr = utf8.decode(bytes);
        final msg = MessageModel.fromJson(jsonDecode(jsonStr));
        _incomingController.add(msg);
      } catch (_) {}
    });
  }

  Stream<List<ContactModel>> nearbyContactsStream() =>
      _contactsController.stream;

  // ---------------- Scan control ----------------
  Future<void> startScan() async {
    try {
      await _methodChannel.invokeMethod('startScan');
    } catch (_) {}
  }

  Future<void> stopScan() async {
    try {
      await _methodChannel.invokeMethod('stopScan');
    } catch (_) {}
  }

  //sync conversations
  Future<List<ConversationModel>> syncConversations() async {
    return [];
  }

  // ---------------- Conversations ----------------
  Future<ConversationModel> createConversation(String contactId) async {
    return ConversationModel(
      conversationId: contactId,
      title: contactId,
      lastMessagePreview: '',
      lastMessageTime: DateTime.now(),
      unreadCount: 0,
      via: DeliveryVia.mesh,
      peerId: '',
      lastMessageStatus: DeliveryStatus.sending,
    );
  }

  Future<void> deleteConversation(String conversationId) async {
    try {
      await _methodChannel.invokeMethod('deleteConversation', {
        'id': conversationId,
      });
    } catch (_) {}
  }

  Future<void> sendMessage(String conversationId, MessageModel message) async {
    final jsonData = jsonEncode(message.toJson());
    final bytes = utf8.encode(jsonData);
    try {
      await _methodChannel.invokeMethod('sendBleMessage', {
        'conversationId': conversationId,
        'message': bytes,
      });
    } catch (_) {}
  }

  // ---------------- Private ----------------
  /* void _handleNativeEvent(Map<dynamic, dynamic> event) {
    final type = event['type'];
    final data = event['data'];

    switch (type) {
      case 'message':
        final msg = MessageModel.fromJson(Map<String, dynamic>.from(data));
        _incomingController.add(msg);
        break;

      case 'contacts':
        final list = (data as List)
            .map((c) => Contact.fromJson(Map<String, dynamic>.from(c)))
            .toList();
        _contactsController.add(list);
        break;
    }
  }
*/
  void dispose() {
    _incomingController.close();
    _contactsController.close();
  }
}
