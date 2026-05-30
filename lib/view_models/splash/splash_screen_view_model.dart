import 'package:connex/repositories/user/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:connex/services/local_storage/local_storage_service.dart';

enum SplashRoute { onboarding, setupProfile, home }

class SplashViewModel extends ChangeNotifier {
  final LocalStorageService _localStorage;
  final UserRepository _userRepository;

  SplashViewModel(this._localStorage, this._userRepository);

  SplashRoute? _resolvedRoute;
  SplashRoute? get resolvedRoute => _resolvedRoute;

  bool _isLoading = false;

  Future<void> start() async {
    if (_isLoading || _resolvedRoute != null) return;
    _isLoading = true;

    // Allow first frame to render
    await Future.delayed(const Duration(milliseconds: 100));

    try {
      final onboardingDone = await _localStorage.isOnboardingCompleted();

      if (!onboardingDone) {
        _resolvedRoute = SplashRoute.onboarding;
      } else {
        final user = await _userRepository.getCurrentUser();

        if (user == null || user.id.trim().isEmpty) {
          _resolvedRoute = SplashRoute.setupProfile;
        } else {
          _resolvedRoute = SplashRoute.home;
        }
      }
    } catch (e, s) {
      debugPrint('Splash error: $e');
      debugPrintStack(stackTrace: s);
      _resolvedRoute = SplashRoute.onboarding;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
