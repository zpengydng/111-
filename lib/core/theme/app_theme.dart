import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';

enum AppAccent {
  clay('赤陶', Color(0xFFD97757), Color(0xFFB55436), Color(0xFFEBA086)),
  blue('海蓝', Color(0xFF1685F8), Color(0xFF0B63C4), Color(0xFF8CC6FF)),
  violet('紫罗兰', Color(0xFF7C6CF6), Color(0xFF5B4BC4), Color(0xFFC4B5FF)),
  mint('薄荷', Color(0xFF12B39B), Color(0xFF0B7D6C), Color(0xFF7FE8D6)),
  amber('琥珀', Color(0xFFE0912F), Color(0xFFA5661A), Color(0xFFFFCE8F)),
  rose('玫瑰', Color(0xFFE5627E), Color(0xFFA93E54), Color(0xFFFFAFC0));

  const AppAccent(this.label, this.primary, this.deep, this.darkText);
  final String label;
  final Color primary;
  final Color deep;
  final Color darkText;

  static AppAccent fromName(String? name) {
    return AppAccent.values.firstWhere(
      (e) => e.name == name,
      orElse: () => AppAccent.clay,
    );
  }
}

/// Claude 温润纸感扩展色板
@immutable
class PaperColors extends ThemeExtension<PaperColors> {
  const PaperColors({
    required this.canvas,
    required this.card,
    required this.cardElevated,
    required this.iconTile,
    required this.iconFg,
    required this.border,
    required this.borderStrong,
    required this.ink,
    required this.inkSoft,
    required this.inkMuted,
    required this.accentText,
  });

  final Color canvas;
  final Color card;
  final Color cardElevated;
  final Color iconTile;
  final Color iconFg;
  final Color border;
  final Color borderStrong;
  final Color ink;
  final Color inkSoft;
  final Color inkMuted;
  final Color accentText;

  @override
  PaperColors copyWith({
    Color? canvas,
    Color? card,
    Color? cardElevated,
    Color? iconTile,
    Color? iconFg,
    Color? border,
    Color? borderStrong,
    Color? ink,
    Color? inkSoft,
    Color? inkMuted,
    Color? accentText,
  }) {
    return PaperColors(
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      cardElevated: cardElevated ?? this.cardElevated,
      iconTile: iconTile ?? this.iconTile,
      iconFg: iconFg ?? this.iconFg,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      ink: ink ?? this.ink,
      inkSoft: inkSoft ?? this.inkSoft,
      inkMuted: inkMuted ?? this.inkMuted,
      accentText: accentText ?? this.accentText,
    );
  }

  @override
  PaperColors lerp(ThemeExtension<PaperColors>? other, double t) {
    if (other is! PaperColors) return this;
    return PaperColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardElevated: Color.lerp(cardElevated, other.cardElevated, t)!,
      iconTile: Color.lerp(iconTile, other.iconTile, t)!,
      iconFg: Color.lerp(iconFg, other.iconFg, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSoft: Color.lerp(inkSoft, other.inkSoft, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
    );
  }
}

class AppTheme {
  AppTheme._();

  static const List<String> serifFallback = [
    'Songti SC',
    'Noto Serif SC',
    'Source Han Serif SC',
    'Georgia',
    'serif',
  ];

  static const TextStyle tabularStyle = TextStyle(
    fontFeatures: [FontFeature.tabularFigures()],
    fontFamily: 'monospace',
  );

  static TextStyle displaySerif(BuildContext context, {double size = 24, FontWeight weight = FontWeight.w600, Color? color}) {
    final paper = Theme.of(context).extension<PaperColors>()!;
    return TextStyle(
      fontFamily: 'Georgia',
      fontFamilyFallback: serifFallback,
      fontSize: size,
      fontWeight: weight,
      height: 1.28,
      letterSpacing: -0.3,
      color: color ?? paper.ink,
    );
  }

  static ThemeData light(AppAccent accent) {
    final paper = PaperColors(
      canvas: const Color(0xFFFAF9F5),
      card: const Color(0xFFFFFFFF),
      cardElevated: const Color(0xFFF3F1EA),
      iconTile: const Color(0xFFF3F1EA),
      iconFg: const Color(0xFF3D3929),
      border: const Color(0x1A3D3929),
      borderStrong: const Color(0x2B3D3929),
      ink: const Color(0xFF141413),
      inkSoft: const Color(0xFF57534A),
      inkMuted: const Color(0xFF7D786E),
      accentText: accent.deep,
    );
    return _build(Brightness.light, accent, paper);
  }

  static ThemeData dark(AppAccent accent) {
    final paper = PaperColors(
      canvas: const Color(0xFF1A1918),
      card: const Color(0xFF242320),
      cardElevated: const Color(0xFF2D2C28),
      iconTile: const Color(0x0FFFF8EB),
      iconFg: accent.darkText,
      border: const Color(0x18FFF8EB),
      borderStrong: const Color(0x29FFF8EB),
      ink: const Color(0xFFECEAE4),
      inkSoft: const Color(0xFFB2ADA4),
      inkMuted: const Color(0xFF8A857C),
      accentText: accent.darkText,
    );
    return _build(Brightness.dark, accent, paper);
  }

  static ThemeData _build(Brightness brightness, AppAccent accent, PaperColors paper) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: accent.primary,
      brightness: brightness,
      primary: accent.primary,
      surface: paper.card,
      onSurface: paper.ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: paper.canvas,
      extensions: [paper],
      appBarTheme: AppBarTheme(
        backgroundColor: paper.canvas,
        foregroundColor: paper.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Georgia',
          fontFamilyFallback: serifFallback,
          fontSize: 21,
          fontWeight: FontWeight.w600,
          color: paper.ink,
        ),
        shape: Border(bottom: BorderSide(color: paper.border, width: 1)),
      ),
      cardTheme: CardThemeData(
        color: paper.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: paper.border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(color: paper.border, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: paper.ink,
          backgroundColor: isDark ? const Color(0x0DFFF8EB) : Colors.white,
          side: BorderSide(color: paper.borderStrong),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF161514) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: paper.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: paper.borderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accent.primary, width: 1.5),
        ),
      ),
    );
  }
}
