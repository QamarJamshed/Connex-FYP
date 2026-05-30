import 'dart:async';
import 'package:flutter/material.dart';

import '/models/contacts/contact_model.dart';
import '/models/conversation/conversation_model.dart';
import '/repositories/contact/contacts_repository.dart';
import '/repositories/conversation_repository.dart';
import '/services/local_storage/local_storage_service.dart';
import '../navigations/navigations_view_model.dart';

class ChatsScreenViewModel extends ChangeNotifier {
  final ConversationRepository conversationRepository;
  final ContactsRepository contactsRepository;
  final NavigationViewModel navigationVM;
  final LocalStorageService localStorageService;

  ChatsScreenViewModel({
    required this.conversationRepository,
    required this.contactsRepository,
    required this.navigationVM,
    required this.localStorageService,
  }) {
    _attachNavigationListener();
    _init();
  }

  // -------------------- STATE --------------------

  bool isLoading = true;

  String _searchQuery = '';

  List<ConversationModel> _allConversations = [];
  List<ContactModel> _contacts = [];

  StreamSubscription<List<ConversationModel>>? _convoSub;
  StreamSubscription<List<ContactModel>>? _contactsSub;

  late final VoidCallback _navListener;

  // -------------------- INIT --------------------

  Future<void> _init() async {
    // Initial load
    _contacts = await contactsRepository.contactsStream().first;
    _allConversations = await conversationRepository.fetchConversations();

    // Listen to conversations stream
    _convoSub = conversationRepository.conversationsStream.listen((convos) {
      _allConversations = convos;
      notifyListeners();
    });

    // Listen to contacts updates
    _contactsSub = contactsRepository.contactsStream().listen((contactList) {
      _contacts = contactList;
      notifyListeners();
    });

    isLoading = false;
    notifyListeners();
  }

  void _attachNavigationListener() {
    _navListener = () {
      _searchQuery = navigationVM.chatsQuery;
      notifyListeners();
    };

    navigationVM.addListener(_navListener);
  }

  // -------------------- DERIVED DATA --------------------

  List<ConversationModel> get filteredConversations {
    final visible = _allConversations.where((c) {
      return c.lastMessagePreview != null && c.lastMessagePreview!.isNotEmpty;
    }).toList();

    if (_searchQuery.isEmpty) return visible;

    final q = _searchQuery.toLowerCase();

    return visible.where((c) {
      final contact = getContactForConversation(c.peerId);

      return c.title.toLowerCase().contains(q) ||
          c.lastMessagePreview!.toLowerCase().contains(q) ||
          (contact?.name.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  ContactModel? getContactForConversation(String peerId) {
    try {
      return _contacts.firstWhere((c) => c.id == peerId);
    } catch (_) {
      return null;
    }
  }

  // -------------------- ACTIONS --------------------

  Future<void> refresh() async {
    isLoading = true;
    notifyListeners();

    _allConversations = await conversationRepository.fetchConversations();
    _contacts = await contactsRepository.contactsStream().first;

    isLoading = false;
    notifyListeners();
  }

  /// Create or fetch a conversation with a peer
  Future<ConversationModel> createOrFetchConversation(String peerId) async {
    return await conversationRepository.createOrFetchConversation(peerId);
  }

  //delete a conversationTtile for a contact
  Future<void> deleteConversation(String conversationId) async {
    await conversationRepository.deleteConversation(conversationId);
  }

  //delete messges for a conversation
  /// Clears all messages but keeps the conversation
  Future<void> clearConversation(String conversationId) async {
    await conversationRepository.clearConversation(conversationId);
  }

  // -------------------- CLEANUP --------------------

  @override
  void dispose() {
    navigationVM.removeListener(_navListener);
    _convoSub?.cancel();
    _contactsSub?.cancel();
    super.dispose();
  }
}
