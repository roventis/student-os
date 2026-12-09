/// Surface component library — the single source of truth for the
/// Phase 1.8 surface-based UI ("Calm Academic Premium").
///
/// Screens import this barrel, never the individual files:
/// `import 'package:student_os/shared/widgets/surface/surface.dart';`
///
/// The library has three layers:
/// * [SurfaceSurface] / [SurfaceMaterial] — the primitive (one opaque
///   fill, one hairline border, one restrained shadow) and its resolved
///   recipe. Every surface widget is built on these. There is no blur
///   anywhere in this library — no [BackdropFilter] in any file.
/// * [SurfaceScaffold] — the app-level background root (plain theme
///   background; the Phase 1.6 gradient + orbs are gone).
/// * The components: [SurfaceCard], [SurfacePanel], [SurfaceMetricCard],
///   [SurfaceChartContainer], [SurfaceAppBar], [SurfaceNavigationBar],
///   [SurfaceFloatingActionButton], [SurfaceDialog], [SurfaceBottomSheet],
///   [SurfaceSearchField], [SurfaceInputField], [SurfaceStatusBadge],
///   [SurfaceProgressIndicator], [SurfaceNotificationTile],
///   [SurfaceProfileCard].
///
/// Three material variants ([SurfaceVariant]): `primary` (prominent
/// dashboard panels), `secondary` (smaller info cards, tiles, list
/// rows), `floating` (navigation bars, dialogs, bottom sheets,
/// floating controls). See docs/design/phase-1.8-design-system.md for
/// the recipes and the rules (opaque fills only, one inner level max).
library;

export '../../../core/theme/tokens.dart' show SurfaceTokens, SurfaceVariant;
export 'surface_cards.dart';
export 'surface_chrome.dart';
export 'surface_fields.dart';
export 'surface_overlays.dart';
export 'surface_scaffold.dart';
export 'surface_surface.dart';
export 'surface_tiles.dart';
