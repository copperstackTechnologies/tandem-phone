import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tandem's "bento" design tokens.
///
/// Light mode is the Daylight bento palette, dark mode is Midnight bento.
/// The pastel accents are shared; only grounds, tiles and text change.
@immutable
class Bento extends ThemeExtension<Bento> {
  const Bento({
    required this.bg,
    required this.tile,
    required this.tileAlt,
    required this.text,
    required this.muted,
    required this.inverse,
    required this.onInverse,
    required this.nav,
    required this.navIcon,
    required this.mintText,
    required this.periText,
    required this.butterText,
    required this.danger,
    required this.dangerBg,
    required this.shadows,
  });

  // Shared accents (identical in both modes).
  static const coral = Color(0xFFFF6A3D);
  static const peri = Color(0xFFB8BCFF);
  static const mint = Color(0xFF9FF0C8);
  static const butter = Color(0xFFFFE58A);
  static const rose = Color(0xFFFF9C9C);

  /// Text and icons placed on any of the accent colours above.
  static const onAccent = Color(0xFF0E0E13);

  /// Small dark buttons placed inside accent tiles.
  static const knob = Color(0xFF0E0E13);
  static const onKnob = Color(0xFFF2F2F5);

  final Color bg;
  final Color tile;
  final Color tileAlt;
  final Color text;
  final Color muted;

  /// Selected chips and strong buttons on the ground (ink in light mode, white in dark).
  final Color inverse;
  final Color onInverse;

  final Color nav;
  final Color navIcon;

  /// Accent hues deep enough to read as text on [bg] and [tile].
  final Color mintText;
  final Color periText;
  final Color butterText;

  final Color danger;
  final Color dangerBg;
  final List<BoxShadow> shadows;

  static const daylight = Bento(
    bg: Color(0xFFF4F1EA),
    tile: Color(0xFFFFFFFF),
    tileAlt: Color(0xFFECE8DF),
    text: Color(0xFF16161C),
    muted: Color(0xFF64646D),
    inverse: Color(0xFF16161C),
    onInverse: Color(0xFFFFFFFF),
    nav: Color(0xFF16161C),
    navIcon: Color(0xFFA3A3AF),
    mintText: Color(0xFF13795B),
    periText: Color(0xFF4A4FC4),
    butterText: Color(0xFF8A6500),
    danger: Color(0xFFC81E4B),
    dangerBg: Color(0xFFFFE8EC),
    shadows: [
      BoxShadow(color: Color(0x0A16161C), blurRadius: 2, offset: Offset(0, 1)),
      BoxShadow(color: Color(0x0D16161C), blurRadius: 18, offset: Offset(0, 6)),
    ],
  );

  static const midnight = Bento(
    bg: Color(0xFF0E0E13),
    tile: Color(0xFF18181F),
    tileAlt: Color(0xFF23232C),
    text: Color(0xFFF2F2F5),
    muted: Color(0xFF9A9AA8),
    inverse: Color(0xFFF2F2F5),
    onInverse: Color(0xFF0E0E13),
    nav: Color(0xFF23232C),
    navIcon: Color(0xFF9A9AA8),
    mintText: mint,
    periText: peri,
    butterText: butter,
    danger: Color(0xFFFF8A9A),
    dangerBg: Color(0xFF3A1D24),
    shadows: [],
  );

  static Bento of(BuildContext context) => Theme.of(context).extension<Bento>()!;

  @override
  Bento copyWith() => this;

  @override
  Bento lerp(ThemeExtension<Bento>? other, double t) {
    if (other is! Bento) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return Bento(
      bg: c(bg, other.bg),
      tile: c(tile, other.tile),
      tileAlt: c(tileAlt, other.tileAlt),
      text: c(text, other.text),
      muted: c(muted, other.muted),
      inverse: c(inverse, other.inverse),
      onInverse: c(onInverse, other.onInverse),
      nav: c(nav, other.nav),
      navIcon: c(navIcon, other.navIcon),
      mintText: c(mintText, other.mintText),
      periText: c(periText, other.periText),
      butterText: c(butterText, other.butterText),
      danger: c(danger, other.danger),
      dangerBg: c(dangerBg, other.dangerBg),
      shadows: t < 0.5 ? shadows : other.shadows,
    );
  }
}

ThemeData buildTandemTheme(Brightness brightness) {
  final b = brightness == Brightness.light ? Bento.daylight : Bento.midnight;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: Bento.coral,
    onPrimary: Bento.onAccent,
    primaryContainer: Bento.coral,
    onPrimaryContainer: Bento.onAccent,
    secondary: Bento.peri,
    onSecondary: Bento.onAccent,
    secondaryContainer: Bento.peri,
    onSecondaryContainer: Bento.onAccent,
    tertiary: Bento.mint,
    onTertiary: Bento.onAccent,
    tertiaryContainer: Bento.mint,
    onTertiaryContainer: Bento.onAccent,
    error: b.danger,
    onError: brightness == Brightness.light ? Colors.white : Bento.onAccent,
    errorContainer: b.dangerBg,
    onErrorContainer: b.danger,
    surface: b.tile,
    onSurface: b.text,
    onSurfaceVariant: b.muted,
    surfaceContainerLowest: b.bg,
    surfaceContainerLow: b.bg,
    surfaceContainer: b.tile,
    surfaceContainerHigh: b.tile,
    surfaceContainerHighest: b.tileAlt,
    outline: b.muted,
    outlineVariant: b.tileAlt,
    inverseSurface: b.inverse,
    onInverseSurface: b.onInverse,
    inversePrimary: Bento.coral,
    shadow: Colors.black,
    scrim: Colors.black,
  );

  final base = ThemeData(brightness: brightness, colorScheme: scheme, useMaterial3: true);
  final text = GoogleFonts.manropeTextTheme(base.textTheme).apply(bodyColor: b.text, displayColor: b.text);
  const stadium = StadiumBorder();

  return base.copyWith(
    scaffoldBackgroundColor: b.bg,
    canvasColor: b.bg,
    textTheme: text.copyWith(
      headlineLarge: text.headlineLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1.2),
      headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1),
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.6),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
    extensions: [b],
    appBarTheme: AppBarTheme(
      backgroundColor: b.bg,
      foregroundColor: b.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
    cardTheme: CardThemeData(
      color: b.tile,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Bento.coral,
        foregroundColor: Bento.onAccent,
        minimumSize: const Size(64, 52),
        shape: stadium,
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: b.text,
        backgroundColor: b.tile,
        side: BorderSide.none,
        minimumSize: const Size(64, 48),
        shape: stadium,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: b.text,
        minimumSize: const Size(48, 44),
        shape: stadium,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: b.text)),
    dialogTheme: DialogThemeData(
      backgroundColor: b.bg,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: b.bg,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: b.bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: b.inverse,
      contentTextStyle: TextStyle(color: b.onInverse, fontWeight: FontWeight.w600),
      actionTextColor: Bento.coral,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: b.tile,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: Bento.coral, width: 2),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Bento.onAccent : b.muted),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Bento.mint : b.tileAlt),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Bento.coral : Colors.transparent),
      checkColor: const WidgetStatePropertyAll(Bento.onAccent),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: Bento.coral,
      inactiveTrackColor: b.tileAlt,
      thumbColor: Bento.coral,
      overlayColor: Bento.coral.withValues(alpha: 0.15),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: Bento.coral,
      linearTrackColor: b.tileAlt,
      circularTrackColor: b.tileAlt,
    ),
    dividerTheme: DividerThemeData(color: b.tileAlt, thickness: 1),
    popupMenuTheme: PopupMenuThemeData(
      color: b.tile,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    badgeTheme: const BadgeThemeData(backgroundColor: Bento.coral, textColor: Bento.onAccent),
  );
}
