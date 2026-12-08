import 'package:flutter/material.dart';

/// The app's colors: navy for titles, main buttons and key numbers; mint for calm fields and tags.
/// Everything else is white, light grey and thin lines (no shadows, no gradients).
class AppColors {
  static const navy = Color(0xFF1A385C);
  static const mint = Color(0xFFE7FFDD);
  static const mintOnNavy = Color(0xFFCDEFC2); // secondary text on a navy field

  static const primary = navy;
  static const background = Color(0xFFF5F7F6); // the ground behind cards
  static const surface = Colors.white; // cards, lists and fields
  static const border = Color(0xFFE4E9E7); // card edges
  static const rule = Color(0xFFEEF2F0); // lines between rows
  static const control = Color(0xFFD3DCD8); // field and button outlines

  static const text = Color(0xFF14263D);
  static const textMuted = Color(0xFF5B6876); // secondary text (5.7:1 on white)

  // Status: always a pale fill with dark text of the same hue.
  static const dangerBg = Color(0xFFFDECEC);
  static const dangerInk = Color(0xFF8A1C1C);
  static const warningBg = Color(0xFFFFF3DC);
  static const warningInk = Color(0xFF7A4A06);
  static const error = Color(0xFFB42323);

  static const accent = warningInk; // older name, used for deadline marks
}

/// Chart shades from navy to pale sage, then grey for "the rest" (one hue family, not a rainbow).
const List<Color> chartShades = [
  Color(0xFF1A385C),
  Color(0xFF52708F),
  Color(0xFF93AAC2),
  Color(0xFFB7D4B0),
  Color(0xFFD9E1DD),
];

/// Money and other numbers use tabular figures, so amounts line up digit under digit.
const List<FontFeature> tabularFigures = [FontFeature.tabularFigures()];

ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.navy,
    primary: AppColors.navy,
    onPrimary: Colors.white,
    secondaryContainer: AppColors.mint,
    onSecondaryContainer: AppColors.navy,
    surface: AppColors.surface,
    onSurface: AppColors.text,
    error: AppColors.error,
  );

  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: AppColors.control),
  );
  const buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14)));

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    fontFamily: 'Plex', // one font for Arabic and English
    scaffoldBackgroundColor: AppColors.background,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(fontFamily: 'Plex', fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.rule, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: const TextStyle(color: AppColors.textMuted),
      prefixIconColor: AppColors.textMuted,
      suffixIconColor: AppColors.textMuted,
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(borderSide: const BorderSide(color: AppColors.navy, width: 1.6)),
      errorBorder: fieldBorder.copyWith(borderSide: const BorderSide(color: AppColors.error)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: buttonShape,
        textStyle: const TextStyle(fontFamily: 'Plex', fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.navy,
        minimumSize: const Size(0, 48),
        side: const BorderSide(color: AppColors.control),
        shape: buttonShape,
        textStyle: const TextStyle(fontFamily: 'Plex', fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.navy,
        textStyle: const TextStyle(fontFamily: 'Plex', fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.text,
        selectedBackgroundColor: AppColors.navy,
        selectedForegroundColor: Colors.white,
        side: const BorderSide(color: AppColors.control),
        textStyle: const TextStyle(fontFamily: 'Plex', fontSize: 13, fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.mint,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Plex',
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400,
          color: states.contains(WidgetState.selected) ? AppColors.navy : AppColors.textMuted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 24,
          color: states.contains(WidgetState.selected) ? AppColors.navy : AppColors.textMuted,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.mint,
      side: const BorderSide(color: AppColors.control),
      shape: const StadiumBorder(),
      labelStyle: const TextStyle(fontFamily: 'Plex', fontSize: 13, color: AppColors.text),
      checkmarkColor: AppColors.navy,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? AppColors.navy : AppColors.control,
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? AppColors.navy : Colors.transparent,
      ),
      side: const BorderSide(color: AppColors.control, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.navy,
      contentTextStyle: const TextStyle(fontFamily: 'Plex', fontSize: 14, color: Colors.white, height: 1.4),
      actionTextColor: AppColors.mint,
      closeIconColor: AppColors.mintOnNavy,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    listTileTheme: const ListTileThemeData(iconColor: AppColors.textMuted, textColor: AppColors.text),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.navy),
  );
}
