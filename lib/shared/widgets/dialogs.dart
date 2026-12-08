import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import 'buttons.dart';

/// Confirmation dialog: title, message, cancel + confirm actions.
/// Destructive confirmations (delete, sign out) use the error colour and
/// keep their placement — destructive actions stay pushed away from the
/// primary action.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    this.isDestructive = false,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;

  /// Shows the dialog and returns true when the user confirms, false on
  /// cancel, null on dismiss.
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool isDestructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => ConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        isDestructive: isDestructive,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final confirmButton = isDestructive
        ? FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          )
        : FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          );
    return AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        confirmButton,
      ],
    );
  }
}

/// Filter bottom sheet: drag handle, title with a Reset action, scrollable
/// filter content and a full-width Apply button. The sheet is shown via
/// [showFilterBottomSheet], which uses the theme's sheet shape (28dp top
/// radius), the framework drag handle and the scrolled-under safe area.
class FilterBottomSheet extends StatelessWidget {
  const FilterBottomSheet({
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
    return SafeArea(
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
    );
  }
}

/// Shows [FilterBottomSheet] as a modal bottom sheet with a drag handle,
/// safe-area handling and a scroll-controlled height.
Future<T?> showFilterBottomSheet<T>(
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
    showDragHandle: true,
    builder: (context) => FilterBottomSheet(
      title: title,
      onApply: onApply,
      onReset: onReset,
      applyLabel: applyLabel,
      resetLabel: resetLabel,
      children: children,
    ),
  );
}
