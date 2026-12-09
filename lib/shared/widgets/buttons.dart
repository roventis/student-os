import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Primary and secondary buttons.
///
/// Both are 48dp tall ([AppTokens.minTouchTarget]), use the 14dp button
/// radius, support a loading state (spinner replaces the icon, button is
/// disabled while loading) and can stretch full-width.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final button = FilledButton(
      onPressed: isLoading ? null : onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: theme.colorScheme.onPrimary,
              ),
            )
          else if (icon != null)
            Icon(icon, size: 18),
          if (isLoading || icon != null)
            const SizedBox(width: AppTokens.space8),
          // Phase 1.8 wave 3a: the label flexes and ellipsizes instead
          // of overflowing the button's bounds. That is the real fix
          // for the 320dp faculty-dashboard overflow (the engine test
          // font advances ~1em/glyph; in Roboto the same labels fit
          // with ~80px slack, and a button must never overflow at any
          // font — it truncates). The icon keeps its fixed size.
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
    if (!fullWidth) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final button = OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: theme.colorScheme.primary,
              ),
            )
          else if (icon != null)
            Icon(icon, size: 18),
          if (isLoading || icon != null)
            const SizedBox(width: AppTokens.space8),
          // Phase 1.8 wave 3a: same flex-and-ellipsize fix as
          // [PrimaryButton] — see the note there. This is the other
          // half of the 320dp faculty-dashboard overflow.
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
    if (!fullWidth) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}
