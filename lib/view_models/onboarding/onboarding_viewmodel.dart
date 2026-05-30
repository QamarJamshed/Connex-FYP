import 'package:flutter/material.dart';
import 'package:connex/repositories/onboarding/onboarding_repository.dart';
import 'package:connex/app/app_routes.dart';

/// Immutable model for onboarding items
class OnboardingItem {
  final String icon;
  final String title;
  final String description;

  const OnboardingItem({
    required this.icon,
    required this.title,
    required this.description,
  });
}

/// ViewModel handling onboarding logic and state.
/// No BuildContext usage.
/// No UI dependencies.
class OnboardingViewModel extends ChangeNotifier {
  final OnboardingRepository _repository;

  /// Page controller owned by ViewModel (disposed properly)
  final PageController pageController = PageController();

  OnboardingViewModel(this._repository);

  int _currentPage = 0;
  bool _isLoading = false;
  String? _nextRoute;

  int get currentPage => _currentPage;
  bool get isLoading => _isLoading;
  bool get isLastPage => _currentPage == onboardingData.length - 1;
  bool get canGoBack => _currentPage > 0;
  bool get shouldNavigateToSetup => _nextRoute != null;
  String? get nextRoute => _nextRoute;

  /// Static onboarding content (backend independent)
  final List<OnboardingItem> onboardingData = const [
    OnboardingItem(
      icon: 'assets/icons/wifi_off.svg',
      title: 'Offline Messaging',
      description:
          'Send messages via Bluetooth and Wi-Fi Direct when there\'s no internet.',
    ),
    OnboardingItem(
      icon: 'assets/icons/wifi.svg',
      title: 'Online Messaging',
      description:
          'Traditional internet-based messaging with end-to-end encryption.',
    ),
    OnboardingItem(
      icon: 'assets/icons/network.svg',
      title: 'Hybrid Network',
      description: 'Seamlessly switch between offline mesh and online relay.',
    ),
  ];

  /// Update current page
  void setPage(int index) {
    _currentPage = index;
    notifyListeners();
  }

  /// Navigate forward
  void goToPage(int index) {
    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    setPage(index);
  }

  /// Navigate backward
  void goBack() => goToPage(_currentPage - 1);

  /// Handle Next / Get Started button
  Future<void> onNextPressed() async {
    if (!isLastPage) {
      goToPage(_currentPage + 1);
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      await _repository.complete();
      _nextRoute ??= AppRoutes.setupProfile;
    } catch (_) {
      /// Backend-safe fallback: stay on screen
      _nextRoute = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}
