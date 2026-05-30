import 'package:connex/services/local_storage/local_storage_service.dart';
import '../../models/user/user_model.dart';

abstract class UserService {
  /// Returns the current user if exists, otherwise null.
  /// Safe to call during splash / onboarding.
  Future<UserModel?> getCurrentUser();

  /// Returns current user ID if exists, otherwise null.
  Future<String?> getCurrentUserId();

  /// Strict version: guarantees user exists or throws.
  /// Use ONLY after authentication is complete.
  Future<UserModel> requireCurrentUser();

  Future<void> saveUser(UserModel user);

  Future<bool> isOnboardingCompleted();
  Future<void> completeOnboarding();

  Future<void> logout();
}

class UserServiceImpl implements UserService {
  final LocalStorageService _localStorage;

  UserServiceImpl(this._localStorage);

  // ---------------- SAFE READS ----------------

  @override
  Future<UserModel?> getCurrentUser() async {
    return await _localStorage.getUserModel();
  }

  @override
  Future<String?> getCurrentUserId() async {
    final user = await getCurrentUser();
    return user?.id;
  }

  // ---------------- STRICT READ ----------------

  @override
  Future<UserModel> requireCurrentUser() async {
    final user = await getCurrentUser();
    if (user == null) {
      throw StateError(
        'requireCurrentUser() called but no user exists. '
        'This is a developer error.',
      );
    }
    return user;
  }

  // ---------------- WRITES ----------------

  @override
  Future<void> saveUser(UserModel user) async {
    await _localStorage.saveUserModel(user);
    await _localStorage.saveUserProfile(name: user.name, id: user.id);
  }

  // ---------------- ONBOARDING ----------------

  @override
  Future<bool> isOnboardingCompleted() {
    return _localStorage.isOnboardingCompleted();
  }

  @override
  Future<void> completeOnboarding() {
    return _localStorage.completeOnboarding();
  }

  // ---------------- LOGOUT ----------------

  @override
  Future<void> logout() async {
    await _localStorage.clearSecureStorage();
  }
}
