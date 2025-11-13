import 'package:flutter/material.dart';

/// Application-wide constants
///
/// This file contains all constant values used throughout the application,
/// including colors, strings, dimensions, and configuration values.
class AppConstants {
  // Prevent instantiation
  AppConstants._();

  // ==================== App Info ====================
  static const String appName = 'EGG Stock';
  static const String appVersion = '1.0.0';
  static const String bundleId = 'com.eggsoft.eggstock';

  // ==================== Colors ====================
  // Professional, trustworthy color scheme for financial applications

  /// Primary brand color - Professional navy blue
  static const Color primaryColor = Color(0xFF1A365D); // Deep navy
  static const Color primaryColorLight = Color(0xFF2D4A70); // Lighter navy
  static const Color accentColor = Color(0xFF0F4C81); // Rich blue

  /// RS Score colors - More subdued and professional
  /// Following the spec: 90+: Green, 80-89: Blue, 70-79: Gray
  static const Color rsScoreExcellent = Color(0xFF16A34A); // 90-99: Professional green
  static const Color rsScoreGood = Color(0xFF0F4C81); // 80-89: Professional blue
  static const Color rsScoreFair = Color(0xFF64748B); // 70-79: Slate gray
  static const Color rsScorePoor = Color(0xFF94A3B8); // Below 70: Light slate

  /// Korean stock market convention colors - More refined
  /// RED = Positive (price increase)
  /// BLUE = Negative (price decrease)
  static const Color pricePositive = Color(0xFFDC2626); // Refined red
  static const Color priceNegative = Color(0xFF2563EB); // Refined blue
  static const Color priceNeutral = Color(0xFF6B7280); // Neutral gray

  /// Momentum quality colors - Professional palette
  static const Color momentumExcellent = Color(0xFF16A34A); // Deep green
  static const Color momentumGood = Color(0xFF65A30D); // Olive green
  static const Color momentumFair = Color(0xFFEA580C); // Refined orange
  static const Color momentumPoor = Color(0xFF64748B); // Slate

  /// Market badge colors - More muted
  static const Color marketKOSPI = Color(0xFF0F4C81); // Professional blue
  static const Color marketKOSDAQ = Color(0xFF7C3AED); // Refined purple
  static const Color marketKONEX = Color(0xFF059669); // Teal

  /// General UI colors - Clean and professional
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color backgroundColor = Color(0xFFF8FAFC); // Slightly blue-tinted gray
  static const Color dividerColor = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF0F172A); // Deep slate
  static const Color textSecondary = Color(0xFF475569); // Medium slate
  static const Color textHint = Color(0xFF94A3B8); // Light slate

  /// Status colors - Professional and trustworthy
  static const Color warningColor = Color(0xFFD97706); // Amber
  static const Color errorColor = Color(0xFFDC2626); // Red
  static const Color successColor = Color(0xFF16A34A); // Green
  static const Color infoColor = Color(0xFF0F4C81); // Blue

  // ==================== Typography ====================

  /// Font sizes
  static const double fontSizeXLarge = 28.0; // RS Score on detail screen
  static const double fontSizeLarge = 24.0; // RS Score on list
  static const double fontSizeTitle = 18.0; // Stock name
  static const double fontSizeSubtitle = 16.0; // Price
  static const double fontSizeBody = 14.0; // Secondary text
  static const double fontSizeCaption = 12.0; // Small labels

  /// Font weights
  static const FontWeight fontWeightBold = FontWeight.w700;
  static const FontWeight fontWeightSemiBold = FontWeight.w600;
  static const FontWeight fontWeightMedium = FontWeight.w500;
  static const FontWeight fontWeightRegular = FontWeight.w400;

  // ==================== Spacing ====================

  /// Padding and margin values
  static const double paddingXSmall = 4.0;
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 12.0;
  static const double paddingLarge = 16.0;
  static const double paddingXLarge = 24.0;
  static const double paddingXXLarge = 32.0;

  /// List item spacing
  static const double listItemVerticalPadding = 12.0;
  static const double listItemHorizontalPadding = 16.0;

  /// Card spacing - Professional and refined
  static const double cardPadding = 16.0;
  static const double cardMargin = 8.0;
  static const double cardElevation = 0.5; // Very subtle elevation for professional look
  static const double cardBorderRadius = 8.0; // Less rounded for corporate feel

  /// Section spacing
  static const double sectionSpacing = 16.0;

  // ==================== Dimensions ====================

  /// Border radius - More conservative for professional look
  static const double borderRadiusSmall = 4.0;
  static const double borderRadiusMedium = 6.0;
  static const double borderRadiusLarge = 8.0;
  static const double borderRadiusXLarge = 12.0;

  /// Icon sizes
  static const double iconSizeSmall = 16.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;

  /// Badge dimensions
  static const double badgeHeight = 24.0;
  static const double badgePadding = 8.0;

  // ==================== RS Score Ranges ====================

  /// RS score thresholds
  static const int rsScoreExcellentMin = 90;
  static const int rsScoreGoodMin = 80;
  static const int rsScoreFairMin = 70;

  /// Default filter values
  static const int defaultMinRsScore = 70;
  static const int defaultMaxRsScore = 99;

  // ==================== Data Limits ====================

  /// Pagination and limits
  static const int stockListPageSize = 50; // For future pagination
  static const int searchResultsLimit = 100;
  static const int recentSearchesLimit = 10;

  // ==================== Cache Settings ====================

  /// Cache expiry duration (24 hours)
  static const Duration cacheExpiry = Duration(hours: 24);

  // ==================== Firestore Collections ====================

  /// Firestore collection names
  static const String firestoreStocksCollection = 'stocks';
  static const String firestoreMetadataCollection = 'metadata';
  static const String firestoreMetadataDocId = 'rs_scores';

  // ==================== Error Messages ====================

  /// User-friendly error messages (Korean)
  static const String errorNetworkTitle = '네트워크 오류';
  static const String errorNetworkMessage = '인터넷 연결을 확인해주세요.';
  static const String errorDataTitle = '데이터 오류';
  static const String errorDataMessage = '데이터를 불러올 수 없습니다. 다시 시도해주세요.';
  static const String errorUnknownTitle = '오류 발생';
  static const String errorUnknownMessage = '알 수 없는 오류가 발생했습니다.';

  /// Empty state messages (Korean)
  static const String emptySearchResults = '검색 결과가 없습니다.';
  static const String emptyFilterResults = '필터 조건에 맞는 종목이 없습니다.\n필터를 조정해보세요.';
  static const String emptyDataMessage = '데이터를 불러올 수 없습니다.';

  /// Button labels (Korean)
  static const String buttonRetry = '다시 시도';
  static const String buttonApply = '적용';
  static const String buttonReset = '초기화';
  static const String buttonCancel = '취소';
  static const String buttonClose = '닫기';

  // ==================== Screen Titles ====================

  /// Screen titles (Korean)
  static const String titleHome = 'EGG Stock - RS Screener';
  static const String titleSearch = '종목 검색';
  static const String titleDetail = '종목 상세';
  static const String titleFilter = '필터 설정';

  // ==================== Labels ====================

  /// General labels (Korean)
  static const String labelRsScore = 'RS 점수';
  static const String labelRank = '순위';
  static const String labelPercentile = '상위';
  static const String labelPrice = '현재가';
  static const String labelChange = '변동률';
  static const String labelMarketCap = '시가총액';
  static const String labelVolume = '거래량';
  static const String labelSector = '업종';
  static const String labelUpdatedAt = '업데이트';

  /// Momentum labels (Korean)
  static const String momentumExcellentLabel = '우수';
  static const String momentumGoodLabel = '양호';
  static const String momentumFairLabel = '보통';
  static const String momentumPoorLabel = '미흡';

  /// Quarter labels (Korean)
  static const String labelQ1 = 'Q1 (9-12개월)';
  static const String labelQ2 = 'Q2 (6-9개월)';
  static const String labelQ3 = 'Q3 (3-6개월)';
  static const String labelQ4 = 'Q4 (최근 3개월)';
  static const String labelTotal12m = '12개월 누적';

  // ==================== Utility Functions ====================

  /// Get RS score color based on score value
  static Color getRsScoreColor(int rsScore) {
    if (rsScore >= rsScoreExcellentMin) return rsScoreExcellent;
    if (rsScore >= rsScoreGoodMin) return rsScoreGood;
    if (rsScore >= rsScoreFairMin) return rsScoreFair;
    return rsScorePoor;
  }

  /// Get price change color based on change rate
  static Color getPriceChangeColor(double changeRate) {
    if (changeRate > 0) return pricePositive;
    if (changeRate < 0) return priceNegative;
    return priceNeutral;
  }

  /// Get momentum quality color
  static Color getMomentumColor(String quality) {
    switch (quality.toLowerCase()) {
      case 'excellent':
        return momentumExcellent;
      case 'good':
        return momentumGood;
      case 'fair':
        return momentumFair;
      case 'poor':
      default:
        return momentumPoor;
    }
  }

  /// Get momentum quality label in Korean
  static String getMomentumLabel(String quality) {
    switch (quality.toLowerCase()) {
      case 'excellent':
        return momentumExcellentLabel;
      case 'good':
        return momentumGoodLabel;
      case 'fair':
        return momentumFairLabel;
      case 'poor':
      default:
        return momentumPoorLabel;
    }
  }

  /// Get market badge color
  static Color getMarketColor(String market) {
    switch (market.toUpperCase()) {
      case 'KOSPI':
        return marketKOSPI;
      case 'KOSDAQ':
        return marketKOSDAQ;
      case 'KONEX':
        return marketKONEX;
      default:
        return Colors.grey;
    }
  }
}
