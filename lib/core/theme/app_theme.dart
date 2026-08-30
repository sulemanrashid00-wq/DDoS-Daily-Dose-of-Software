import 'package:flutter/material.dart';

class AppColors {
  // Backgrounds
  static const Color background = Color(0xFF0B0D13); // Deep Obsidian/OLED Black
  static const Color canvas = Color(0xFF121620); // Dark Slate Canvas
  static const Color glass = Color(0x801A202C); // Glass Surface with opacity
  static const Color glassOpaque = Color(0xFF1A202C);
  
  // Legacy mappings to prevent breaks
  static const Color cardBackground = Color(0xFF121620); 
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
  static const TextStyle heading1 = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const TextStyle heading2 = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const TextStyle heading3 = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const TextStyle body = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  static const TextStyle bodyStrong = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const TextStyle caption = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
  static const TextStyle statNumber = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  static const TextStyle code = TextStyle(
    fontFamily: 'JetBrains Mono',
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.electricCyan,
  );
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.neonAmber,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.neonAmber,
        secondary: AppColors.electricCyan,
        surface: AppColors.canvas,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.black,
        onSurface: AppColors.textPrimary,
        onError: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: AppTextStyles.heading2,
      ),
      textTheme: const TextTheme(
        displayLarge: AppTextStyles.heading1,
        displayMedium: AppTextStyles.heading2,
        displaySmall: AppTextStyles.heading3,
        bodyLarge: AppTextStyles.bodyStrong,
        bodyMedium: AppTextStyles.body,
        bodySmall: AppTextStyles.caption,
      ),
      fontFamily: 'Plus Jakarta Sans',
      useMaterial3: true,
      dividerColor: AppColors.divider,
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.neonAmber,
        unselectedItemColor: AppColors.textSecondary,
        elevation: 10,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
