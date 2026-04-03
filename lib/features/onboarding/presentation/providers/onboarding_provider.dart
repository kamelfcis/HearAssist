import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/local_storage_service.dart';

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

class OnboardingController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    return ref.read(localStorageServiceProvider).isOnboardingDone();
  }

  Future<void> completeOnboarding() async {
    await ref.read(localStorageServiceProvider).setOnboardingDone(true);
    state = const AsyncData(true);
  }
}

final onboardingProvider = AsyncNotifierProvider<OnboardingController, bool>(
  OnboardingController.new,
);
