import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The "now" the schedule screen renders against.
///
/// Production default is the device clock. Tests override it with a fixed
/// Wednesday 08:33 — before the first demo class (09:00) — so the "Now"
/// badge, the "Class in session" badge and the weekly "Today" highlight
/// (and therefore the schedule golden) are deterministic instead of
/// depending on the wall-clock time the suite happens to run at.
///
/// Without this, `screenshot: schedule` fails whenever the suite runs
/// during demo class hours (09:00–10:00, 10:15–11:15, 11:30–12:30):
/// the golden was captured in the no-class state and the live render
/// shows the "Now" state instead.
final scheduleNowProvider = Provider<DateTime>((ref) => DateTime.now());
