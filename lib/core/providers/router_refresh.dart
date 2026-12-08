import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notifier that GoRouter listens to, so route redirects re-run when
/// onboarding/role state changes.
final routerRefreshProvider = Provider<ChangeNotifier>((ref) {
  return _RouterRefreshNotifier();
});

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// Call after any auth/onboarding/role state change so GoRouter re-evaluates
/// its redirect.
void refreshRouter(Ref ref) {
  (ref.read(routerRefreshProvider) as _RouterRefreshNotifier).refresh();
}
