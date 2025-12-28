/// A single RS history data point representing the RS score on a specific date
///
/// Used to track RS score trends over time (e.g., 90-day trend visualization)
class RsHistoryPoint {
  /// The date in YYYY-MM-DD format
  final String date;

  /// The RS score on this date (1-99 percentile rank)
  final int rsScore;

  const RsHistoryPoint({
    required this.date,
    required this.rsScore,
  });

  /// Creates an RsHistoryPoint from Firestore document data
  factory RsHistoryPoint.fromJson(Map<String, dynamic> json) {
    // Normalize date format: "2025-11-05 00:00:00" -> "2025-11-05"
    String rawDate = json['date'] as String? ?? '';
    String normalizedDate = rawDate.split(' ')[0].split('T')[0];

    return RsHistoryPoint(
      date: normalizedDate,
      rsScore: (json['rs_score'] as num?)?.toInt() ?? 0,
    );
  }

  /// Converts to JSON (for potential local storage)
  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'rs_score': rsScore,
    };
  }

  @override
  String toString() => 'RsHistoryPoint(date: $date, rsScore: $rsScore)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RsHistoryPoint &&
        other.date == date &&
        other.rsScore == rsScore;
  }

  @override
  int get hashCode => date.hashCode ^ rsScore.hashCode;
}
