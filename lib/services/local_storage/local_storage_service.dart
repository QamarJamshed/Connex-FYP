import 'package:connex/models/enums/delivery_status.dart';
import 'package:connex/models/message/message_model.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/conversation/conversation_model.dart';
import '../../models/user/user_model.dart';
import '../../models/enums/delivery_via.dart';

extension DebugUser on LocalStorageService {
  /// Ensure a local debug user exists and return it
  Future<UserModel> ensureDebugUser() async {
    // Try to fetch existing user
    var user = await getUserModel();
    if (user != null) return user;

    // Create a debug user
    final debugUser = UserModel(
      id: const Uuid().v4(),
      name: 'Debug User',
      username: 'debuguser',
      avatar: '', // optional: set placeholder path or URL
      createdAt: DateTime.now(),
    );

    // Save to storage
    await saveUserModel(debugUser);
    await saveUserProfile(name: debugUser.name, id: debugUser.id);

    return debugUser;
  }
}

class LocalStorageService {
  // ---------------- SecureStorage keys ----------------
  static const _keyUserName = 'user_name';
  static const _keyUserId = 'user_id';
  static const _keyOnboardingCompleted = 'onboarding_completed';
  static const _keyUser = 'current_user';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // ---------------- Hive Boxes ----------------
  static const String conversationBoxName = 'conversations';
  static const String messageBoxName = 'messages';

  Box<ConversationModel> get _conversationBox =>
      Hive.box<ConversationModel>(conversationBoxName);
  Box<MessageModel> get _messageBox => Hive.box<MessageModel>(messageBoxName);

  Future<void> init() async {
    if (!Hive.isBoxOpen(conversationBoxName)) {
      await Hive.openBox<ConversationModel>(conversationBoxName);
    }
    if (!Hive.isBoxOpen(messageBoxName)) {
      await Hive.openBox<MessageModel>(messageBoxName);
    }
  }

  // ---------------- User ----------------
  Future<void> saveUserProfile({
    required String name,
    required String id,
  }) async {
    if (id.isEmpty) throw ArgumentError('User ID cannot be empty');
    await _secureStorage.write(key: _keyUserName, value: name);
    await _secureStorage.write(key: _keyUserId, value: id);
  }

  /// Returns user ID, throws if not initialized
  Future<String?> _getMyUserIdSafe() async {
    final id = await _secureStorage.read(key: _keyUserId);
    if (id == null || id.isEmpty) {
      return null;
    }
    return id;
  }

  Future<void> saveUserModel(UserModel user) async {
    await _secureStorage.write(key: _keyUser, value: user.toJsonString());
  }

  Future<UserModel?> getUserModel() async {
    final raw = await _secureStorage.read(key: _keyUser);
    if (raw == null) return null;
    return UserModel.fromJsonString(raw);
  }

  // ---------------- Onboarding ----------------
  Future<bool> isOnboardingCompleted() async =>
      (await _secureStorage.read(key: _keyOnboardingCompleted)) == 'true';

  Future<void> completeOnboarding() async =>
      _secureStorage.write(key: _keyOnboardingCompleted, value: 'true');

  // ---------------- Conversations ----------------
  Stream<List<ConversationModel>> watchConversations() {
    return _conversationBox.watch().map((_) {
      final list = _conversationBox.values.toList();
      list.sort((a, b) => b.lastMessageTime!.compareTo(a.lastMessageTime!));
      return list;
    });
  }

  Future<List<ConversationModel>> getConversations() async {
    return _conversationBox.values.toList()
      ..sort((a, b) => b.lastMessageTime!.compareTo(a.lastMessageTime!));
  }

  ConversationModel? getConversation(String id) => _conversationBox.get(id);

  /// ---------------- Safe deterministic conversation creation ----------------
  Future<ConversationModel> getOrCreateConversation(String peerId) async {
    if (peerId.isEmpty) {
      throw ArgumentError('peerId cannot be empty');
    }

    final myId = await _getMyUserIdSafe();
    if (myId == null) {
      throw StateError('Current user ID not initialized');
    }

    final ids = [myId, peerId]..sort();
    // deterministic conversationId
    final conversationId = ids.join('_');

    final existing = getConversation(conversationId);
    if (existing != null) return existing;

    final convo = ConversationModel(
      conversationId: conversationId,
      peerId: peerId,
      title: '', // will update from contact later
      lastMessagePreview: '',
      lastMessageTime: DateTime.now(),
      unreadCount: 0,
      via: DeliveryVia.offline,
      lastMessageStatus: DeliveryStatus.sending,
    );

    await saveConversation(convo);
    return convo;
  }

  Future<void> saveConversation(ConversationModel convo) async {
    await _conversationBox.put(convo.conversationId, convo);
  }

  Future<void> deleteConversation(String conversationId) async {
    await _conversationBox.delete(conversationId);
    await _messageBox.deleteAll(
      _messageBox.values
          .where((m) => m.conversationId == conversationId)
          .map((m) => m.key),
    );
  }

  // ---------------- Messages ----------------
  Future<void> saveOutgoingMessage(MessageModel msg) async {
    if (msg.conversationId.isEmpty) return;
    await _messageBox.put(msg.id, msg);

    final convo = getConversation(msg.conversationId);
    if (convo == null) return;

    final updatedConvo = convo.copyWith(
      lastMessagePreview: msg.content,
      lastMessageTime: msg.timestamp,
      lastMessageStatus: msg.status,
      via: msg.via,
    );

    await saveConversation(updatedConvo);
  }

  Future<void> saveIncomingMessage(MessageModel msg) async {
    if (msg.conversationId.isEmpty) return;
    await _messageBox.put(msg.id, msg);

    final convo = getConversation(msg.conversationId);
    if (convo == null) return;

    final updatedConvo = convo.copyWith(
      lastMessagePreview: msg.content,
      lastMessageTime: msg.timestamp,
      lastMessageStatus: msg.status,
      unreadCount: convo.unreadCount + 1,
      via: msg.via,
    );

    await saveConversation(updatedConvo);
  }

  Future<void> markConversationRead(String conversationId) async {
    final convo = getConversation(conversationId);
    if (convo == null) return;

    final updatedConvo = convo.copyWith(unreadCount: 0);
    await saveConversation(updatedConvo);

    for (final msg in _messageBox.values.where(
      (m) => m.conversationId == conversationId && !m.read,
    )) {
      await _messageBox.put(msg.id, msg.copyWith(read: true));
    }
  }

  /// Clears all messages of a conversation
  /// Keeps the conversation but resets its state
  Future<void> clearConversationMessages(String conversationId) async {
    //  Delete all messages for this conversation
    final keysToDelete = _messageBox.values
        .where((m) => m.conversationId == conversationId)
        .map((m) => m.key)
        .toList();

    await _messageBox.deleteAll(keysToDelete);

    // Reset conversation summary
    final convo = getConversation(conversationId);
    if (convo == null) return;

    final clearedConvo = convo.copyWith(
      lastMessagePreview: '',
      lastMessageTime: null,
      unreadCount: 0,
    );

    await saveConversation(clearedConvo);
  }

  List<MessageModel> getMessages(String conversationId) {
    final msgs = _messageBox.values
        .where((m) => m.conversationId == conversationId)
        .toList();
    msgs.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return msgs;
  }

  // ---------------- Preferences ----------------
  Future<void> writeBool(String key, bool value) =>
      _secureStorage.write(key: key, value: value.toString());

  Future<bool?> readBool(String key) async {
    final val = await _secureStorage.read(key: key);
    return val != null ? val.toLowerCase() == 'true' : null;
  }

  Future<void> setDarkMode(bool enabled) =>
      writeBool('pref_dark_mode', enabled);
  Future<bool?> getDarkMode() => readBool('pref_dark_mode');
  Future<void> setNotifications(bool enabled) =>
      writeBool('pref_notifications', enabled);
  Future<bool?> getNotifications() => readBool('pref_notifications');
  Future<void> setReadReceipts(bool enabled) =>
      writeBool('pref_read_receipts', enabled);
  Future<bool?> getReadReceipts() => readBool('pref_read_receipts');
  Future<void> setDeliveryReports(bool enabled) =>
      writeBool('pref_delivery_reports', enabled);
  Future<bool?> getDeliveryReports() => readBool('pref_delivery_reports');
  Future<void> setHighQualityMedia(bool enabled) =>
      writeBool('pref_high_quality_media', enabled);
  Future<bool?> getHighQualityMedia() => readBool('pref_high_quality_media');
  Future<void> setBiometric(bool enabled) =>
      writeBool('pref_biometric', enabled);
  Future<bool?> getBiometric() => readBool('pref_biometric');
  Future<void> setTwoStep(bool enabled) => writeBool('pref_two_step', enabled);
  Future<bool?> getTwoStep() => readBool('pref_two_step');
  Future<void> setWifiDirect(bool enabled) =>
      writeBool('pref_wifi_direct', enabled);
  Future<bool?> getWifiDirect() => readBool('pref_wifi_direct');

  Future<void> clearSecureStorage() async {
    await _secureStorage.delete(key: _keyUser);
    await _secureStorage.delete(key: _keyUserId);
    await _secureStorage.delete(key: _keyUserName);
    await _conversationBox.clear();
    await _messageBox.clear();
  }
}
