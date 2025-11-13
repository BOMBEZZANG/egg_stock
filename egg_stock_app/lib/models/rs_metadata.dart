import 'package:freezed_annotation/freezed_annotation.dart';

part 'rs_metadata.freezed.dart';
part 'rs_metadata.g.dart';

/// Metadata model for RS stock data
///
/// Contains aggregate statistics about the stock data set,
/// useful for displaying summary information and data freshness.
@freezed
class RSMetadata with _$RSMetadata {
  const factory RSMetadata({
    /// Last update timestamp (ISO 8601 format)
    required String updatedAt,

    /// Total number of stocks in the database
    required int totalCount,

    /// Number of stocks with RS score >= 90
    required int rs90Plus,

    /// Number of stocks with RS score >= 80
    required int rs80Plus,

    /// Number of stocks with RS score >= 70
    required int rs70Plus,

    /// Number of stocks with RS >= 90 and healthy momentum
    /// (Healthy = recent momentum + good quality)
    required int healthyRs90,

    /// Number of ETFs/ETNs in the database
    required int etfCount,

    /// Number of SPACs in the database
    required int spacCount,

    /// Number of stocks with 2x+ volume surge
    required int volumeSurge2x,

    /// Number of KOSPI stocks
    required int kospiCount,

    /// Number of KOSDAQ stocks
    required int kosdaqCount,

    /// Number of stocks with market cap data
    required int hasMarketCap,
  }) = _RSMetadata;

  /// Creates a RSMetadata instance from JSON data
  factory RSMetadata.fromJson(Map<String, dynamic> json) =>
      _$RSMetadataFromJson(json);
}
