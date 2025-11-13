import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../utils/constants.dart';
import '../../providers/search_provider.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';
import '../home/widgets/stock_list_item.dart';
import '../detail/detail_screen.dart';

/// Search screen for finding stocks by name or ticker
///
/// Features:
/// - Real-time search as you type
/// - Search by Korean name or ticker code
/// - Recent searches
/// - Search results with stock list items
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Auto-focus search field when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchResultsAsync = ref.watch(searchResultsProvider);
    final recentSearches = ref.watch(recentSearchesProvider);
    final isSearchActive = ref.watch(isSearchActiveProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.titleSearch),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: EdgeInsets.all(AppConstants.paddingLarge),
            child: _buildSearchField(context),
          ),
        ),
      ),
      body: isSearchActive
          ? _buildSearchResults(searchResultsAsync)
          : _buildRecentSearches(recentSearches),
    );
  }

  // ==================== Search Field ====================

  Widget _buildSearchField(BuildContext context) {
    return TextField(
      controller: _searchController,
      focusNode: _searchFocusNode,
      decoration: InputDecoration(
        hintText: '종목명 또는 종목코드를 입력하세요',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  ref.read(searchQueryProvider.notifier).clear();
                },
              )
            : null,
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: (query) {
        setState(() {}); // Update UI for clear button
        ref.read(searchQueryProvider.notifier).updateQuery(query);
      },
      onSubmitted: (query) {
        if (query.trim().isNotEmpty) {
          ref.read(recentSearchesProvider.notifier).addSearch(query);
        }
      },
    );
  }

  // ==================== Search Results ====================

  Widget _buildSearchResults(AsyncValue searchResultsAsync) {
    return searchResultsAsync.when(
      data: (stocks) {
        if (stocks.isEmpty) {
          final query = ref.read(searchQueryProvider);
          return EmptyState.search(query: query);
        }

        return Column(
          children: [
            // Result count
            Container(
              padding: EdgeInsets.all(AppConstants.paddingLarge),
              alignment: Alignment.centerLeft,
              child: Text(
                '검색 결과: ${stocks.length}개',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppConstants.textSecondary,
                    ),
              ),
            ),

            // Results list
            Expanded(
              child: ListView.builder(
                itemCount: stocks.length,
                itemBuilder: (context, index) {
                  final stock = stocks[index];
                  return StockListItem(
                    stock: stock,
                    onTap: () {
                      // Save to recent searches
                      final query = ref.read(searchQueryProvider);
                      if (query.trim().isNotEmpty) {
                        ref
                            .read(recentSearchesProvider.notifier)
                            .addSearch(query);
                      }

                      // Navigate to detail screen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailScreen(stock: stock),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const LoadingIndicator(message: '검색 중...'),
      error: (error, stack) => Center(
        child: Text('검색 오류: $error'),
      ),
    );
  }

  // ==================== Recent Searches ====================

  Widget _buildRecentSearches(List<String> recentSearches) {
    if (recentSearches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 64,
              color: AppConstants.textHint,
            ),
            SizedBox(height: AppConstants.paddingLarge),
            Text(
              '종목명 또는 종목코드로 검색하세요',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppConstants.textSecondary,
                  ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with clear all button
        Padding(
          padding: EdgeInsets.all(AppConstants.paddingLarge),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '최근 검색',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              TextButton(
                onPressed: () {
                  ref.read(recentSearchesProvider.notifier).clearAll();
                },
                child: const Text('전체 삭제'),
              ),
            ],
          ),
        ),

        // Recent searches list
        Expanded(
          child: ListView.builder(
            itemCount: recentSearches.length,
            itemBuilder: (context, index) {
              final query = recentSearches[index];
              return ListTile(
                leading: const Icon(Icons.history),
                title: Text(query),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    ref
                        .read(recentSearchesProvider.notifier)
                        .removeSearch(query);
                  },
                ),
                onTap: () {
                  _searchController.text = query;
                  ref.read(searchQueryProvider.notifier).updateQuery(query);
                  _searchFocusNode.requestFocus();
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
