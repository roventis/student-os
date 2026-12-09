import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../buttons.dart';
import 'surface_surface.dart';

/// Surface dialog: title, content and actions on a floating surface surface.
///
/// Mirrors the [AlertDialog] slot shape (title / content / actions) so
/// redesigned screens can swap it one-for-one. The dialog surface is one
/// [SurfaceSurface] ([SurfaceVariant.floating]); the barrier behind it is the
/// theme scrim. Show it with [SurfaceDialog.show].
class SurfaceDialog extends StatelessWidget {
  const SurfaceDialog({
    super.key,
    this.title,
    this.content,
    this.actions,
    this.semanticLabel,
  });

  final Widget? title;
  final Widget? content;

  /// Action buttons, laid out in a row like [AlertDialog.actions].
  final List<Widget>? actions;

  /// Screen-reader label for the dialog. Defaults to the title text
  /// when the title is a [Text] widget.
  final String? semanticLabel;

  /// Shows the dialog and returns the value passed to
  /// `Navigator.pop`, or null on dismiss.
  static Future<T?> show<T>(
    BuildContext context, {
    Widget? title,
    Widget? content,
    List<Widget>? actions,
    String? semanticLabel,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: Theme.of(context).colorScheme.scrim,
      builder: (context) => SurfaceDialog(
        title: title,
        content: content,
        actions: actions,
        semanticLabel: semanticLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label =
        semanticLabel ?? (title is Text ? (title as Text).data : null);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(AppTokens.space24),
      child: SurfaceSurface(
        variant: SurfaceVariant.floating,
        padding: const EdgeInsets.all(AppTokens.space24),
        borderRadius: BorderRadius.circular(AppTokens.radiusSheet),
        semanticLabel: label,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null)
              DefaultTextStyle(
                style: AppTypography.pageTitle.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                child: title!,
              ),
            if (content != null) ...[
              const SizedBox(height: AppTokens.space12),
              DefaultTextStyle(
                style: AppTypography.body.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                child: content!,
              ),
            ],
            if (actions != null && actions!.isNotEmpty) ...[
              const SizedBox(height: AppTokens.space24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  for (var i = 0; i < actions!.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppTokens.space8),
                    actions![i],
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Surface bottom sheet: drag handle, title with an optional Reset action,
/// scrollable content and a full-width Apply button. It is the one
/// filter-sheet implementation in the app (the legacy `FilterBottomSheet`
/// was deleted in wave 3b — every call site already used this one).
/// Shown via [showSurfaceBottomSheet], which uses a transparent sheet
/// background so the floating surface surface is the sheet.
class SurfaceBottomSheet extends StatelessWidget {
  const SurfaceBottomSheet({
    super.key,
    required this.title,
    required this.children,
    this.onApply,
    this.onReset,
    this.applyLabel = 'Apply',
    this.resetLabel = 'Reset',
  });

  final String title;
  final List<Widget> children;
  final VoidCallback? onApply;
  final VoidCallback? onReset;
  final String applyLabel;
  final String resetLabel;

  @override
  Widget build(BuildContext context) {
    return SurfaceSurface(
      variant: SurfaceVariant.floating,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppTokens.radiusSheet),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.space16,
            AppTokens.space8,
            AppTokens.space16,
            AppTokens.space16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle (matches the framework handle's look).
              Center(
                child: Container(
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(title, style: AppTypography.sectionTitle),
                    ),
                  ),
                  if (onReset != null)
                    TextButton(onPressed: onReset, child: Text(resetLabel)),
                ],
              ),
              const SizedBox(height: AppTokens.space12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: children,
                  ),
                ),
              ),
              if (onApply != null) ...[
                const SizedBox(height: AppTokens.space16),
                PrimaryButton(
                  label: applyLabel,
                  fullWidth: true,
                  onPressed: onApply,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows [SurfaceBottomSheet] as a modal bottom sheet with a drag handle,
/// safe-area handling and a scroll-controlled height. The sheet
/// background is transparent — the surface surface is the sheet — and the
/// barrier is the theme scrim.
Future<T?> showSurfaceBottomSheet<T>(
  BuildContext context, {
  required String title,
  required List<Widget> children,
  VoidCallback? onApply,
  VoidCallback? onReset,
  String applyLabel = 'Apply',
  String resetLabel = 'Reset',
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    barrierColor: Theme.of(context).colorScheme.scrim,
    builder: (context) => SurfaceBottomSheet(
      title: title,
      onApply: onApply,
      onReset: onReset,
      applyLabel: applyLabel,
      resetLabel: resetLabel,
      children: children,
    ),
  );
}
