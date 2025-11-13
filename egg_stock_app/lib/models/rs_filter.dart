import 'package:freezed_annotation/freezed_annotation.dart';

part 'rs_filter.freezed.dart';
part 'rs_filter.g.dart';

/// Filter model for RS stock screening
///
/// This model contains all filter criteria that can be applied to the stock list.
/// All filters are optional except for default values specified.
@freezed
class RSFilter with _$RSFilter {
  const factory RSFilter({
    /// Exclude ETF/ETN from results (default: true)
    @Default(true) bool excludeEtf,

    /// Exclude SPAC from results (default: true)
    @Default(true) bool excludeSpac,

    /// Exclude stocks with extreme volatility (default: false)
    @Default(false) bool excludeExtremeVolatility,

    /// Minimum market capitalization in 억원 (optional)
    double? minMarketCap,

    /// Maximum market capitalization in 억원 (optional)
    double? maxMarketCap,

    /// Minimum RS score (1-99, default: 70)
    @Default(70) int minRsScore,

    /// Maximum RS score (1-99, default: 99)
    @Default(99) int maxRsScore,

    /// Filter by specific sector (Korean name, optional)
    String? sector,

    /// Minimum volume surge multiplier (optional)
    /// e.g., 2.0 = at least 2x average volume
    double? minVolumeSurge,

    /// Minimum number of positive quarters (0-4, optional)
    int? minPositiveQuarters,

    /// Filter for stocks with recent momentum (Q4 > 0)
    @Default(false) bool onlyRecentMomentum,

    /// Selected markets to include (default: KOSPI and KOSDAQ)
    @Default(['KOSPI', 'KOSDAQ']) List<String> selectedMarkets,
  }) = _RSFilter;

  /// Creates a RSFilter instance from JSON data
  factory RSFilter.fromJson(Map<String, dynamic> json) =>
      _$RSFilterFromJson(json);

  /// Creates a default filter with commonly used settings
  factory RSFilter.defaultFilter() => const RSFilter(
        excludeEtf: true,
        excludeSpac: true,
        minRsScore: 90,
        maxRsScore: 99,
        selectedMarkets: ['KOSPI', 'KOSDAQ'],
      );

  /// Creates a filter for high RS stocks (90+)
  factory RSFilter.highRS() => const RSFilter(
        excludeEtf: true,
        excludeSpac: true,
        minRsScore: 90,
        maxRsScore: 99,
        selectedMarkets: ['KOSPI', 'KOSDAQ'],
      );

  /// Creates a filter for very high RS stocks (95+)
  factory RSFilter.veryHighRS() => const RSFilter(
        excludeEtf: true,
        excludeSpac: true,
        minRsScore: 95,
        maxRsScore: 99,
        selectedMarkets: ['KOSPI', 'KOSDAQ'],
      );
}
