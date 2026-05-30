import 'package:flutter/material.dart';

class NavigationViewModel extends ChangeNotifier {
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  PageController? _pageController;

  // Search state (single source of truth)
  String chatsQuery = '';
  String contactsQuery = '';

  // ------------------ CONTROLLER ------------------

  void attachController(PageController controller) {
    _pageController = controller;
  }

  // ------------------ SEARCH ------------------

  void updateSearch(String value) {
    if (_currentIndex == 0) {
      chatsQuery = value;
    } else if (_currentIndex == 1) {
      contactsQuery = value;
    }
    notifyListeners();
  }

  void clearSearchForTab(int index) {
    if (index == 0) chatsQuery = '';
    if (index == 1) contactsQuery = '';
    notifyListeners();
  }

  // ------------------ NAVIGATION ------------------

  void onBottomNavTapped(int index) {
    if (_currentIndex == index) return;

    _currentIndex = index;
    _pageController?.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );

    notifyListeners();
  }

  void onPageChanged(int index) {
    if (_currentIndex == index) return;

    clearSearchForTab(_currentIndex); // clear previous tab search
    _currentIndex = index;

    notifyListeners();
  }

  void goto(int index) {
    _currentIndex = index;
    _pageController?.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
    notifyListeners();
  }

  void goToContacts() => goto(1);
}
