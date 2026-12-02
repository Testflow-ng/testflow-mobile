import 'dart:ui' show FontFeature, FontVariation;

import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_dimens.dart';

/// TestFlow's three-voice type system.
///
/// The app used Bricolage Grotesque over Inter, which is the website's pairing.
/// On a phone that combination flattens out: Bricolage's flare only shows above
/// ~40px, and Inter at 13–15px is the single most anonymous thing a screen can
/// wear. Three faces, each with one job:
///
/// * **[display] — Gabarito.** Headings, screen titles, the score. Geometric
///   with a high x-height and soft, slightly rounded terminals, so it sits next
///   to Flo without either looking out of place. Tight negative tracking above
///   24px, loosening as the size drops.
/// * **[body] — Plus Jakarta Sans.** Every sentence, label and button. Humanist
///   and open at 13–16px, which is where an exam app actually lives, and its
///   wide apertures survive the low-density Android screens most students use.
/// * **[numeric] — Space Grotesk, tabular.** The timer, scores, ranks, streaks,
///   question counters. Fixed-width figures so a counting-down clock does not
///   shift its own layout every second — the reason this third face exists.
///
/// Nothing here picks a face per widget. Screens ask for a role
/// (`textTheme.headlineMedium`, `AppTypography.metric(...)`) and the role knows
/// which face it is.
class AppTypography {
  AppTypography._();

  // ─── Faces ────────────────────────────────────────────────────────────────

  /// The three families are bundled variable fonts (see pubspec), not
  /// `google_fonts`. One file per family covers every weight, and the weight
  /// is set through `fontVariations` as well as `fontWeight`: without the
  /// variation axis Flutter renders one static instance and *synthesises* the
  /// rest by smearing the outline, which is what makes bundled variable fonts
  /// look muddy at 13px.
  static const displayFamily = 'Gabarito';
  static const bodyFamily = 'PlusJakartaSans';
  static const numericFamily = 'SpaceGrotesk';

  static List<FontVariation> _wght(FontWeight w) => [
        FontVariation('wght', w.value.toDouble()),
      ];

  /// Display face: headings, titles, big numbers with personality.
  static TextStyle display({
    double? fontSize,
    FontWeight fontWeight = FontWeight.w700,
    double? letterSpacing,
    double? height,
    Color? color,
  }) =>
      TextStyle(
        fontFamily: displayFamily,
        fontSize: fontSize,
        fontWeight: fontWeight,
        fontVariations: _wght(fontWeight),
        letterSpacing: letterSpacing,
        height: height,
        color: color,
      );

  /// Body face: prose, labels, inputs, buttons.
  static TextStyle body({
    double? fontSize,
    FontWeight fontWeight = FontWeight.w400,
    double? letterSpacing,
    double? height,
    Color? color,
  }) =>
      TextStyle(
        fontFamily: bodyFamily,
        fontSize: fontSize,
        fontWeight: fontWeight,
        fontVariations: _wght(fontWeight),
        letterSpacing: letterSpacing,
        height: height,
        color: color,
      );

  /// Metric face: any number that changes while the user is looking at it.
  /// Tabular figures are the whole point — do not swap this for [body].
  static TextStyle metric({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w600,
    double? letterSpacing,
    double? height,
    Color? color,
  }) =>
      TextStyle(
        fontFamily: numericFamily,
        fontSize: fontSize,
        fontWeight: fontWeight,
        fontVariations: _wght(fontWeight),
        letterSpacing: letterSpacing ?? -0.01 * fontSize,
        height: height ?? 1.1,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// The logotype. Pacifico, and **only** for the word "TestFlow" on the
  /// splash.
  ///
  /// A brush script is a signature, not a typeface: it has one weight, no
  /// tabular figures, and at 15px it is unreadable. Using it for a heading or a
  /// button is how an app ends up looking like a bakery. If a second place ever
  /// needs the wordmark, it calls this — it does not reach for the family name.
  static const wordmarkFamily = 'Pacifico';

  static TextStyle wordmark({
    required double fontSize,
    double? letterSpacing,
    Color? color,
  }) =>
      TextStyle(
        fontFamily: wordmarkFamily,
        fontSize: fontSize,
        // Pacifico's glyphs already connect; the default tracking pushes them
        // apart and breaks the join between the letters.
        letterSpacing: letterSpacing ?? fontSize * -0.012,
        height: 1.15,
        color: color,
      );

  /// The redesign's single typeface. Screens move to it one at a time.
  static const brandFamily = 'Satoshi';

  static TextStyle brand({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w500,
    double? letterSpacing,
    double? height,
    Color? color,
  }) =>
      TextStyle(
        fontFamily: brandFamily,
        fontSize: fontSize,
        fontWeight: fontWeight,
        fontVariations: _wght(fontWeight),
        letterSpacing: letterSpacing,
        height: height,
        color: color,
      );

  /// Family names, for the rare place that needs a raw `fontFamily` string.
  static String get displayFontFamily => displayFamily;
  static String get bodyFontFamily => bodyFamily;
  static String get numericFontFamily => numericFamily;

  // ─── Roles ────────────────────────────────────────────────────────────────

  static TextTheme buildTextTheme({bool dark = false}) {
    final textColor =
        dark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final mutedColor =
        dark ? AppColors.textMutedDark : AppColors.textMutedLight;

    return TextTheme(
      // Display — splash, welcome hero, result score. Rare and large.
      displayLarge: display(
        fontSize: 50,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.035 * 50,
        height: 1.02,
        color: textColor,
      ),
      displayMedium: display(
        fontSize: 40,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.032 * 40,
        height: 1.04,
        color: textColor,
      ),
      displaySmall: display(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.028 * 32,
        height: 1.08,
        color: textColor,
      ),

      // Headline — screen titles and section heads.
      headlineLarge: display(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.026 * 28,
        height: 1.12,
        color: textColor,
      ),
      headlineMedium: display(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.022 * 23,
        height: 1.2,
        color: textColor,
      ),
      headlineSmall: display(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.016 * 19,
        height: 1.3,
        color: textColor,
      ),

      // Title — card headers, list rows. Body face: these sit inside prose.
      titleLarge: body(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.012 * 17,
        height: 1.35,
        color: textColor,
      ),
      titleMedium: body(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.006 * 15,
        height: 1.45,
        color: textColor,
      ),
      titleSmall: body(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.4,
        color: textColor,
      ),

      // Body — question stems, explanations, help text.
      // 1.6 rather than the website's 1.75: on a 6in screen that much leading
      // pulls a four-line question stem past the fold.
      bodyLarge: body(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.003 * 17,
        height: 1.55,
        color: textColor,
      ),
      bodyMedium: body(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.6,
        color: textColor,
      ),
      bodySmall: body(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.002 * 13,
        height: 1.5,
        color: mutedColor,
      ),

      // Label — buttons, chips, nav, overlines.
      labelLarge: body(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.004 * 15,
        height: 1.2,
        color: textColor,
      ),
      labelMedium: body(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.01 * 12.5,
        height: 1.35,
        color: mutedColor,
      ),
      labelSmall: body(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.04 * 11,
        height: 1.3,
        color: mutedColor,
      ),
    );
  }
}

/// Shadow tokens matching the website's shadow system
class AppShadows {
  AppShadows._();

  /// Soft layered card shadow for borderless light-mode surfaces.
  static List<BoxShadow> get card => [
        BoxShadow(
          color: const Color(0xFF0F172A).withOpacity(0.04),
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
        BoxShadow(
          color: const Color(0xFF0F172A).withOpacity(0.05),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get xs => [
        BoxShadow(
          color: const Color(0xFF0F172A).withOpacity(0.04),
          blurRadius: AppDimens.shadowBlurXs,
          offset: const Offset(0, 1),
        ),
      ];

  static List<BoxShadow> get sm => [
        BoxShadow(
          color: const Color(0xFF0F172A).withOpacity(0.08),
          blurRadius: AppDimens.shadowBlurSm,
          offset: const Offset(0, 1),
        ),
      ];

  static List<BoxShadow> get md => [
        BoxShadow(
          color: const Color(0xFF0F172A).withOpacity(0.08),
          blurRadius: AppDimens.shadowBlurMd,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> get lg => [
        BoxShadow(
          color: const Color(0xFF0F172A).withOpacity(0.12),
          blurRadius: AppDimens.shadowBlurLg,
          offset: const Offset(0, 20),
        ),
      ];

  static List<BoxShadow> get xl => [
        BoxShadow(
          color: const Color(0xFF0F172A).withOpacity(0.16),
          blurRadius: AppDimens.shadowBlurXl,
          offset: const Offset(0, 24),
        ),
      ];

  static List<BoxShadow> primaryGlow(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.25),
          blurRadius: 24,
          spreadRadius: 0,
          offset: const Offset(0, 8),
        ),
      ];
}
