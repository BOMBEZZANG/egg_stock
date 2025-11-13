import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'constants.dart';

/// App theme configuration
///
/// Provides light and dark theme configurations for the entire application.
/// Uses constants from AppConstants for consistent styling.
class AppTheme {
  // Prevent instantiation
  AppTheme._();

  // ==================== Light Theme ====================

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      // Color Scheme - Professional palette
      colorScheme: ColorScheme.light(
        primary: AppConstants.primaryColor,
        secondary: AppConstants.accentColor,
        surface: AppConstants.cardBackground,
        error: AppConstants.errorColor,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppConstants.textPrimary,
        onError: Colors.white,
      ),

      // Scaffold
      scaffoldBackgroundColor: AppConstants.backgroundColor,

      // AppBar - Professional and refined
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: Colors.white,
        foregroundColor: AppConstants.textPrimary,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        shadowColor: AppConstants.dividerColor,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: AppConstants.textPrimary,
          fontSize: 19.0,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(
          color: AppConstants.textPrimary,
          size: AppConstants.iconSizeMedium,
        ),
      ),

      // Card - Professional with subtle border
      cardTheme: CardThemeData(
        elevation: AppConstants.cardElevation,
        margin: EdgeInsets.all(AppConstants.cardMargin),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          side: BorderSide(
            color: AppConstants.dividerColor,
            width: 1.0,
          ),
        ),
        color: AppConstants.cardBackground,
        surfaceTintColor: Colors.transparent,
      ),

      // Text Theme
      textTheme: TextTheme(
        // Display styles (for large RS scores)
        displayLarge: TextStyle(
          fontSize: AppConstants.fontSizeXLarge,
          fontWeight: AppConstants.fontWeightBold,
          color: AppConstants.textPrimary,
        ),
        displayMedium: TextStyle(
          fontSize: AppConstants.fontSizeLarge,
          fontWeight: AppConstants.fontWeightBold,
          color: AppConstants.textPrimary,
        ),

        // Title styles (for stock names, headers)
        titleLarge: TextStyle(
          fontSize: AppConstants.fontSizeTitle,
          fontWeight: AppConstants.fontWeightBold,
          color: AppConstants.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: AppConstants.fontSizeSubtitle,
          fontWeight: AppConstants.fontWeightSemiBold,
          color: AppConstants.textPrimary,
        ),

        // Body styles (for general content)
        bodyLarge: TextStyle(
          fontSize: AppConstants.fontSizeSubtitle,
          fontWeight: AppConstants.fontWeightRegular,
          color: AppConstants.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: AppConstants.fontSizeBody,
          fontWeight: AppConstants.fontWeightRegular,
          color: AppConstants.textSecondary,
        ),

        // Label styles (for small text, captions)
        labelLarge: TextStyle(
          fontSize: AppConstants.fontSizeBody,
          fontWeight: AppConstants.fontWeightMedium,
          color: AppConstants.textPrimary,
        ),
        labelMedium: TextStyle(
          fontSize: AppConstants.fontSizeCaption,
          fontWeight: AppConstants.fontWeightMedium,
          color: AppConstants.textSecondary,
        ),
        labelSmall: TextStyle(
          fontSize: AppConstants.fontSizeCaption,
          fontWeight: AppConstants.fontWeightRegular,
          color: AppConstants.textHint,
        ),
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: AppConstants.dividerColor,
        thickness: 1,
        space: AppConstants.paddingLarge,
      ),

      // Chip - Professional style
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFF1F5F9),
        selectedColor: AppConstants.accentColor,
        disabledColor: const Color(0xFFE2E8F0),
        labelStyle: TextStyle(
          fontSize: AppConstants.fontSizeCaption,
          fontWeight: FontWeight.w500,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: AppConstants.paddingMedium,
          vertical: AppConstants.paddingXSmall,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
          side: BorderSide(
            color: AppConstants.dividerColor,
            width: 1.0,
          ),
        ),
      ),

      // Button - Professional and refined
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(
            horizontal: AppConstants.paddingXLarge,
            vertical: AppConstants.paddingMedium + 2,
          ),
          elevation: 0,
          backgroundColor: AppConstants.primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          ),
          textStyle: TextStyle(
            fontSize: AppConstants.fontSizeBody,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.symmetric(
            horizontal: AppConstants.paddingXLarge,
            vertical: AppConstants.paddingMedium + 2,
          ),
          foregroundColor: AppConstants.primaryColor,
          side: BorderSide(
            color: AppConstants.dividerColor,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          ),
          textStyle: TextStyle(
            fontSize: AppConstants.fontSizeBody,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: EdgeInsets.symmetric(
            horizontal: AppConstants.paddingLarge,
            vertical: AppConstants.paddingMedium,
          ),
          textStyle: TextStyle(
            fontSize: AppConstants.fontSizeBody,
            fontWeight: AppConstants.fontWeightSemiBold,
          ),
        ),
      ),

      // Input Decoration - Professional with borders
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: BorderSide(
            color: AppConstants.dividerColor,
            width: 1.0,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: BorderSide(
            color: AppConstants.dividerColor,
            width: 1.0,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: BorderSide(
            color: AppConstants.accentColor,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: BorderSide(
            color: AppConstants.errorColor,
            width: 1.0,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppConstants.paddingLarge,
          vertical: AppConstants.paddingMedium,
        ),
        hintStyle: TextStyle(
          color: AppConstants.textHint,
          fontSize: AppConstants.fontSizeBody,
        ),
      ),

      // Icon
      iconTheme: IconThemeData(
        color: AppConstants.textSecondary,
        size: AppConstants.iconSizeMedium,
      ),

      // Bottom Sheet
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.borderRadiusXLarge),
          ),
        ),
      ),

      // Slider
      sliderTheme: SliderThemeData(
        activeTrackColor: AppConstants.rsScoreGood,
        inactiveTrackColor: Colors.grey[300],
        thumbColor: AppConstants.rsScoreGood,
        overlayColor: AppConstants.rsScoreGood.withOpacity(0.2),
        valueIndicatorColor: AppConstants.rsScoreGood,
        valueIndicatorTextStyle: TextStyle(
          color: Colors.white,
          fontSize: AppConstants.fontSizeCaption,
        ),
      ),
    );
  }

  // ==================== Dark Theme ====================

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      // Color Scheme
      colorScheme: ColorScheme.dark(
        primary: AppConstants.rsScoreGood,
        secondary: AppConstants.rsScoreExcellent,
        surface: const Color(0xFF1E1E1E),
        error: AppConstants.errorColor,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Colors.white,
        onError: Colors.white,
      ),

      // Scaffold
      scaffoldBackgroundColor: const Color(0xFF121212),

      // AppBar
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: AppConstants.fontSizeTitle,
          fontWeight: AppConstants.fontWeightBold,
        ),
        iconTheme: IconThemeData(
          color: Colors.white,
          size: AppConstants.iconSizeMedium,
        ),
      ),

      // Card
      cardTheme: CardThemeData(
        elevation: AppConstants.cardElevation,
        margin: EdgeInsets.all(AppConstants.cardMargin),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        ),
        color: const Color(0xFF1E1E1E),
      ),

      // Text Theme
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontSize: AppConstants.fontSizeXLarge,
          fontWeight: AppConstants.fontWeightBold,
          color: Colors.white,
        ),
        displayMedium: TextStyle(
          fontSize: AppConstants.fontSizeLarge,
          fontWeight: AppConstants.fontWeightBold,
          color: Colors.white,
        ),
        titleLarge: TextStyle(
          fontSize: AppConstants.fontSizeTitle,
          fontWeight: AppConstants.fontWeightBold,
          color: Colors.white,
        ),
        titleMedium: TextStyle(
          fontSize: AppConstants.fontSizeSubtitle,
          fontWeight: AppConstants.fontWeightSemiBold,
          color: Colors.white,
        ),
        bodyLarge: TextStyle(
          fontSize: AppConstants.fontSizeSubtitle,
          fontWeight: AppConstants.fontWeightRegular,
          color: Colors.white,
        ),
        bodyMedium: TextStyle(
          fontSize: AppConstants.fontSizeBody,
          fontWeight: AppConstants.fontWeightRegular,
          color: Colors.white70,
        ),
        labelLarge: TextStyle(
          fontSize: AppConstants.fontSizeBody,
          fontWeight: AppConstants.fontWeightMedium,
          color: Colors.white,
        ),
        labelMedium: TextStyle(
          fontSize: AppConstants.fontSizeCaption,
          fontWeight: AppConstants.fontWeightMedium,
          color: Colors.white70,
        ),
        labelSmall: TextStyle(
          fontSize: AppConstants.fontSizeCaption,
          fontWeight: AppConstants.fontWeightRegular,
          color: Colors.white54,
        ),
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: Colors.white24,
        thickness: 1,
        space: AppConstants.paddingLarge,
      ),

      // Chip
      chipTheme: ChipThemeData(
        backgroundColor: Colors.grey[800],
        selectedColor: AppConstants.rsScoreGood,
        disabledColor: Colors.grey[700],
        labelStyle: TextStyle(
          fontSize: AppConstants.fontSizeCaption,
          fontWeight: AppConstants.fontWeightMedium,
          color: Colors.white,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: AppConstants.paddingSmall,
          vertical: AppConstants.paddingXSmall,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
      ),

      // Input Decoration
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[900],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: BorderSide(
            color: AppConstants.rsScoreGood,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: BorderSide(
            color: AppConstants.errorColor,
            width: 1,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppConstants.paddingLarge,
          vertical: AppConstants.paddingMedium,
        ),
        hintStyle: TextStyle(
          color: Colors.white54,
          fontSize: AppConstants.fontSizeBody,
        ),
      ),

      // Bottom Sheet
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.borderRadiusXLarge),
          ),
        ),
      ),

      // Slider
      sliderTheme: SliderThemeData(
        activeTrackColor: AppConstants.rsScoreGood,
        inactiveTrackColor: Colors.grey[700],
        thumbColor: AppConstants.rsScoreGood,
        overlayColor: AppConstants.rsScoreGood.withOpacity(0.2),
        valueIndicatorColor: AppConstants.rsScoreGood,
        valueIndicatorTextStyle: TextStyle(
          color: Colors.white,
          fontSize: AppConstants.fontSizeCaption,
        ),
      ),
    );
  }

  // ==================== Utility Methods ====================

  /// Get theme based on brightness
  static ThemeData getTheme(Brightness brightness) {
    return brightness == Brightness.dark ? darkTheme : lightTheme;
  }
}
