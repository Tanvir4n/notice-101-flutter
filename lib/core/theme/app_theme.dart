import 'package:flutter/material.dart';

/// Design tokens for Notice 101, derived from the assessment palette:
/// `#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`.
@immutable
class NoticeThemeTokens extends ThemeExtension<NoticeThemeTokens> {
  const NoticeThemeTokens({
    required this.primary,
    required this.tint,
    required this.ink,
    required this.mutedInk,
    required this.error,
    required this.errorSoft,
    required this.surfaceCard,
    required this.unreadCardBg,
    required this.unreadBorder,
    required this.readBorder,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.snackbarBg,
    required this.snackbarFg,
    required this.snackbarAction,
    required this.spaceXs,
    required this.spaceSm,
    required this.spaceMd,
    required this.spaceLg,
    required this.spaceXl,
    required this.cardRadius,
    required this.chipRadius,
  });

  final Color primary;
  final Color tint;
  final Color ink;
  final Color mutedInk;
  final Color error;
  final Color errorSoft;
  final Color surfaceCard;
  final Color unreadCardBg;
  final Color unreadBorder;
  final Color readBorder;
  final Color skeletonBase;
  final Color skeletonHighlight;
  final Color snackbarBg;
  final Color snackbarFg;
  final Color snackbarAction;

  final double spaceXs;
  final double spaceSm;
  final double spaceMd;
  final double spaceLg;
  final double spaceXl;
  final double cardRadius;
  final double chipRadius;

  static const light = NoticeThemeTokens(
    primary: Color(0xFF0891B2),
    tint: Color(0xFFE6F6FA),
    ink: Color(0xFF0F2530),
    mutedInk: Color(0xFF64748B),
    error: Color(0xFFE5484D),
    errorSoft: Color(0xFFFDECEC),
    surfaceCard: Color(0xFFFFFFFF),
    unreadCardBg: Color(0xFFFFFFFF),
    unreadBorder: Color(0xFFE2E8F0),
    readBorder: Color(0xFFE2E8F0),
    skeletonBase: Color(0xFFE2E8F0),
    skeletonHighlight: Color(0xFFF1F5F9),
    snackbarBg: Color(0xFF0F2530),
    snackbarFg: Color(0xFFFFFFFF),
    snackbarAction: Color(0xFFF5B841),
    spaceXs: 4,
    spaceSm: 8,
    spaceMd: 12,
    spaceLg: 16,
    spaceXl: 24,
    cardRadius: 14,
    chipRadius: 20,
  );

  static const dark = NoticeThemeTokens(
    primary: Color(0xFF22B8CF),
    tint: Color(0xFF133442),
    ink: Color(0xFFF1F5F9),
    mutedInk: Color(0xFF94A3B8),
    error: Color(0xFFF26B6F),
    errorSoft: Color(0xFF3B1B1E),
    surfaceCard: Color(0xFF122B37),
    unreadCardBg: Color(0xFF163847),
    unreadBorder: Color(0xFF1E5D73),
    readBorder: Color(0xFF1F3A47),
    skeletonBase: Color(0xFF1E3946),
    skeletonHighlight: Color(0xFF284A5A),
    snackbarBg: Color(0xFF1E293B),
    snackbarFg: Color(0xFFF8FAFC),
    snackbarAction: Color(0xFFF5B841),
    spaceXs: 4,
    spaceSm: 8,
    spaceMd: 12,
    spaceLg: 16,
    spaceXl: 24,
    cardRadius: 14,
    chipRadius: 20,
  );

  @override
  NoticeThemeTokens copyWith({
    Color? primary,
    Color? tint,
    Color? ink,
    Color? mutedInk,
    Color? error,
    Color? errorSoft,
    Color? surfaceCard,
    Color? unreadCardBg,
    Color? unreadBorder,
    Color? readBorder,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? snackbarBg,
    Color? snackbarFg,
    Color? snackbarAction,
  }) {
    return NoticeThemeTokens(
      primary: primary ?? this.primary,
      tint: tint ?? this.tint,
      ink: ink ?? this.ink,
      mutedInk: mutedInk ?? this.mutedInk,
      error: error ?? this.error,
      errorSoft: errorSoft ?? this.errorSoft,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      unreadCardBg: unreadCardBg ?? this.unreadCardBg,
      unreadBorder: unreadBorder ?? this.unreadBorder,
      readBorder: readBorder ?? this.readBorder,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      snackbarBg: snackbarBg ?? this.snackbarBg,
      snackbarFg: snackbarFg ?? this.snackbarFg,
      snackbarAction: snackbarAction ?? this.snackbarAction,
      spaceXs: spaceXs,
      spaceSm: spaceSm,
      spaceMd: spaceMd,
      spaceLg: spaceLg,
      spaceXl: spaceXl,
      cardRadius: cardRadius,
      chipRadius: chipRadius,
    );
  }

  @override
  NoticeThemeTokens lerp(covariant ThemeExtension<NoticeThemeTokens>? other, double t) {
    if (other is! NoticeThemeTokens) return this;
    return NoticeThemeTokens(
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      tint: Color.lerp(tint, other.tint, t) ?? tint,
      ink: Color.lerp(ink, other.ink, t) ?? ink,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t) ?? mutedInk,
      error: Color.lerp(error, other.error, t) ?? error,
      errorSoft: Color.lerp(errorSoft, other.errorSoft, t) ?? errorSoft,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t) ?? surfaceCard,
      unreadCardBg: Color.lerp(unreadCardBg, other.unreadCardBg, t) ?? unreadCardBg,
      unreadBorder: Color.lerp(unreadBorder, other.unreadBorder, t) ?? unreadBorder,
      readBorder: Color.lerp(readBorder, other.readBorder, t) ?? readBorder,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t) ?? skeletonBase,
      skeletonHighlight: Color.lerp(skeletonHighlight, other.skeletonHighlight, t) ?? skeletonHighlight,
      snackbarBg: Color.lerp(snackbarBg, other.snackbarBg, t) ?? snackbarBg,
      snackbarFg: Color.lerp(snackbarFg, other.snackbarFg, t) ?? snackbarFg,
      snackbarAction: Color.lerp(snackbarAction, other.snackbarAction, t) ?? snackbarAction,
      spaceXs: spaceXs,
      spaceSm: spaceSm,
      spaceMd: spaceMd,
      spaceLg: spaceLg,
      spaceXl: spaceXl,
      cardRadius: cardRadius,
      chipRadius: chipRadius,
    );
  }
}

/// Builds light and dark [ThemeData] for Notice 101.
abstract final class AppTheme {
  static ThemeData light() {
    const tokens = NoticeThemeTokens.light;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: tokens.primary,
      brightness: Brightness.light,
      primary: tokens.primary,
      error: tokens.error,
      surface: const Color(0xFFFFFFFF),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFFFFFFF),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFFFFFFFF),
        foregroundColor: tokens.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.snackbarBg,
        contentTextStyle: TextStyle(color: tokens.snackbarFg, fontSize: 14),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      extensions: const [tokens],
    );
  }

  static ThemeData dark() {
    const tokens = NoticeThemeTokens.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: tokens.primary,
      brightness: Brightness.dark,
      primary: tokens.primary,
      error: tokens.error,
      surface: const Color(0xFF0B1C24),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF0B1C24),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF0B1C24),
        foregroundColor: tokens.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.snackbarBg,
        contentTextStyle: TextStyle(color: tokens.snackbarFg, fontSize: 14),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      extensions: const [tokens],
    );
  }
}

extension NoticeThemeContext on BuildContext {
  NoticeThemeTokens get noticeTokens =>
      Theme.of(this).extension<NoticeThemeTokens>() ?? NoticeThemeTokens.light;
}
