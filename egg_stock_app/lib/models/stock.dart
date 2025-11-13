import 'package:freezed_annotation/freezed_annotation.dart';

part 'stock.freezed.dart';
part 'stock.g.dart';

/// Stock model representing a Korean stock with RS score data
///
/// This model contains all necessary information for displaying
/// stock data including price, RS scores, returns, and trading information.
@freezed
class Stock with _$Stock {
  const factory Stock({
    /// Ticker symbol (e.g., "005930" for Samsung Electronics)
    required String ticker,

    /// Korean name of the stock (e.g., "삼성전자")
    required String name,

    /// Market type: KOSPI, KOSDAQ, or KONEX
    required String market,

    /// Sector classification (Korean)
    required String sector,

    /// Industry classification (Korean)
    required String industry,

    // Price Information
    /// Current stock price in KRW
    required double price,

    /// Daily price change rate as percentage
    required double changeRate,

    // RS Score Information
    /// Relative Strength score (1-99 percentile rank)
    required int rsScore,

    /// Overall rank among all stocks
    required int rank,

    /// Percentile position (e.g., 3.2 means top 3.2%)
    required double percentile,

    /// Q1 return (9-12 months ago)
    required double q1Return,

    /// Q2 return (6-9 months ago)
    required double q2Return,

    /// Q3 return (3-6 months ago)
    required double q3Return,

    /// Q4 return (recent 3 months)
    required double q4Return,

    /// Total return over 12 months
    required double totalReturn12m,

    // Company Information
    /// Market capitalization in 억원 (100 million KRW)
    required double marketCap,

    /// Whether this is an ETF/ETN
    required bool isEtf,

    /// Whether this is a SPAC
    required bool isSpac,

    // Trading Information
    /// Current trading volume
    required int currentVolume,

    /// Average volume (20-day)
    required int avgVolume,

    /// Volume surge multiplier (e.g., 1.22 = 122% of average)
    required double volumeSurge,

    /// Average trading value in 억원
    required double avgTradingValue,

    // Momentum Quality Indicators
    /// Number of positive quarters (0-4)
    required int positiveQuarters,

    /// Whether Q4 (recent quarter) has positive momentum
    required bool recentMomentum,

    /// Momentum quality: "excellent", "good", "fair", "poor"
    required String momentumQuality,

    /// Flag for stocks with extreme volatility (>500% return)
    required bool hasExtremeVolatility,

    // Metadata
    /// Number of trading days with available data
    required int dataDays,

    /// Last update date (YYYY-MM-DD format)
    required String updatedAt,
  }) = _Stock;

  /// Creates a Stock instance from JSON data
  factory Stock.fromJson(Map<String, dynamic> json) {
    // Helper to safely convert to double
    double toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    // Helper to safely convert to int
    int toInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    // Helper to safely get string
    String toStr(dynamic value) {
      if (value == null) return '';
      return value.toString();
    }

    // Helper to safely get bool
    bool toBool(dynamic value) {
      if (value == null) return false;
      if (value is bool) return value;
      return false;
    }

    return Stock(
      ticker: toStr(json['ticker']),
      name: toStr(json['name']),
      market: toStr(json['market']),
      sector: toStr(json['sector']),
      industry: toStr(json['industry']),
      price: toDouble(json['price']),
      changeRate: toDouble(json['change_rate']),
      rsScore: toInt(json['rs_score']),
      rank: toInt(json['rank']),
      percentile: toDouble(json['percentile']),
      q1Return: toDouble(json['q1_return']),
      q2Return: toDouble(json['q2_return']),
      q3Return: toDouble(json['q3_return']),
      q4Return: toDouble(json['q4_return']),
      totalReturn12m: toDouble(json['total_return_12m']),
      marketCap: toDouble(json['market_cap']),
      isEtf: toBool(json['is_etf']),
      isSpac: toBool(json['is_spac']),
      currentVolume: toInt(json['current_volume']),
      avgVolume: toInt(json['avg_volume']),
      volumeSurge: toDouble(json['volume_surge']),
      avgTradingValue: toDouble(json['avg_trading_value']),
      positiveQuarters: toInt(json['positive_quarters']),
      recentMomentum: toBool(json['recent_momentum']),
      momentumQuality: toStr(json['momentum_quality']),
      hasExtremeVolatility: toBool(json['has_extreme_volatility']),
      dataDays: toInt(json['data_days']),
      updatedAt: toStr(json['updated_at']),
    );
  }
}
