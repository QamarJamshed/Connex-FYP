import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connex/models/contacts/contact_model.dart';
import 'package:connex/repositories/contact/contacts_repository.dart';
import 'package:connex/view_models/navigations/navigations_view_model.dart';

enum ContactsTab { online, nearby }

abstract class ContactsNavigation {
  void openChat(ContactModel contact);
}

class ContactsViewModel extends ChangeNotifier {
  final ContactsRepository _repository;
  final NavigationViewModel navigationVM;

  late ContactsNavigation navigation;

  ContactsTab selectedTab = ContactsTab.online;
  bool isScanning = false;
  bool isLoading = true;

  //search
  String _searchQuery = '';
  late final VoidCallback _navListener;

  List<ContactModel> _allContacts = [];
  List<ContactModel> get allContacts => _allContacts;

  List<ContactModel> _nearbyContacts = [];
  List<ContactModel> get nearbyContacts => _nearbyContacts;

  StreamSubscription<List<ContactModel>>? _contactsSub;
  StreamSubscription<List<ContactModel>>? _nearbySub;
  //constructor
  ContactsViewModel(this._repository, this.navigationVM) {
    _navListener = () {
      //changed searchQuery ot contactsQuery
      _searchQuery = navigationVM.contactsQuery;
      notifyListeners();
    };

    navigationVM.addListener(_navListener);
    _init();
  }

  void _init() async {
    isLoading = true;
    notifyListeners();

    // Subscribe to all saved contacts (Contacts tab)
    _contactsSub = _repository.contactsStream().listen((contacts) {
      _allContacts = contacts;
      notifyListeners();
    });

    // Subscribe to nearby contacts (Nearby tab)
    _nearbySub = _repository.nearbyContactsStream().listen((contacts) {
      _nearbyContacts = contacts;
      if (selectedTab == ContactsTab.nearby) notifyListeners();
    });

    isLoading = false;
    notifyListeners();
  }

  // ------------------ Tab Management ------------------
  void selectTab(ContactsTab tab) {
    if (selectedTab == tab) return;

    selectedTab = tab;
    if (tab == ContactsTab.nearby) {
      startScan();
    } else {
      stopScan();
    }

    notifyListeners();
  }

  // ------------------ Nearby Scan ------------------
  void startScan() {
    isScanning = true;
    _repository.startNearbyScan();
    notifyListeners();
  }

  void stopScan() {
    isScanning = false;
    _repository.stopNearbyScan();
    notifyListeners();
  }

  // ------------------ Contact Filtering ------------------
  List<ContactModel> filteredForActiveTab() {
    final source = selectedTab == ContactsTab.online
        ? _allContacts
        : _nearbyContacts;
    if (_searchQuery.isEmpty) return source;

    final q = _searchQuery.toLowerCase();

    return source.where((c) {
      return c.name.toLowerCase().contains(q);
    }).toList();
  }

  // ------------------ Contact Interaction ------------------
  void onContactTapped(ContactModel contact) {
    navigation.openChat(contact);
  }

  ContactModel? getContactById(String id) {
    try {
      return _allContacts.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Refresh contacts manually (e.g., after adding new contact)
  void refreshContacts() => notifyListeners();

  @override
  void dispose() {
    navigationVM.removeListener(_navListener);
    _contactsSub?.cancel();
    _nearbySub?.cancel();
    super.dispose();
  }
}
