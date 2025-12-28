import '../models/stock.dart';
import '../models/rs_filter.dart';

/// Service for filtering and searching stocks
///
/// Provides static methods for applying filters and searching stocks.
/// All filtering is done client-side for flexibility and performance.
class FilterService {
  // Prevent instantiation
  FilterService._();

  // ==================== Main Filter Method ====================

  /// Apply filter to a list of stocks
  ///
  /// Takes a list of stocks and an RSFilter, returns filtered list.
  /// All filter conditions are applied using AND logic.
  static List<Stock> applyFilter(List<Stock> stocks, RSFilter filter) {
    var filtered = stocks;

    // 1. Filter by ETF exclusion
    if (filter.excludeEtf) {
      filtered = filtered.where((stock) => !stock.isEtf).toList();
    }

    // 2. Filter by SPAC exclusion
    if (filter.excludeSpac) {
      filtered = filtered.where((stock) => !stock.isSpac).toList();
    }

    // 3. Filter by extreme volatility exclusion
    if (filter.excludeExtremeVolatility) {
      filtered =
          filtered.where((stock) => !stock.hasExtremeVolatility).toList();
    }

    // 4. Filter by RS score range
    filtered = filtered.where((stock) {
      return stock.rsScore >= filter.minRsScore &&
          stock.rsScore <= filter.maxRsScore;
    }).toList();

    // 5. Filter by market cap range
    if (filter.minMarketCap != null) {
      filtered = filtered.where((stock) {
        return stock.marketCap >= filter.minMarketCap!;
      }).toList();
    }

    if (filter.maxMarketCap != null) {
      filtered = filtered.where((stock) {
        return stock.marketCap <= filter.maxMarketCap!;
      }).toList();
    }

    // 6. Filter by sector
    if (filter.sector != null && filter.sector!.isNotEmpty) {
      filtered = filtered.where((stock) {
        return stock.sector == filter.sector;
      }).toList();
    }

    // 7. Filter by volume surge
    if (filter.minVolumeSurge != null) {
      filtered = filtered.where((stock) {
        return stock.volumeSurge >= filter.minVolumeSurge!;
      }).toList();
    }

    // 8. Filter by minimum positive quarters
    if (filter.minPositiveQuarters != null) {
      filtered = filtered.where((stock) {
        return stock.positiveQuarters >= filter.minPositiveQuarters!;
      }).toList();
    }

    // 9. Filter by recent momentum (Q4 > 0)
    if (filter.onlyRecentMomentum) {
      filtered = filtered.where((stock) => stock.recentMomentum).toList();
    }

    // 10. Filter by selected markets
    if (filter.selectedMarkets.isNotEmpty) {
      filtered = filtered.where((stock) {
        return filter.selectedMarkets.contains(stock.market);
      }).toList();
    }

    return filtered;
  }

  // ==================== Search Methods ====================

  /// Search stocks by name or ticker
  ///
  /// Searches in Korean name and ticker code.
  /// Case-insensitive for both ticker and name.
  static List<Stock> searchStocks(List<Stock> stocks, String query) {
    if (query.isEmpty) {
      return stocks;
    }

    final lowercaseQuery = query.toLowerCase().trim();

    return stocks.where((stock) {
      // Search by ticker (case-insensitive)
      final tickerMatch = stock.ticker.toLowerCase().contains(lowercaseQuery);

      // Search by name (case-insensitive)
      final nameMatch = stock.name.toLowerCase().contains(lowercaseQuery);

      return tickerMatch || nameMatch;
    }).toList();
  }

  /// Search stocks by name only (case-insensitive)
  static List<Stock> searchByName(List<Stock> stocks, String query) {
    if (query.isEmpty) {
      return stocks;
    }

    final lowercaseQuery = query.toLowerCase().trim();

    return stocks.where((stock) {
      return stock.name.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  /// Search stocks by ticker only
  static List<Stock> searchByTicker(List<Stock> stocks, String query) {
    if (query.isEmpty) {
      return stocks;
    }

    final lowercaseQuery = query.toLowerCase().trim();

    return stocks.where((stock) {
      return stock.ticker.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  // ==================== Sorting Methods ====================

  /// Sort stocks by RS score (descending)
  static List<Stock> sortByRsScore(List<Stock> stocks,
      {bool descending = true}) {
    final sorted = List<Stock>.from(stocks);
    sorted.sort((a, b) {
      return descending
          ? b.rsScore.compareTo(a.rsScore)
          : a.rsScore.compareTo(b.rsScore);
    });
    return sorted;
  }

  /// Sort stocks by rank (ascending)
  static List<Stock> sortByRank(List<Stock> stocks, {bool ascending = true}) {
    final sorted = List<Stock>.from(stocks);
    sorted.sort((a, b) {
      return ascending
          ? a.rank.compareTo(b.rank)
          : b.rank.compareTo(a.rank);
    });
    return sorted;
  }

  /// Sort stocks by Q4 return (descending)
  static List<Stock> sortByQ4Return(List<Stock> stocks,
      {bool descending = true}) {
    final sorted = List<Stock>.from(stocks);
    sorted.sort((a, b) {
      return descending
          ? b.q4Return.compareTo(a.q4Return)
          : a.q4Return.compareTo(b.q4Return);
    });
    return sorted;
  }

  /// Sort stocks by total 12-month return (descending)
  static List<Stock> sortByTotalReturn(List<Stock> stocks,
      {bool descending = true}) {
    final sorted = List<Stock>.from(stocks);
    sorted.sort((a, b) {
      return descending
          ? b.totalReturn12m.compareTo(a.totalReturn12m)
          : a.totalReturn12m.compareTo(b.totalReturn12m);
    });
    return sorted;
  }

  /// Sort stocks by market cap (descending)
  static List<Stock> sortByMarketCap(List<Stock> stocks,
      {bool descending = true}) {
    final sorted = List<Stock>.from(stocks);
    sorted.sort((a, b) {
      return descending
          ? b.marketCap.compareTo(a.marketCap)
          : a.marketCap.compareTo(b.marketCap);
    });
    return sorted;
  }

  /// Sort stocks by name (alphabetically)
  static List<Stock> sortByName(List<Stock> stocks, {bool ascending = true}) {
    final sorted = List<Stock>.from(stocks);
    sorted.sort((a, b) {
      return ascending
          ? a.name.compareTo(b.name)
          : b.name.compareTo(a.name);
    });
    return sorted;
  }

  // ==================== Utility Methods ====================

  /// Get unique sectors from stock list
  static List<String> getUniqueSectors(List<Stock> stocks) {
    final sectors = stocks.map((stock) => stock.sector).toSet().toList();
    sectors.sort();
    return sectors;
  }

  /// Get unique markets from stock list
  static List<String> getUniqueMarkets(List<Stock> stocks) {
    final markets = stocks.map((stock) => stock.market).toSet().toList();
    markets.sort();
    return markets;
  }

  /// Get count of stocks by momentum quality
  static Map<String, int> getStockCountByMomentumQuality(List<Stock> stocks) {
    final counts = <String, int>{};

    for (final stock in stocks) {
      final quality = stock.momentumQuality;
      counts[quality] = (counts[quality] ?? 0) + 1;
    }

    return counts;
  }

  /// Get stocks with specific momentum quality
  static List<Stock> getStocksByMomentumQuality(
    List<Stock> stocks,
    String quality,
  ) {
    return stocks
        .where((stock) =>
            stock.momentumQuality.toLowerCase() == quality.toLowerCase())
        .toList();
  }

  // ==================== Statistics Methods ====================

  /// Calculate average RS score for a list of stocks
  static double calculateAverageRsScore(List<Stock> stocks) {
    if (stocks.isEmpty) return 0.0;

    final sum = stocks.fold<int>(0, (sum, stock) => sum + stock.rsScore);
    return sum / stocks.length;
  }

  /// Calculate average market cap for a list of stocks
  static double calculateAverageMarketCap(List<Stock> stocks) {
    if (stocks.isEmpty) return 0.0;

    final sum = stocks.fold<double>(0, (sum, stock) => sum + stock.marketCap);
    return sum / stocks.length;
  }

  /// Get stocks in RS score ranges
  static Map<String, List<Stock>> groupByRsScoreRange(List<Stock> stocks) {
    return {
      '90+': stocks.where((s) => s.rsScore >= 90).toList(),
      '80-89': stocks.where((s) => s.rsScore >= 80 && s.rsScore < 90).toList(),
      '70-79': stocks.where((s) => s.rsScore >= 70 && s.rsScore < 80).toList(),
      '<70': stocks.where((s) => s.rsScore < 70).toList(),
    };
  }

  /// Get top N stocks by RS score
  static List<Stock> getTopStocksByRsScore(List<Stock> stocks, int n) {
    final sorted = sortByRsScore(stocks, descending: true);
    return sorted.take(n).toList();
  }

  /// Get stocks with excellent momentum (4 positive quarters + recent momentum)
  static List<Stock> getExcellentMomentumStocks(List<Stock> stocks) {
    return stocks.where((stock) {
      return stock.positiveQuarters == 4 &&
          stock.recentMomentum &&
          stock.momentumQuality.toLowerCase() == 'excellent';
    }).toList();
  }

  /// Get stocks with volume surge above threshold
  static List<Stock> getVolumeSurgeStocks(List<Stock> stocks,
      {double threshold = 2.0}) {
    return stocks.where((stock) => stock.volumeSurge >= threshold).toList();
  }

  // ==================== Validation Methods ====================

  /// Check if a stock matches the filter
  static bool matchesFilter(Stock stock, RSFilter filter) {
    // ETF check
    if (filter.excludeEtf && stock.isEtf) return false;

    // SPAC check
    if (filter.excludeSpac && stock.isSpac) return false;

    // Extreme volatility check
    if (filter.excludeExtremeVolatility && stock.hasExtremeVolatility) {
      return false;
    }

    // RS score range
    if (stock.rsScore < filter.minRsScore ||
        stock.rsScore > filter.maxRsScore) {
      return false;
    }

    // Market cap range
    if (filter.minMarketCap != null &&
        stock.marketCap < filter.minMarketCap!) {
      return false;
    }
    if (filter.maxMarketCap != null &&
        stock.marketCap > filter.maxMarketCap!) {
      return false;
    }

    // Sector
    if (filter.sector != null &&
        filter.sector!.isNotEmpty &&
        stock.sector != filter.sector) {
      return false;
    }

    // Volume surge
    if (filter.minVolumeSurge != null &&
        stock.volumeSurge < filter.minVolumeSurge!) {
      return false;
    }

    // Positive quarters
    if (filter.minPositiveQuarters != null &&
        stock.positiveQuarters < filter.minPositiveQuarters!) {
      return false;
    }

    // Recent momentum
    if (filter.onlyRecentMomentum && !stock.recentMomentum) {
      return false;
    }

    // Market selection
    if (filter.selectedMarkets.isNotEmpty &&
        !filter.selectedMarkets.contains(stock.market)) {
      return false;
    }

    return true;
  }

  /// Get filter statistics
  static Map<String, dynamic> getFilterStatistics(
    List<Stock> originalStocks,
    List<Stock> filteredStocks,
  ) {
    return {
      'originalCount': originalStocks.length,
      'filteredCount': filteredStocks.length,
      'filteredPercentage': originalStocks.isEmpty
          ? 0.0
          : (filteredStocks.length / originalStocks.length) * 100,
      'averageRsScore': calculateAverageRsScore(filteredStocks),
      'topRsScore':
          filteredStocks.isEmpty ? 0 : filteredStocks.first.rsScore,
    };
  }
}
