/// Glass component library — the single source of truth for the
/// Phase 1.6 glassmorphic UI.
///
/// Screens import this barrel, never the individual files:
/// `import 'package:student_os/shared/widgets/glass/glass.dart';`
///
/// The library has three layers:
/// * [GlassSurface] / [GlassMaterial] — the primitive (one scoped blur,
///   one translucent fill, one light-catching border) and its resolved
///   recipe. Every glass widget is built on these.
/// * [GlassScaffold] / [GlassBackground] — the app-level background root.
/// * The components: [GlassCard], [GlassPanel], [GlassMetricCard],
///   [GlassChartContainer], [GlassAppBar], [GlassNavigationBar],
///   [GlassFloatingActionButton], [GlassDialog], [GlassBottomSheet],
///   [GlassSearchField], [GlassInputField], [GlassStatusBadge],
///   [GlassProgressIndicator], [GlassNotificationTile],
///   [GlassProfileCard].
///
/// Three material variants ([GlassVariant]): `primary` (prominent
/// dashboard panels), `secondary` (smaller info cards), `floating`
/// (navigation, dialogs, floating controls). See DESIGN_SYSTEM.md for
/// the recipes, the performance rules (one scoped blur per surface,
/// never nested, `RepaintBoundary` isolated) and the reduced-blur
/// fallback ([GlassMode] / [GlassModeScope]).
library;

export '../../../core/providers/glass_provider.dart';
export '../../../core/theme/tokens.dart' show GlassTokens, GlassVariant;
export 'glass_cards.dart';
export 'glass_chrome.dart';
export 'glass_fields.dart';
export 'glass_overlays.dart';
export 'glass_scaffold.dart';
export 'glass_surface.dart';
export 'glass_tiles.dart';
