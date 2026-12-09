import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'glass_surface.dart';

/// Shared decoration for glass text fields: the [GlassSurface] provides
/// the frosted fill and border, so the [TextField] itself renders
/// borderless with a transparent fill. An [errorText] switches the
/// surface border to the theme error colour (never colour alone — the
/// error text is also shown).
InputDecoration _glassDecoration({
  required BuildContext context,
  String? hintText,
  String? labelText,
  String? errorText,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  final theme = Theme.of(context);
  return InputDecoration(
    hintText: hintText,
    labelText: labelText,
    errorText: errorText,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: false,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
    hintStyle: theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    ),
    labelStyle: theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    ),
    errorStyle: theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.error,
    ),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppTokens.space16,
      vertical: AppTokens.space12,
    ),
  );
}

/// Glass search field: a frosted search input with a search prefix icon
/// and a clear button that appears only while there is text. Mirrors the
/// [SearchField] API (same parameter names and meanings).
class GlassSearchField extends StatefulWidget {
  const GlassSearchField({
    super.key,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.hintText = 'Search',
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String hintText;
  final bool autofocus;

  @override
  State<GlassSearchField> createState() => _GlassSearchFieldState();
}

class _GlassSearchFieldState extends State<GlassSearchField> {
  late final TextEditingController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) {
        return GlassSurface(
          variant: GlassVariant.secondary,
          padding: EdgeInsets.zero,
          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
          child: TextField(
            controller: _controller,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            autofocus: widget.autofocus,
            textInputAction: TextInputAction.search,
            decoration: _glassDecoration(
              context: context,
              hintText: widget.hintText,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: 'Clear search',
                      onPressed: () {
                        _controller.clear();
                        widget.onChanged?.call('');
                      },
                    ),
            ),
          ),
        );
      },
    );
  }
}

/// Glass text field: a frosted labelled input. Mirrors the [AppTextField]
/// API (same parameter names and meanings). The field's border is the
/// glass edge; when [errorText] is set the edge turns into the theme
/// error colour and the error text is shown below the input.
class GlassInputField extends StatelessWidget {
  const GlassInputField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.maxLines = 1,
    this.onChanged,
    this.validator,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassSurface(
      variant: GlassVariant.secondary,
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(AppTokens.radiusInput),
      borderColor: errorText == null ? null : theme.colorScheme.error,
      child: TextFormField(
        controller: controller,
        decoration: _glassDecoration(
          context: context,
          labelText: label,
          hintText: hint,
          errorText: errorText,
        ),
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        obscureText: obscureText,
        maxLines: maxLines,
        onChanged: onChanged,
        validator: validator,
        autofocus: autofocus,
        // Keeps the field visible above the keyboard when the form scrolls.
        scrollPadding: const EdgeInsets.only(bottom: AppTokens.space48),
      ),
    );
  }
}
