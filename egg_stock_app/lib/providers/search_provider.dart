import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/stock.dart';
import '../services/filter_service.dart';
import 'stock_provider.dart';

// ==================== Search Query Provider ====================

/// Current search query provider
///
/// Holds the current search text input by the user.
final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

/// Notifier for managing search query
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() {
    return '';
  }

  /// Update search query
  void updateQuery(String query) {
    state = query;
  }

  /// Clear search query
  void clear() {
    state = '';
  }
}

// ==================== Search Results Provider ====================

/// Provider for search results
///
/// Automatically searches when searchQuery or allStocks changes.
/// Returns stocks that match the search query.
final searchResultsProvider = Provider<AsyncValue<List<Stock>>>((ref) {
  final allStocksAsync = ref.watch(allStocksProvider);
  final searchQuery = ref.watch(searchQueryProvider);

  // If query is empty, return empty list
  if (searchQuery.trim().isEmpty) {
    return const AsyncValue.data([]);
  }

  // Apply search filter to all stocks
  return allStocksAsync.when(
    data: (stocks) {
      final results = FilterService.searchStocks(stocks, searchQuery);
      return AsyncValue.data(results);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

// ==================== Search by Name Provider ====================

/// Provider for searching stocks by name only
final searchByNameResultsProvider = Provider<AsyncValue<List<Stock>>>((ref) {
  final allStocksAsync = ref.watch(allStocksProvider);
  final searchQuery = ref.watch(searchQueryProvider);

  if (searchQuery.trim().isEmpty) {
    return const AsyncValue.data([]);
  }

  return allStocksAsync.when(
    data: (stocks) {
      final results = FilterService.searchByName(stocks, searchQuery);
      return AsyncValue.data(results);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

// ==================== Search by Ticker Provider ====================

/// Provider for searching stocks by ticker only
final searchByTickerResultsProvider =
    Provider<AsyncValue<List<Stock>>>((ref) {
  final allStocksAsync = ref.watch(allStocksProvider);
  final searchQuery = ref.watch(searchQueryProvider);

  if (searchQuery.trim().isEmpty) {
    return const AsyncValue.data([]);
  }

  return allStocksAsync.when(
    data: (stocks) {
      final results = FilterService.searchByTicker(stocks, searchQuery);
      return AsyncValue.data(results);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

// ==================== Recent Searches Provider ====================

/// Provider for recent search history
///
/// Keeps track of the last 10 searches.
final recentSearchesProvider =
    NotifierProvider<RecentSearchesNotifier, List<String>>(
  RecentSearchesNotifier.new,
);

/// Notifier for managing recent searches
class RecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    return [];
  }

  /// Add a search query to recent searches
  void addSearch(String query) {
    if (query.trim().isEmpty) return;

    final trimmedQuery = query.trim();

    // Remove if already exists (to move to front)
    var searches = state.where((q) => q != trimmedQuery).toList();

    // Add to front
    searches = [trimmedQuery, ...searches];

    // Keep only last 10
    if (searches.length > 10) {
      searches = searches.sublist(0, 10);
    }

    state = searches;
  }

  /// Clear all recent searches
  void clearAll() {
    state = [];
  }

  /// Remove a specific search from history
  void removeSearch(String query) {
    state = state.where((q) => q != query).toList();
  }
}

// ==================== Search Statistics Provider ====================

/// Provider for search result count
final searchResultCountProvider = Provider<int>((ref) {
  final searchResultsAsync = ref.watch(searchResultsProvider);

  return searchResultsAsync.when(
    data: (results) => results.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

/// Provider to check if search is active
final isSearchActiveProvider = Provider<bool>((ref) {
  final searchQuery = ref.watch(searchQueryProvider);
  return searchQuery.trim().isNotEmpty;
});

// ==================== Helper Methods Provider ====================

/// Provider for search helper methods
final searchHelpersProvider = Provider<SearchHelpers>((ref) {
  return SearchHelpers(ref);
});

/// Helper class for search operations
class SearchHelpers {
  final Ref ref;

  SearchHelpers(this.ref);

  /// Update search query
  void updateQuery(String query) {
    ref.read(searchQueryProvider.notifier).updateQuery(query);
  }

  /// Clear search query
  void clearQuery() {
    ref.read(searchQueryProvider.notifier).clear();
  }

  /// Add current query to recent searches
  void saveCurrentSearch() {
    final query = ref.read(searchQueryProvider);
    if (query.trim().isNotEmpty) {
      ref.read(recentSearchesProvider.notifier).addSearch(query);
    }
  }

  /// Search and save to history
  void searchAndSave(String query) {
    updateQuery(query);
    if (query.trim().isNotEmpty) {
      ref.read(recentSearchesProvider.notifier).addSearch(query);
    }
  }
}
