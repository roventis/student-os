import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import 'glass_surface.dart';

/// Glass app bar: a transparent [AppBar] whose background is a floating
/// glass strip, so content scrolling underneath shows through frosted.
///
/// Use it on redesigned screens in place of a plain [AppBar]. The strip
/// uses the [GlassVariant.floating] recipe (most opaque, most blurred)
/// with rounded bottom corners; the title and actions use the theme's
/// `onSurface` colours, which pass AA on the floating fill.
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.centerTitle = false,
    this.automaticallyImplyLeading = true,
  });

  final Widget? title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool centerTitle;
  final bool automaticallyImplyLeading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: centerTitle,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      title: title,
      actions: actions,
      titleTextStyle: AppTypography.pageTitle.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
      flexibleSpace: const _GlassAppBarBackground(),
    );
  }
}

class _GlassAppBarBackground extends StatelessWidget {
  const _GlassAppBarBackground();

  @override
  Widget build(BuildContext context) {
    // GlassSurface with only the bottom corners rounded, so the strip
    // reads as a floating sheet edge rather than a full card.
    return GlassSurface(
      variant: GlassVariant.floating,
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppTokens.radiusL),
      ),
      child: const SizedBox.expand(),
    );
  }
}

/// Glass navigation bar: the app's bottom navigation on a floating glass
/// strip, so the current route shows through frosted underneath.
///
/// API mirrors the shell's [NavigationBar] usage: [selectedIndex],
/// [onDestinationSelected] and [destinations]. The default (full-width)
/// form is a drop-in replacement for the flat bar in the app shell.
/// [GlassNavigationBar.floating] renders the same bar as a centred pill
/// with screen margins — for screens that want a floating pill nav.
///
/// The bar itself is one [BackdropFilter] (via [GlassSurface]) — the
/// destinations inside it contain no further blur.
class GlassNavigationBar extends StatelessWidget {
  const GlassNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    this.floating = false,
  });

  /// Centred pill variant with 16dp screen margins.
  const GlassNavigationBar.floating({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  }) : floating = true;

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavigationDestination> destinations;

  /// True for the centred pill form, false for the full-width bar.
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bar = NavigationBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      indicatorColor: theme.colorScheme.primaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        return TextStyle(
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
        );
      }),
      destinations: destinations,
    );

    final surface = GlassSurface(
      variant: GlassVariant.floating,
      borderRadius: floating
          ? BorderRadius.circular(AppTokens.radiusXL)
          : BorderRadius.zero,
      child: bar,
    );

    if (!floating) return surface;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.space16,
        0,
        AppTokens.space16,
        AppTokens.space16,
      ),
      child: surface,
    );
  }
}

/// Glass floating action button: a floating-glass circular/rounded
/// button with an icon and optional label.
///
/// Rendered as a [GlassSurface] ([GlassVariant.floating]) with an
/// [InkWell] press state — not a Material [FloatingActionButton] — so
/// its frosted surface matches the rest of the system. Place it in a
/// scaffold's `floatingActionButton` slot. Minimum touch target is
/// 48dp; the icon carries a [tooltip] (which reaches screen readers).
class GlassFloatingActionButton extends StatelessWidget {
  const GlassFloatingActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.label,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  /// Optional text label next to the icon (extended form).
  final String? label;

  /// Screen-reader label / long-press tooltip for the button.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 24),
        if (label != null) ...[
          const SizedBox(width: AppTokens.space8),
          Text(
            label!,
            style: AppTypography.label.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ],
    );
    final button = GlassSurface(
      variant: GlassVariant.floating,
      padding: EdgeInsets.symmetric(
        horizontal: label == null ? AppTokens.space16 : AppTokens.space20,
        vertical: AppTokens.space16,
      ),
      borderRadius: BorderRadius.circular(AppTokens.radiusFull),
      onTap: onPressed,
      semanticLabel: tooltip ?? label,
      child: content,
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
