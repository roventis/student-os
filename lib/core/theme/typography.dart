import 'package:flutter/material.dart';

/// Student OS typography.
///
/// Explicit named [TextStyle]s built on the M3 type scale, using the
/// platform system font (Roboto on Android) — no bundled font. Headings are
/// w700, line heights ~1.3–1.4. Metric styles use tabular figures so
/// numbers do not jitter when they change.
abstract final class AppTypography {
  /// Hero / display text (28/700).
  static const TextStyle display = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.5,
  );

  /// Page titles (22/700).
  static const TextStyle pageTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.25,
  );

  /// Section headings (17/700).
  static const TextStyle sectionTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );

  /// Card titles (15/600).
  static const TextStyle cardTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  /// Default body text (15/400).
  static const TextStyle body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  /// Secondary body text (13/400).
  static const TextStyle bodySmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  /// Captions and eyebrows (12/500).
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.35,
  );

  /// Labels and button text (13/600).
  static const TextStyle label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  /// Large metric values (28/700, tabular figures).
  static const TextStyle metric = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.2,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Compact metric values (20/700, tabular figures).
  static const TextStyle metricSmall = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.25,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// M3 [TextTheme] wired from the named styles above, so
  /// `Theme.of(context).textTheme` stays the single way screens read type.
  static TextTheme get textTheme => const TextTheme(
    displayLarge: display,
    displayMedium: display,
    displaySmall: pageTitle,
    headlineLarge: pageTitle,
    headlineMedium: pageTitle,
    headlineSmall: metricSmall,
    titleLarge: sectionTitle,
    titleMedium: cardTitle,
    titleSmall: cardTitle,
    bodyLarge: body,
    bodyMedium: bodySmall,
    bodySmall: caption,
    labelLarge: label,
    labelMedium: label,
    labelSmall: caption,
  );
}
