import 'dart:async';
import 'package:flutter/material.dart';
import '/models/conversation/conversation_model.dart';
import '/models/contacts/contact_model.dart';
import '/repositories/conversation_repository.dart';
import '/repositories/contact/contacts_repository.dart';

class ConversationViewModel extends ChangeNotifier {
  final ConversationRepository _repo;
  final ContactsRepository _contactsRepo;

  ConversationViewModel(this._repo, this._contactsRepo) {
    _init();
  }

  final List<ConversationModel> _conversations = [];
  List<ConversationModel> get conversations =>
      List.unmodifiable(_conversations);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  StreamSubscription<List<ConversationModel>>? _convoSub;
  StreamSubscription<List<ContactModel>>? _contactsSub;

  Map<String, ContactModel> _contactsMap = {};

  void _init() {
    _subscribeToConversations();
    _subscribeToContacts();
  }

  void _subscribeToConversations() {
    _convoSub = _repo.conversationsStream.listen((convos) {
      _updateConversations(convos);
    });
  }

  void _subscribeToContacts() {
    _contactsSub = _contactsRepo.contactsStream().listen((contacts) {
      _contactsMap = {for (var c in contacts) c.id: c};
      _updateConversations(_conversations);
    });
  }

  void _updateConversations(List<ConversationModel> convos) {
    _conversations
      ..clear()
      ..addAll(
        convos.map((c) {
          final contact = _contactsMap[c.peerId];
          return c.copyWith(title: contact?.name ?? c.title);
        }),
      );
    _sortConversations();
    notifyListeners();
  }

  void _sortConversations() {
    _conversations.sort(
      (a, b) => b.lastMessageTime!.compareTo(a.lastMessageTime!),
    );
  }

  Future<void> loadConversations() async {
    _setLoading(true);
    try {
      final convos = await _repo.fetchConversations();
      _updateConversations(convos);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshConversations() async {
    _setLoading(true);
    try {
      await _repo.refreshConversations();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteConversation(String conversationId) async {
    await _repo.deleteConversation(conversationId);
    _conversations.removeWhere((c) => c.conversationId == conversationId);
    notifyListeners();
  }

  void _setLoading(bool value) {
    if (_isLoading != value) {
      _isLoading = value;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _convoSub?.cancel();
    _contactsSub?.cancel();
    super.dispose();
  }
}
