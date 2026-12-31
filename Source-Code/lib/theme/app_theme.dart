import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  // Clean blue-and-white brand palette
  static const Color seed = Color(0xFF1565C0);
  static const Color royalBlue = Color(0xFF0D47A1);
  static const Color oceanBlue = Color(0xFF1E88E5);
  static const Color skyAccent = Color(0xFF0EA5E9);
  static const Color iceSurface = Color(0xFFF4F8FD);
  static const Color iceTint = Color(0xFFEAF2FC);
  static const Color lightBorder = Color(0xFFD8E4F3);
  static const Color navyInk = Color(0xFF0F2442);
  static const Color slateInk = Color(0xFF475D7A);

  // Dark midnight-blue surface palette
  static const Color darkCanvas = Color(0xFF0B1320);
  static const Color darkCard = Color(0xFF121E31);
  static const Color darkNav = Color(0xFF0F1A2B);
  static const Color darkBorder = Color(0xFF22344F);

  // Semantic accents
  static const Color verifiedGreen = Color(0xFF0E8A5F);
  static const Color pinnedAmber = Color(0xFFD97706);
  static const Color emergencyRed = Color(0xFFDC2626);
  static const Color medicalRose = Color(0xFFBE3466);

  static const LinearGradient heroGradientLight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [royalBlue, seed, skyAccent],
  );

  static const LinearGradient heroGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B2A54), Color(0xFF134B8E), Color(0xFF0B6E9E)],
  );

  static const LinearGradient avatarGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [seed, skyAccent],
  );

  static LinearGradient heroGradient(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? heroGradientDark
        : heroGradientLight;
  }

  static List<BoxShadow> softShadow(BuildContext context) {
    if (Theme.of(context).brightness == Brightness.dark) {
      return const <BoxShadow>[
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 14,
          offset: Offset(0, 6),
        ),
      ];
    }
    return const <BoxShadow>[
      BoxShadow(
        color: Color(0x0D0F2442),
        blurRadius: 16,
        offset: Offset(0, 6),
      ),
    ];
  }

  static Color cardBorderColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkBorder
        : lightBorder;
  }

  static TextTheme _buildTextTheme(TextTheme base, Color ink, Color muted) {
    return base.copyWith(
      headlineMedium: base.headlineMedium?.copyWith(
        color: ink,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        color: ink,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
      titleLarge: base.titleLarge?.copyWith(
        color: ink,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
      ),
      titleMedium: base.titleMedium?.copyWith(
        color: ink,
        fontWeight: FontWeight.w700,
      ),
      titleSmall: base.titleSmall?.copyWith(
        color: ink,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: base.bodyLarge?.copyWith(color: ink, height: 1.4),
      bodyMedium: base.bodyMedium?.copyWith(color: ink, height: 1.4),
      bodySmall: base.bodySmall?.copyWith(color: muted, height: 1.35),
      labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      labelSmall: base.labelSmall?.copyWith(color: muted),
    );
  }

  static ThemeData get light {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: seed,
      secondary: skyAccent,
      brightness: Brightness.light,
    );
    final scheme = baseScheme.copyWith(
      primary: seed,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFDBEAFE),
      onPrimaryContainer: royalBlue,
      secondary: oceanBlue,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFE0F2FE),
      onSecondaryContainer: const Color(0xFF0C4A6E),
      surface: Colors.white,
      onSurface: navyInk,
      onSurfaceVariant: slateInk,
      outlineVariant: lightBorder,
      surfaceContainerHighest: iceTint,
    );
    final baseText = ThemeData(brightness: Brightness.light).textTheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: iceSurface,
      textTheme: _buildTextTheme(baseText, navyInk, slateInk),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: navyInk,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
          color: navyInk,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(18)),
          side: BorderSide(color: lightBorder.withValues(alpha: 0.9)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: lightBorder,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: Color(0xFF7B90AB)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: seed, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: emergencyRed),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          side: const BorderSide(color: lightBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: seed,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: const Color(0xFFDBEAFE),
        checkmarkColor: royalBlue,
        labelStyle: const TextStyle(
          color: navyInk,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        secondaryLabelStyle: const TextStyle(
          color: royalBlue,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: const BorderSide(color: lightBorder),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        height: 70,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFFDBEAFE),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: seed, size: 24);
          }
          return const IconThemeData(color: slateInk, size: 23);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: seed,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            );
          }
          return const TextStyle(
            color: slateInk,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          );
        }),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: Colors.white,
        indicatorColor: Color(0xFFDBEAFE),
        selectedIconTheme: IconThemeData(color: seed),
        unselectedIconTheme: IconThemeData(color: slateInk),
        selectedLabelTextStyle: TextStyle(
          color: seed,
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: slateInk,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: seed,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: navyInk,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: seed,
      ),
    );
  }

  static ThemeData get dark {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF3B82F6),
      secondary: const Color(0xFF38BDF8),
      brightness: Brightness.dark,
    );
    final scheme = baseScheme.copyWith(
      primary: const Color(0xFF60A5FA),
      onPrimary: const Color(0xFF062042),
      primaryContainer: const Color(0xFF17365D),
      onPrimaryContainer: const Color(0xFFDBEAFE),
      secondary: const Color(0xFF38BDF8),
      secondaryContainer: const Color(0xFF12344D),
      onSecondaryContainer: const Color(0xFFBAE6FD),
      surface: darkCard,
      onSurface: const Color(0xFFEBF2FC),
      onSurfaceVariant: const Color(0xFF9BB0CC),
      outlineVariant: darkBorder,
      surfaceContainerHighest: const Color(0xFF1B2B44),
    );
    final baseText = ThemeData(brightness: Brightness.dark).textTheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: darkCanvas,
      textTheme: _buildTextTheme(
        baseText,
        const Color(0xFFEBF2FC),
        const Color(0xFF9BB0CC),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        backgroundColor: darkNav,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Color(0xFFEBF2FC),
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
          color: Color(0xFFEBF2FC),
        ),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        color: darkCard,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
          side: BorderSide(color: darkBorder),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: darkBorder,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: darkCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: darkCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkCard,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF60A5FA), width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          side: const BorderSide(color: darkBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkCard,
        selectedColor: const Color(0xFF17365D),
        checkmarkColor: const Color(0xFF93C5FD),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: const BorderSide(color: darkBorder),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        height: 70,
        backgroundColor: darkNav,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFF17365D),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Color(0xFF60A5FA), size: 24);
          }
          return const IconThemeData(color: Color(0xFF9BB0CC), size: 23);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: Color(0xFF60A5FA),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            );
          }
          return const TextStyle(
            color: Color(0xFF9BB0CC),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          );
        }),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: darkNav,
        indicatorColor: Color(0xFF17365D),
        selectedIconTheme: IconThemeData(color: Color(0xFF60A5FA)),
        unselectedIconTheme: IconThemeData(color: Color(0xFF9BB0CC)),
        selectedLabelTextStyle: TextStyle(
          color: Color(0xFF60A5FA),
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: Color(0xFF9BB0CC),
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1E3A5F),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: Color(0xFF60A5FA),
      ),
    );
  }
}
