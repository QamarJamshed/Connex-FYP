import 'package:connex/models/user/user_model.dart';
import '/services/user/user_service.dart';

class UserRepository {
  final UserService _service;

  UserRepository(this._service);

  Future<UserModel?> getCurrentUser() => _service.getCurrentUser();

  Future<String?> getCurrentUserId() => _service.getCurrentUserId();

  Future<UserModel> requireCurrentUser() => _service.requireCurrentUser();

  Future<void> saveUser(UserModel user) => _service.saveUser(user);

  Future<bool> isOnboardingCompleted() => _service.isOnboardingCompleted();

  Future<void> completeOnboarding() => _service.completeOnboarding();

  Future<void> logout() => _service.logout();
}
