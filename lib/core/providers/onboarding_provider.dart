import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/prefs_service.dart';
import 'router_refresh.dart';

/// Whether the onboarding flow has been completed.
class OnboardingNotifier extends Notifier<bool> {
  static const _key = 'student_os.onboarding_seen';

  @override
  bool build() => PrefsService.getBool(_key) ?? false;

  Future<void> complete() async {
    state = true;
    await PrefsService.setBool(_key, true);
    refreshRouter(ref);
  }

  /// Demo/testing helper: re-show onboarding on next launch.
  Future<void> reset() async {
    state = false;
    await PrefsService.setBool(_key, false);
    refreshRouter(ref);
  }
}

final onboardingProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);
