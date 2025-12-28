import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/stock.dart';
import '../models/rs_metadata.dart';
import '../models/rs_filter.dart';
import '../models/rs_history_point.dart';
import '../services/firebase_service.dart';
import '../services/filter_service.dart';

// ==================== Service Provider ====================

/// Firebase service provider
final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

// ==================== Data Providers ====================

/// Provider for all stocks from Firestore
///
/// Fetches all stocks once and caches them.
/// Use ref.refresh(allStocksProvider) to force refresh.
final allStocksProvider = FutureProvider<List<Stock>>((ref) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return firebaseService.fetchAllStocks();
});

/// Provider for metadata (aggregate statistics)
final metadataProvider = FutureProvider<RSMetadata>((ref) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return firebaseService.fetchMetadata();
});

// ==================== Filter Provider ====================

/// Current filter state provider
///
/// Manages the current filter settings.
/// Defaults to RSFilter.defaultFilter() (RS 70+, exclude ETF/SPAC)
final currentFilterProvider = NotifierProvider<CurrentFilterNotifier, RSFilter>(
  CurrentFilterNotifier.new,
);

/// Notifier for managing current filter state
class CurrentFilterNotifier extends Notifier<RSFilter> {
  @override
  RSFilter build() {
    return RSFilter.defaultFilter();
  }

  /// Update the filter
  void updateFilter(RSFilter filter) {
    state = filter;
  }

  /// Reset to default filter
  void reset() {
    state = RSFilter.defaultFilter();
  }
}

// ==================== Filtered Stocks Provider ====================

/// Provider for filtered stocks
///
/// Automatically recomputes when allStocks or currentFilter changes.
/// Returns stocks that match the current filter criteria.
final filteredStocksProvider = Provider<AsyncValue<List<Stock>>>((ref) {
  // Watch both all stocks and current filter
  final allStocksAsync = ref.watch(allStocksProvider);
  final currentFilter = ref.watch(currentFilterProvider);

  // Apply filter to stocks
  return allStocksAsync.when(
    data: (stocks) {
      final filtered = FilterService.applyFilter(stocks, currentFilter);
      return AsyncValue.data(filtered);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

// ==================== Sorted Stocks Provider ====================

/// Provider for filtered stocks sorted by RS score (descending)
final sortedFilteredStocksProvider =
    Provider<AsyncValue<List<Stock>>>((ref) {
  final filteredAsync = ref.watch(filteredStocksProvider);

  return filteredAsync.when(
    data: (stocks) {
      // Already sorted by RS score from Firestore, but apply again after filtering
      final sorted = FilterService.sortByRsScore(stocks, descending: true);
      return AsyncValue.data(sorted);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

// ==================== Quick Filter Providers ====================

/// Provider for high RS stocks (90+)
final highRsStocksProvider = Provider<AsyncValue<List<Stock>>>((ref) {
  final allStocksAsync = ref.watch(allStocksProvider);

  return allStocksAsync.when(
    data: (stocks) {
      final filtered = stocks.where((s) => s.rsScore >= 90).toList();
      return AsyncValue.data(filtered);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

/// Provider for very high RS stocks (95+)
final veryHighRsStocksProvider = Provider<AsyncValue<List<Stock>>>((ref) {
  final allStocksAsync = ref.watch(allStocksProvider);

  return allStocksAsync.when(
    data: (stocks) {
      final filtered = stocks.where((s) => s.rsScore >= 95).toList();
      return AsyncValue.data(filtered);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

// ==================== Statistics Providers ====================

/// Provider for unique sectors
final uniqueSectorsProvider = Provider<List<String>>((ref) {
  final allStocksAsync = ref.watch(allStocksProvider);

  return allStocksAsync.when(
    data: (stocks) => FilterService.getUniqueSectors(stocks),
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Provider for unique markets
final uniqueMarketsProvider = Provider<List<String>>((ref) {
  final allStocksAsync = ref.watch(allStocksProvider);

  return allStocksAsync.when(
    data: (stocks) => FilterService.getUniqueMarkets(stocks),
    loading: () => [],
    error: (_, __) => [],
  );
});

// ==================== Single Stock Provider ====================

/// Provider for fetching a single stock by ticker
///
/// Usage: ref.watch(singleStockProvider('005930'))
final singleStockProvider =
    FutureProvider.family<Stock?, String>((ref, ticker) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return firebaseService.fetchStock(ticker);
});

// ==================== RS History Provider ====================

/// Provider for RS score history (90-day trend)
///
/// Fetches the RS score history for a specific stock to enable trend visualization.
/// Usage: ref.watch(rsHistoryProvider('005930'))
final rsHistoryProvider =
    FutureProvider.family<List<RsHistoryPoint>, String>((ref, ticker) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return firebaseService.fetchRsHistory(ticker);
});

// ==================== Filter Statistics Provider ====================

/// Provider for filter statistics
final filterStatisticsProvider = Provider<Map<String, dynamic>>((ref) {
  final allStocksAsync = ref.watch(allStocksProvider);
  final filteredAsync = ref.watch(filteredStocksProvider);

  return allStocksAsync.when(
    data: (allStocks) {
      return filteredAsync.when(
        data: (filteredStocks) {
          return FilterService.getFilterStatistics(
            allStocks,
            filteredStocks,
          );
        },
        loading: () => {},
        error: (_, __) => {},
      );
    },
    loading: () => {},
    error: (_, __) => {},
  );
});

// ==================== Refresh Provider ====================

/// Helper to refresh all stocks data
///
/// Usage: ref.read(refreshStocksProvider)()
final refreshStocksProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    // Invalidate all stocks provider to trigger refetch
    ref.invalidate(allStocksProvider);
    ref.invalidate(metadataProvider);
  };
});
