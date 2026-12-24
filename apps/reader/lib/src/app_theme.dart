import 'package:material_ui/material_ui.dart';

/// Palette for the paper-and-ink reading surface.
///
/// The app is a long-form reading tool, so the base stays warm and quiet; the
/// teal is reserved for the primary action and the rust is reserved for
/// reading progress and small accents. Keeping those roles separate makes the
/// interface easier to scan than a single seed color spread everywhere.
abstract final class ReaderPalette {
  static const Color paper = Color(0xFFF6F1E8);
  static const Color paperLowest = Color(0xFFFFFCF6);
  static const Color paperLow = Color(0xFFFBF7F0);
  static const Color paperContainer = Color(0xFFF1EADE);
  static const Color paperHigh = Color(0xFFECE4D7);
  static const Color paperHighest = Color(0xFFE6DCCE);

  static const Color ink = Color(0xFF211C17);
  static const Color inkSoft = Color(0xFF62594F);
  static const Color inkFaint = Color(0xFF8D8376);
  static const Color hairline = Color(0xFFD9D0C1);

  static const Color teal = Color(0xFF2E5C63);
  static const Color tealDeep = Color(0xFF1B3C42);
  static const Color tealSoft = Color(0xFFD6E6E1);
  static const Color rust = Color(0xFF9B5C3B);
  static const Color rustSoft = Color(0xFFF3DCCB);
  static const Color gold = Color(0xFF756137);

  static const Color readerCanvas = Color(0xFFE8E1D5);
  static const Color readerPage = Color(0xFFFFFDF9);
}

/// Shared motion values. Fast, asymmetric and deliberately small: the app is
/// opened many times a day, so decorative movement never delays the reader.
abstract final class AppMotion {
  /// Strong decelerating curve for elements that appear or respond to touch.
  static const Curve easeOut = Cubic(0.23, 1, 0.32, 1);

  static const Duration press = Duration(milliseconds: 120);
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration medium = Duration(milliseconds: 220);

  /// Respect the platform's "remove animations" accessibility setting.
  static Duration scaled(BuildContext context, Duration duration) {
    final disabled = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return disabled ? Duration.zero : duration;
  }

  /// Sheets enter slightly slower than they leave so dismissal feels snappy.
  static AnimationStyle sheet(BuildContext context) {
    final disabled = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return AnimationStyle(
      duration: disabled ? Duration.zero : const Duration(milliseconds: 280),
      reverseDuration: disabled
          ? Duration.zero
          : const Duration(milliseconds: 200),
    );
  }
}

/// Typography and component defaults shared by every reader screen.
ThemeData buildReaderTheme() {
  final seeded = ColorScheme.fromSeed(
    seedColor: ReaderPalette.teal,
    brightness: Brightness.light,
  );
  final scheme = seeded.copyWith(
    primary: ReaderPalette.teal,
    onPrimary: ReaderPalette.paperLowest,
    primaryContainer: ReaderPalette.tealSoft,
    onPrimaryContainer: ReaderPalette.tealDeep,
    primaryFixed: const Color(0xFFBEE4E4),
    primaryFixedDim: const Color(0xFFA4CCCC),
    onPrimaryFixed: const Color(0xFF123E42),
    onPrimaryFixedVariant: const Color(0xFF2E5C63),
    secondary: ReaderPalette.rust,
    onSecondary: ReaderPalette.paperLowest,
    secondaryContainer: ReaderPalette.rustSoft,
    onSecondaryContainer: const Color(0xFF48200F),
    secondaryFixed: const Color(0xFFFFDBC9),
    secondaryFixedDim: const Color(0xFFF2BDA5),
    onSecondaryFixed: const Color(0xFF3C1808),
    onSecondaryFixedVariant: const Color(0xFF6C3B25),
    tertiary: ReaderPalette.gold,
    onTertiary: ReaderPalette.paperLowest,
    tertiaryContainer: const Color(0xFFEFE1BD),
    onTertiaryContainer: const Color(0xFF3E2F0D),
    surface: ReaderPalette.paper,
    onSurface: ReaderPalette.ink,
    onSurfaceVariant: ReaderPalette.inkSoft,
    surfaceDim: const Color(0xFFE6DFD2),
    surfaceBright: const Color(0xFFFCF8F1),
    surfaceContainerLowest: ReaderPalette.paperLowest,
    surfaceContainerLow: ReaderPalette.paperLow,
    surfaceContainer: ReaderPalette.paperContainer,
    surfaceContainerHigh: ReaderPalette.paperHigh,
    surfaceContainerHighest: ReaderPalette.paperHighest,
    outline: ReaderPalette.inkFaint,
    outlineVariant: ReaderPalette.hairline,
    shadow: const Color(0xFF211C17),
    scrim: const Color(0xFF211C17),
    inverseSurface: const Color(0xFF34302B),
    onInverseSurface: ReaderPalette.paper,
    inversePrimary: const Color(0xFFA8D2CE),
    surfaceTint: Colors.transparent,
  );

  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final textTheme = _buildTextTheme(base.textTheme);
  final rounded16 = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );
  final rounded20 = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20),
  );

  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    canvasColor: scheme.surface,
    textTheme: textTheme,
    primaryTextTheme: base.primaryTextTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: 68,
      titleSpacing: 20,
      iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
      actionsIconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 24),
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.2,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.72)),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.7),
      thickness: 1,
      space: 1,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: rounded16,
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        foregroundColor: scheme.primary,
        side: BorderSide(color: scheme.primary.withValues(alpha: 0.34)),
        shape: rounded16,
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: scheme.onSurface,
        disabledForegroundColor: scheme.onSurfaceVariant.withValues(
          alpha: 0.34,
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      modalBackgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      showDragHandle: true,
      dragHandleColor: scheme.outlineVariant,
      dragHandleSize: const Size(36, 4),
      modalBarrierColor: scheme.scrim.withValues(alpha: 0.32),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shape: rounded20,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onInverseSurface,
      ),
      actionTextColor: scheme.inversePrimary,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      insetPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shadowColor: scheme.shadow.withValues(alpha: 0.18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      textStyle: textTheme.bodyMedium,
      labelTextStyle: WidgetStatePropertyAll<TextStyle?>(textTheme.bodySmall),
      menuPadding: const EdgeInsets.symmetric(vertical: 6),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 4,
      activeTrackColor: scheme.primary,
      inactiveTrackColor: scheme.primaryContainer,
      thumbColor: scheme.primary,
      overlayColor: scheme.primary.withValues(alpha: 0.12),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
      tickMarkShape: SliderTickMarkShape.noTickMark,
      valueIndicatorColor: scheme.inverseSurface,
      valueIndicatorTextStyle: textTheme.labelSmall?.copyWith(
        color: scheme.onInverseSurface,
      ),
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 450),
      showDuration: const Duration(seconds: 4),
      exitDuration: const Duration(milliseconds: 120),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.inverseSurface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: textTheme.labelSmall?.copyWith(
        color: scheme.onInverseSurface,
        fontWeight: FontWeight.w500,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.surfaceContainerHigh,
      circularTrackColor: scheme.surfaceContainerHigh,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: scheme.onSurfaceVariant,
      textColor: scheme.onSurface,
      shape: rounded16,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    ),
  );
}

TextTheme _buildTextTheme(TextTheme base) {
  TextStyle? shape(
    TextStyle? style, {
    required double size,
    required FontWeight weight,
    required double height,
    double spacing = 0,
  }) {
    return style?.copyWith(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: spacing,
    );
  }

  return base.copyWith(
    displaySmall: shape(
      base.displaySmall,
      size: 38,
      weight: FontWeight.w700,
      height: 1.12,
      spacing: -0.8,
    ),
    headlineMedium: shape(
      base.headlineMedium,
      size: 30,
      weight: FontWeight.w700,
      height: 1.16,
      spacing: -0.45,
    ),
    headlineSmall: shape(
      base.headlineSmall,
      size: 24,
      weight: FontWeight.w700,
      height: 1.22,
      spacing: -0.25,
    ),
    titleLarge: shape(
      base.titleLarge,
      size: 21,
      weight: FontWeight.w700,
      height: 1.26,
      spacing: -0.15,
    ),
    titleMedium: shape(
      base.titleMedium,
      size: 17,
      weight: FontWeight.w600,
      height: 1.32,
    ),
    titleSmall: shape(
      base.titleSmall,
      size: 14.5,
      weight: FontWeight.w600,
      height: 1.3,
    ),
    bodyLarge: shape(
      base.bodyLarge,
      size: 16,
      weight: FontWeight.w400,
      height: 1.55,
    ),
    bodyMedium: shape(
      base.bodyMedium,
      size: 14.5,
      weight: FontWeight.w400,
      height: 1.5,
    ),
    bodySmall: shape(
      base.bodySmall,
      size: 12.5,
      weight: FontWeight.w400,
      height: 1.45,
    ),
    labelLarge: shape(
      base.labelLarge,
      size: 14,
      weight: FontWeight.w600,
      height: 1.25,
      spacing: 0.1,
    ),
    labelMedium:
        shape(
          base.labelMedium,
          size: 12.5,
          weight: FontWeight.w500,
          height: 1.3,
          spacing: 0.2,
        )?.copyWith(
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        ),
    labelSmall:
        shape(
          base.labelSmall,
          size: 11.5,
          weight: FontWeight.w500,
          height: 1.35,
          spacing: 0.25,
        )?.copyWith(
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        ),
  );
}
