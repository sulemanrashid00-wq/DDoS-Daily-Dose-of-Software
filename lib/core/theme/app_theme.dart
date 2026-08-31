import 'package:flutter/material.dart';
import 'theme_provider.dart';

class AppColors {
  // Backgrounds
  static const Color background = Color(0xFF0B0D13); // Deep Obsidian/OLED Black
  static const Color canvas = Color(0xFF121622); // Dark Slate Canvas
  static const Color glass = Color(0x801A202C); // Glass Surface with opacity
  static const Color glassOpaque = Color(0xFF1A202C);
  
  // Legacy mappings to prevent breaks
  static const Color cardBackground = Color(0xFF121622); 
  static const Color accentPeach = Color(0x33FF6B00); // semi-transparent neon amber
  static const Color primaryOrangeDark = Color(0xFFC45200); // slightly darker neon amber
  static const Color primaryOrange = Color(0xFFFF6B00); 

  // Brand Accents
  static const Color neonAmber = Color(0xFFFF6B00); // Glowing Neon Amber/Flame Orange
  static const Color neonGold = Color(0xFFFFA133); // Glowing Gold
  static const Color electricCyan = Color(0xFF00F0FF); // Electric Cyan
  static const Color cyberViolet = Color(0xFF8A2BE2); // Cyber Violet
  
  // Base Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA0AEC0);
  static const Color divider = Color(0x33FFFFFF);
  static const Color success = Color(0xFF00E676);
  static const Color error = Color(0xFFFF3D00);

  // ── FROST LIGHT PALETTE (readable counterparts for dark-theme tokens) ────
  // Use with the `_isLight ? lightX : darkX` pattern in themed widgets.
  static const Color lightBackground = Color(0xFFF1F5F9);
  static const Color lightCard = Colors.white;
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightAccent = Color(0xFFEA580C);
  static const Color lightAccentBright = Color(0xFFF97316);
  static const Color lightAccent2 = Color(0xFF0284C7);
  static const Color lightDivider = Color(0xFFE2E8F0);

  /// Darkened dark-theme accents so they stay readable on white surfaces.
  static const Color darkAccentOnLight = Color(0xFFC2410C);
  static const Color darkCyanOnLight = Color(0xFF0369A1);

  /// Returns [accent] unchanged on dark themes, or a darkened variant that
  /// keeps neon accents readable on light surfaces (Frost Light).
  static Color readableAccent(BuildContext context, Color accent) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    if (!isLight) {
      return accent;
    }
    final HSLColor hsl = HSLColor.fromColor(accent);
    return hsl
        .withLightness((hsl.lightness * 0.62).clamp(0.0, 0.42))
        .toColor();
  }

  /// Muted secondary text that adapts to the active theme.
  static Color secondaryTextOf(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall?.color ??
      Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65);

  /// Card surface that adapts to the active theme.
  static Color cardOf(BuildContext context) => Theme.of(context).cardColor;
}

class AppGradients {
  static const LinearGradient brandGradient = LinearGradient(
    colors: [AppColors.neonAmber, AppColors.neonGold],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient cyanViolet = LinearGradient(
    colors: [AppColors.electricCyan, AppColors.cyberViolet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x33FFFFFF), Color(0x0AFFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTextStyles {
  // NOTE: colors are intentionally omitted so every style inherits the
  // ambient (theme-driven) DefaultTextStyle color — text can never become
  // invisible when switching between Obsidian Dark / Warm Slate / Frost Light.
  static const TextStyle heading1 = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.15,
  );
  static const TextStyle heading2 = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
  static const TextStyle heading3 = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );
  static const TextStyle body = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );
  static const TextStyle bodyStrong = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );
  static const TextStyle caption = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.35,
  );
  static const TextStyle statNumber = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 24,
    fontWeight: FontWeight.bold,
    height: 1.1,
  );
  static const TextStyle code = TextStyle(
    fontFamily: 'JetBrains Mono',
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );
}

class AppTheme {
  static ThemeData getTheme(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.frostLight:
        return _frostLightTheme();
      case AppThemeMode.warmCyberSlate:
        return _warmCyberSlateTheme();
      case AppThemeMode.obsidianDark:
        return _obsidianDarkTheme();
    }
  }

  /// Hand-rolled text theme builder. `TextTheme.apply` recolors every style
  /// (even ones never declared), so ad-hoc `TextStyle` usages inherit
  /// readable colors in every theme.
  static TextTheme _buildTextTheme({
    required Color display,
    required Color body,
    required Color secondary,
  }) {
    const String outfit = 'Outfit';
    const String jakarta = 'Plus Jakarta Sans';
    return TextTheme(
      displayLarge: TextStyle(fontFamily: outfit, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: display),
      displayMedium: TextStyle(fontFamily: outfit, fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.2, color: display),
      displaySmall: TextStyle(fontFamily: outfit, fontSize: 16, fontWeight: FontWeight.w600, color: display),
      headlineLarge: TextStyle(fontFamily: outfit, fontSize: 24, fontWeight: FontWeight.w800, color: display),
      headlineMedium: TextStyle(fontFamily: outfit, fontSize: 20, fontWeight: FontWeight.w700, color: display),
      headlineSmall: TextStyle(fontFamily: outfit, fontSize: 17, fontWeight: FontWeight.w600, color: display),
      titleLarge: TextStyle(fontFamily: outfit, fontSize: 16, fontWeight: FontWeight.w700, color: display),
      titleMedium: TextStyle(fontFamily: outfit, fontSize: 14, fontWeight: FontWeight.w600, color: display),
      titleSmall: TextStyle(fontFamily: outfit, fontSize: 13, fontWeight: FontWeight.w600, color: display),
      bodyLarge: TextStyle(fontFamily: jakarta, fontSize: 15, height: 1.6, color: body),
      bodyMedium: TextStyle(fontFamily: jakarta, fontSize: 14, height: 1.55, color: body),
      bodySmall: TextStyle(fontFamily: jakarta, fontSize: 12, fontWeight: FontWeight.w500, color: secondary),
      labelLarge: TextStyle(fontFamily: jakarta, fontSize: 14, fontWeight: FontWeight.w700, color: display),
      labelMedium: TextStyle(fontFamily: jakarta, fontSize: 12, fontWeight: FontWeight.w500, color: display),
      labelSmall: TextStyle(fontFamily: jakarta, fontSize: 10.5, letterSpacing: 1, color: secondary),
    );
  }

  static ThemeData _baseTheme({
    required Brightness brightness,
    required Color scaffold,
    required Color card,
    required Color canvas,
    required Color appBar,
    required Color primary,
    required Color onPrimary,
    required Color secondary,
    required Color onSecondary,
    required Color onSurface,
    required Color secondaryText,
    required Color divider,
    required Color errorColor,
    required TextTheme textTheme,
    required Color navBar,
    required Color navActive,
    required Color navInactive,
  }) {
    final double radiusCard = 16.0;
    final double radiusField = 12.0;
    final double radiusBtn = 14.0;
    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: secondary,
      onSecondary: onSecondary,
      error: errorColor,
      onError: Colors.white,
      surface: card,
      onSurface: onSurface,
      surfaceContainerLowest: scaffold,
      surfaceContainerLow: scaffold,
      surfaceContainer: card,
      surfaceContainerHigh: card,
      surfaceContainerHighest: card,
      onSurfaceVariant: secondaryText,
      outline: divider,
      outlineVariant: divider,
      inverseSurface: onSurface,
      onInverseSurface: card,
      primaryContainer: primary.withValues(alpha: 0.16),
      onPrimaryContainer: primary,
      secondaryContainer: secondary.withValues(alpha: 0.16),
      onSecondaryContainer: secondary,
      errorContainer: errorColor.withValues(alpha: 0.16),
      onErrorContainer: errorColor,
      surfaceTint: Colors.transparent,
      scrim: Colors.black,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      primaryColor: primary,
      scaffoldBackgroundColor: scaffold,
      canvasColor: canvas,
      cardColor: card,
      dividerColor: divider,
      hintColor: secondaryText,
      splashColor: primary.withValues(alpha: 0.12),
      highlightColor: primary.withValues(alpha: 0.08),
      iconTheme: IconThemeData(color: onSurface),
      primaryIconTheme: IconThemeData(color: onSurface),
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      fontFamily: 'Plus Jakarta Sans',
      appBarTheme: AppBarTheme(
        backgroundColor: appBar,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: onSurface),
        actionsIconTheme: IconThemeData(color: onSurface),
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black12,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: BorderSide(color: divider),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        hintStyle: TextStyle(color: secondaryText.withValues(alpha: 0.7), fontSize: 14),
        labelStyle: TextStyle(color: secondaryText, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusField),
          borderSide: BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusField),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusField),
          borderSide: BorderSide(color: errorColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusField),
          borderSide: BorderSide(color: errorColor, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          disabledBackgroundColor: primary.withValues(alpha: 0.4),
          disabledForegroundColor: onPrimary.withValues(alpha: 0.7),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusBtn)),
          textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, letterSpacing: 0.3),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusBtn)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusBtn)),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: navBar,
        selectedItemColor: navActive,
        unselectedItemColor: navInactive,
        selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBar,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primary.withValues(alpha: 0.14),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? navActive : navInactive,
          ),
        ),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: onSurface),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: onSurface,
        unselectedLabelColor: secondaryText,
        indicatorColor: primary,
        dividerColor: Colors.transparent,
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: primary.withValues(alpha: 0.14),
        labelStyle: TextStyle(color: onSurface, fontSize: 12, fontWeight: FontWeight.w600),
        secondaryLabelStyle: TextStyle(color: primary, fontSize: 12, fontWeight: FontWeight.w700),
        side: BorderSide(color: divider),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: divider),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        modalBackgroundColor: card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: brightness == Brightness.light ? onSurface : card,
        contentTextStyle: TextStyle(
          color: brightness == Brightness.light ? scaffold : onSurface,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: divider),
        ),
        textStyle: TextStyle(color: onSurface, fontSize: 14),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: divider,
        circularTrackColor: divider.withValues(alpha: 0.3),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? onPrimary : secondaryText,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primary : divider,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primary : Colors.transparent,
        ),
        side: BorderSide(color: secondaryText),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primary : secondaryText,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        inactiveTrackColor: divider,
        thumbColor: primary,
        overlayColor: primary.withValues(alpha: 0.12),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(secondaryText.withValues(alpha: 0.45)),
        radius: const Radius.circular(8),
      ),



      dividerTheme: const DividerThemeData(thickness: 1, space: 1),
    );
  }

  // ── THEME 1: OBSIDIAN DARK (Default VIP Cyberpunk) ───────────────────────
  static ThemeData _obsidianDarkTheme() {
    return _baseTheme(
      brightness: Brightness.dark,
      scaffold: const Color(0xFF0B0D13), // #0B0D13
      card: const Color(0xFF121622), // #121622
      canvas: const Color(0xFF0B0D13),
      appBar: const Color(0xFF0B0D13),
      primary: AppColors.neonAmber, // #FF6B00
      onPrimary: Colors.white,
      secondary: AppColors.electricCyan, // #00F0FF
      onSecondary: Colors.black,
      onSurface: Colors.white, // #FFFFFF
      secondaryText: const Color(0xFF94A3B8), // #94A3B8
      divider: const Color(0xFF1E293B), // #1E293B
      errorColor: AppColors.error,
      textTheme: _buildTextTheme(
        display: Colors.white,
        body: Colors.white,
        secondary: const Color(0xFF94A3B8),
      ),
      navBar: const Color(0xFF0E121B), // #0E121B
      navActive: AppColors.neonAmber,
      navInactive: const Color(0xFF94A3B8),
    );
  }

  // ── THEME 2: WARM CYBER SLATE ─────────────────────────────────────────────
  static ThemeData _warmCyberSlateTheme() {
    return _baseTheme(
      brightness: Brightness.dark,
      scaffold: const Color(0xFF181A20), // #181A20
      card: const Color(0xFF222630), // #222630
      canvas: const Color(0xFF181A20),
      appBar: const Color(0xFF181A20),
      primary: const Color(0xFFFF7700), // Warm Flame
      onPrimary: Colors.white,
      secondary: const Color(0xFFF59E0B), // Amber
      onSecondary: Colors.black,
      onSurface: const Color(0xFFF8FAFC), // #F8FAFC
      secondaryText: const Color(0xFFA0AEC0), // #A0AEC0
      divider: const Color(0xFF2E3440), // #2E3440
      errorColor: AppColors.error,
      textTheme: _buildTextTheme(
        display: const Color(0xFFF8FAFC),
        body: const Color(0xFFF8FAFC),
        secondary: const Color(0xFFA0AEC0),
      ),
      navBar: const Color(0xFF1F232C), // #1F232C
      navActive: const Color(0xFFFF7700),
      navInactive: const Color(0xFFA0AEC0),
    );
  }

  // ── THEME 3: FROST LIGHT (Clean & High Contrast) ──────────────────────────
  static ThemeData _frostLightTheme() {
    return _baseTheme(
      brightness: Brightness.light,
      scaffold: const Color(0xFFF1F5F9), // #F1F5F9 Soft Slate White
      card: Colors.white, // #FFFFFF
      canvas: const Color(0xFFF1F5F9),
      appBar: Colors.white,
      primary: const Color(0xFFEA580C), // Deep Orange
      onPrimary: Colors.white,
      secondary: const Color(0xFF0284C7), // Vivid Cyan
      onSecondary: Colors.white,
      onSurface: const Color(0xFF0F172A), // Deep Slate Black — NEVER INVISIBLE
      secondaryText: const Color(0xFF64748B), // #64748B
      divider: const Color(0xFFE2E8F0), // #E2E8F0
      errorColor: const Color(0xFFBA1A1A),
      textTheme: _buildTextTheme(
        display: const Color(0xFF0F172A),
        body: const Color(0xFF0F172A),
        secondary: const Color(0xFF64748B),
      ),
      navBar: Colors.white,
      navActive: const Color(0xFFEA580C),
      navInactive: const Color(0xFF64748B),
    );
  }
}
