import 'package:intl/intl.dart';

/// Utility class for formatting numbers, percentages, currency, and dates
///
/// This class provides static methods for consistent formatting throughout
/// the application, following Korean conventions.
class Formatters {
  // Prevent instantiation
  Formatters._();

  // ==================== Number Formatters ====================

  /// Format number with comma separators (e.g., 1000 -> "1,000")
  static String formatNumber(num value) {
    final formatter = NumberFormat('#,###');
    return formatter.format(value);
  }

  /// Format number with decimal places (e.g., 1234.56 -> "1,234.56")
  static String formatDecimal(num value, {int decimalPlaces = 2}) {
    final formatter = NumberFormat('#,###.${'0' * decimalPlaces}');
    return formatter.format(value);
  }

  /// Format large numbers with K/M/B suffixes
  /// Examples:
  /// - 1,500 -> "1.5K"
  /// - 1,500,000 -> "1.5M"
  /// - 1,500,000,000 -> "1.5B"
  static String formatCompactNumber(num value) {
    if (value >= 1000000000) {
      return '${(value / 1000000000).toStringAsFixed(1)}B';
    } else if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toString();
  }

  // ==================== Korean Won Formatters ====================

  /// Format Korean won with proper units (억원, 만원)
  /// Examples:
  /// - 100,000,000 -> "1억원"
  /// - 50,000,000 -> "5,000만원"
  /// - 607,354 (in 억 units) -> "607,354억원"
  static String formatKoreanWon(num valueInOk, {bool showUnit = true}) {
    final unit = showUnit ? '억원' : '';
    if (valueInOk >= 10000) {
      return '${formatNumber(valueInOk)}$unit';
    } else if (valueInOk >= 1) {
      return '${formatDecimal(valueInOk, decimalPlaces: 0)}$unit';
    } else if (valueInOk > 0) {
      // Less than 1억원, show in 만원
      final valueInMan = (valueInOk * 10000).toInt();
      return '${formatNumber(valueInMan)}만원';
    }
    return '0$unit';
  }

  /// Format price in Korean won
  /// Examples:
  /// - 76200 -> "76,200원"
  /// - 1500000 -> "1,500,000원"
  static String formatPrice(num price) {
    return '${formatNumber(price)}원';
  }

  /// Format trading value in 억원
  /// Example: 5500 -> "5,500억원"
  static String formatTradingValue(num value) {
    return formatKoreanWon(value);
  }

  // ==================== Percentage Formatters ====================

  /// Format percentage with + or - sign and color indication
  /// Examples:
  /// - 1.50 -> "+1.50%"
  /// - -2.30 -> "-2.30%"
  /// - 0.00 -> "0.00%"
  static String formatPercentage(num value, {int decimalPlaces = 2}) {
    final sign = value > 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(decimalPlaces)}%';
  }

  /// Format percentage without sign
  /// Example: 1.50 -> "1.50%"
  static String formatPercentageNoSign(num value, {int decimalPlaces = 2}) {
    return '${value.toStringAsFixed(decimalPlaces)}%';
  }

  /// Format return percentage for quarterly data
  /// Consistent with formatPercentage but with specific styling
  static String formatReturn(num value, {int decimalPlaces = 2}) {
    return formatPercentage(value, decimalPlaces: decimalPlaces);
  }

  // ==================== Volume Formatters ====================

  /// Format trading volume with K/M suffixes
  /// Examples:
  /// - 6360384 -> "6.36M"
  /// - 52000 -> "52K"
  static String formatVolume(num volume) {
    return formatCompactNumber(volume);
  }

  /// Format volume surge multiplier
  /// Examples:
  /// - 1.22 -> "1.22x"
  /// - 2.5 -> "2.50x"
  static String formatVolumeSurge(num surge) {
    return '${surge.toStringAsFixed(2)}x';
  }

  // ==================== Rank & Percentile Formatters ====================

  /// Format rank with total count
  /// Example: rank=85, total=2681 -> "#85 / 2,681"
  static String formatRank(int rank, int total) {
    return '#${formatNumber(rank)} / ${formatNumber(total)}';
  }

  /// Format percentile
  /// Example: 3.2 -> "상위 3.2%"
  static String formatPercentile(num percentile) {
    return '상위 ${percentile.toStringAsFixed(1)}%';
  }

  // ==================== Date Formatters ====================

  /// Format date string from ISO format to Korean format
  /// Examples:
  /// - "2024-11-13" -> "2024년 11월 13일"
  /// - "2024-11-13 15:30:00" -> "2024년 11월 13일 15:30"
  static String formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      if (dateString.contains(':')) {
        // Include time
        return DateFormat('yyyy년 M월 d일 HH:mm').format(date);
      } else {
        // Date only
        return DateFormat('yyyy년 M월 d일').format(date);
      }
    } catch (e) {
      return dateString; // Return original if parsing fails
    }
  }

  /// Format date to short format
  /// Example: "2024-11-13" -> "11/13"
  static String formatDateShort(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('M/d').format(date);
    } catch (e) {
      return dateString;
    }
  }

  /// Format relative time (e.g., "2 hours ago", "1 day ago")
  /// Returns Korean format: "2시간 전", "1일 전"
  static String formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}일 전';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}시간 전';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}분 전';
    } else {
      return '방금 전';
    }
  }

  // ==================== Score & Quality Formatters ====================

  /// Format RS score (no special formatting, just return as string)
  /// Example: 87 -> "87"
  static String formatRsScore(int score) {
    return score.toString();
  }

  /// Format positive quarters display
  /// Example: 3 -> "3/4"
  static String formatPositiveQuarters(int positiveQuarters) {
    return '$positiveQuarters/4';
  }

  // ==================== Validation Helpers ====================

  /// Check if value is valid number
  static bool isValidNumber(dynamic value) {
    if (value == null) return false;
    if (value is num) return !value.isNaN && value.isFinite;
    return false;
  }

  /// Safe format - returns placeholder if value is invalid
  static String safeFormat(
    dynamic value,
    String Function(num) formatter, {
    String placeholder = '-',
  }) {
    if (!isValidNumber(value)) return placeholder;
    return formatter(value as num);
  }

  // ==================== Utility Functions ====================

  /// Parse Korean won string to number
  /// Example: "607,354억원" -> 607354
  static double? parseKoreanWon(String text) {
    try {
      // Remove all non-numeric characters except decimal point
      final numericText = text.replaceAll(RegExp(r'[^\d.]'), '');
      return double.parse(numericText);
    } catch (e) {
      return null;
    }
  }

  /// Parse percentage string to number
  /// Example: "+1.50%" -> 1.50
  static double? parsePercentage(String text) {
    try {
      final numericText = text.replaceAll(RegExp(r'[^\d.-]'), '');
      return double.parse(numericText);
    } catch (e) {
      return null;
    }
  }
}
