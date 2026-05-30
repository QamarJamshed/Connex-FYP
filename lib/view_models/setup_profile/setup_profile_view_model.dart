import 'dart:math';
import 'package:connex/app/app_routes.dart';
import 'package:connex/models/user/user_model.dart';
import 'package:connex/repositories/user/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// ViewModel:
/// - Owns profile creation logic
/// - Exposes state only (no BuildContext, no UI work)
/// - Backend-ready
class SetupProfileViewModel extends ChangeNotifier {
  final UserRepository _userRepository;
  SetupProfileViewModel(this._userRepository) {
    _init();
    nameController.addListener(_onNameChanged);
  }

  /// Controllers
  final TextEditingController nameController = TextEditingController();
  //TO CHECK IF USER EXISTS OR NEW

  /// State
  late String _baseUniqueId = _baseUniqueId;
  bool _isLoading = false;
  String? _errorMessage;
  String? _nextRoute;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get nextRoute => _nextRoute;

  String get displayName => nameController.text.trim();
  String get avatarLetter =>
      displayName.isNotEmpty ? displayName.characters.first.toUpperCase() : '';
  String get uniqueId => 'CX-$_baseUniqueId';
  Future<void> _init() async {
    final existinguser = await _userRepository.getCurrentUser();
    if (existinguser != null) {
      _baseUniqueId = existinguser.id.replaceFirst('CX-', '');
      nameController.text = existinguser.name;
    } else {
      _baseUniqueId = _generateUniqueId();
    }
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
  }

  void _onNameChanged() => notifyListeners();

  /// Clipboard action (logic only)
  Future<void> copyUniqueId() async {
    try {
      await Clipboard.setData(ClipboardData(text: uniqueId));
      _errorMessage = 'ID copied to clipboard';
    } catch (_) {
      _errorMessage = 'Failed to copy ID';
    }
    notifyListeners();
  }

  /// Finalize onboarding (no navigation here)
  Future<void> onContinuePressed() async {
    if (displayName.isEmpty) {
      _errorMessage = 'Please enter your display name';
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final user = UserModel(
        id: uniqueId,
        name: displayName,
        username: uniqueId,
        avatar: avatarLetter,
        createdAt: DateTime.now(),
      );

      await _userRepository.saveUser(user);
      await _userRepository.completeOnboarding();
      _nextRoute ??= AppRoutes.home;
    } catch (_) {
      _errorMessage = 'Failed to save profile';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Secure random ID generator
  static String _generateUniqueId({int length = 8}) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rand = Random.secure();
    return List.generate(
      length,
      (_) => chars[rand.nextInt(chars.length)],
    ).join();
  }

  @override
  void dispose() {
    nameController.removeListener(_onNameChanged);
    nameController.dispose();
    super.dispose();
  }
}
