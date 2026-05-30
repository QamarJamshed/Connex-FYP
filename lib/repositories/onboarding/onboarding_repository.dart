import 'package:connex/services/local_storage/local_storage_service.dart';

class OnboardingRepository {
  final LocalStorageService _localStorage;

  OnboardingRepository(this._localStorage);
  //IF THE ONBOARDING IS COMPLETED ON FIRST LAUNCH
  Future<bool> isCompleted() => _localStorage.isOnboardingCompleted();
  //WHEN ITS NOT THE FIRST LAUNCH OF THE APP
  Future<void> complete() => _localStorage.completeOnboarding();
}
