import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../utils/constants.dart';
import '../../models/rs_filter.dart';
import '../../providers/stock_provider.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/empty_state.dart';
import '../../services/interstitial_ad_manager.dart';
import '../../services/reward_ad_manager.dart';
import '../search/search_screen.dart';
import '../detail/detail_screen.dart';
import 'widgets/stock_list_item.dart';
import 'widgets/filter_dialog.dart';
import 'widgets/request_dialog.dart';

/// Home screen - Main screen displaying filtered stock list
///
/// Features:
/// - Stock list with filtering
/// - Pull-to-refresh
/// - Navigation to search and detail screens
/// - Filter dialog
/// - Interstitial ads every 5 detail page clicks
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final InterstitialAdManager _adManager = InterstitialAdManager();
  final RewardAdManager _rewardAdManager = RewardAdManager();

  @override
  void initState() {
    super.initState();
    // Preload ads
    _adManager.loadAd();
    _rewardAdManager.loadAd();
  }

  @override
  void dispose() {
    _adManager.dispose();
    _rewardAdManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch filtered stocks
    final filteredStocksAsync = ref.watch(sortedFilteredStocksProvider);
    final metadata = ref.watch(metadataProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.titleHome),
        actions: [
          // Search button
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SearchScreen(),
                ),
              );
            },
            tooltip: '검색',
          ),
          // Filter button
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () async {
              final currentFilter = ref.read(currentFilterProvider);
              final result = await showDialog<RSFilter>(
                context: context,
                builder: (context) => FilterDialog(
                  initialFilter: currentFilter,
                ),
              );

              if (result != null) {
                ref.read(currentFilterProvider.notifier).updateFilter(result);
              }
            },
            tooltip: '필터',
          ),
          // Menu button
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            tooltip: '메뉴',
            onSelected: (value) => _handleMenuSelection(context, value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'request',
                child: Row(
                  children: [
                    Icon(Icons.add_chart, size: 20),
                    SizedBox(width: 12),
                    Text('새로운 지표 요청하기'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'formula',
                child: Row(
                  children: [
                    Icon(Icons.calculate, size: 20),
                    SizedBox(width: 12),
                    Text('RS 지표 적용 공식'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'notice',
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 20),
                    SizedBox(width: 12),
                    Text('이용 주의 사항'),
                  ],
                ),
              ),
            ],
          ),
        ],
        // Show metadata in subtitle when available
        bottom: metadata.when(
          data: (data) => PreferredSize(
            preferredSize: const Size.fromHeight(40),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppConstants.paddingLarge,
                vertical: AppConstants.paddingSmall,
              ),
              alignment: Alignment.centerLeft,
              child: Text(
                '업데이트: ${data.updatedAt} | 전체: ${data.totalCount}개',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppConstants.textSecondary,
                    ),
              ),
            ),
          ),
          loading: () => const PreferredSize(
            preferredSize: Size.fromHeight(0),
            child: SizedBox.shrink(),
          ),
          error: (_, __) => const PreferredSize(
            preferredSize: Size.fromHeight(0),
            child: SizedBox.shrink(),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh data
          ref.invalidate(allStocksProvider);
          ref.invalidate(metadataProvider);
        },
        child: filteredStocksAsync.when(
          data: (stocks) => _buildStockList(context, ref, stocks),
          loading: () => const LoadingIndicator(
            message: '종목 데이터를 불러오는 중...',
          ),
          error: (error, stack) => AppErrorWidget.data(
            onRetry: () {
              ref.invalidate(allStocksProvider);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStockList(
    BuildContext context,
    WidgetRef ref,
    List<dynamic> stocks,
  ) {
    if (stocks.isEmpty) {
      return EmptyState.filter(
        onReset: () {
          // Reset filter to default
          ref.read(currentFilterProvider.notifier).reset();
        },
      );
    }

    return Column(
      children: [
        // Filter chips (quick filters)
        _buildQuickFilters(context, ref),

        // Stock list
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.only(
              top: AppConstants.paddingSmall,
              bottom: AppConstants.paddingXLarge,
            ),
            itemCount: stocks.length,
            itemBuilder: (context, index) {
              final stock = stocks[index];
              return StockListItem(
                stock: stock,
                onTap: () async {
                  // Handle interstitial ad logic with click tracking
                  await _adManager.handleDetailPageClick(() {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailScreen(stock: stock),
                      ),
                    );
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuickFilters(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(currentFilterProvider);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppConstants.paddingLarge,
        vertical: AppConstants.paddingSmall,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // KOSPI Filter
            _buildFilterChip(
              context,
              ref,
              label: 'KOSPI',
              isSelected: currentFilter.selectedMarkets.contains('KOSPI') &&
                  currentFilter.selectedMarkets.length == 1,
              onTap: () {
                final isKospiOnly = currentFilter.selectedMarkets.contains('KOSPI') &&
                    currentFilter.selectedMarkets.length == 1;
                ref.read(currentFilterProvider.notifier).updateFilter(
                      currentFilter.copyWith(
                        selectedMarkets: isKospiOnly
                            ? ['KOSPI', 'KOSDAQ']
                            : ['KOSPI'],
                      ),
                    );
              },
            ),

            SizedBox(width: AppConstants.paddingSmall),

            // KOSDAQ Filter
            _buildFilterChip(
              context,
              ref,
              label: 'KOSDAQ',
              isSelected: currentFilter.selectedMarkets.contains('KOSDAQ') &&
                  currentFilter.selectedMarkets.length == 1,
              onTap: () {
                final isKosdaqOnly = currentFilter.selectedMarkets.contains('KOSDAQ') &&
                    currentFilter.selectedMarkets.length == 1;
                ref.read(currentFilterProvider.notifier).updateFilter(
                      currentFilter.copyWith(
                        selectedMarkets: isKosdaqOnly
                            ? ['KOSPI', 'KOSDAQ']
                            : ['KOSDAQ'],
                      ),
                    );
              },
            ),

            SizedBox(width: AppConstants.paddingSmall),

            // Recent Momentum Filter
            _buildFilterChip(
              context,
              ref,
              label: '최근 모멘텀',
              isSelected: currentFilter.onlyRecentMomentum,
              onTap: () {
                ref.read(currentFilterProvider.notifier).updateFilter(
                      currentFilter.copyWith(
                        onlyRecentMomentum: !currentFilter.onlyRecentMomentum,
                      ),
                    );
              },
            ),

            SizedBox(width: AppConstants.paddingSmall),

            // Reset Filter
            if (currentFilter != RSFilter.defaultFilter())
              TextButton.icon(
                onPressed: () {
                  ref.read(currentFilterProvider.notifier).reset();
                },
                icon: const Icon(Icons.clear, size: 16),
                label: const Text('초기화'),
                style: TextButton.styleFrom(
                  foregroundColor: AppConstants.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppConstants.rsScoreGood,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppConstants.textPrimary,
        fontWeight: isSelected
            ? AppConstants.fontWeightSemiBold
            : AppConstants.fontWeightRegular,
      ),
    );
  }

  // ==================== Menu Handler ====================

  void _handleMenuSelection(BuildContext context, String value) {
    switch (value) {
      case 'request':
        _showRequestDialog(context);
        break;
      case 'formula':
        _showFormulaDialog(context);
        break;
      case 'notice':
        _showNoticeDialog(context);
        break;
    }
  }

  // ==================== Dialog Methods ====================

  void _showRequestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const RequestDialog(),
    );
  }

  void _showFormulaDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.calculate, color: AppConstants.rsScoreGood),
            SizedBox(width: AppConstants.paddingSmall),
            const Text('RS 지표 적용 공식'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'William O\'Neil의 RS(Relative Strength) 공식',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: AppConstants.paddingMedium),
              Container(
                padding: EdgeInsets.all(AppConstants.paddingMedium),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusSmall,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'RS 점수 계산식:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: AppConstants.paddingSmall),
                    const Text(
                      'RS = (Q4 × 0.4) + (Q3 × 0.2) + (Q2 × 0.2) + (Q1 × 0.2)',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppConstants.paddingMedium),
              const Text(
                '분기별 가중치:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: AppConstants.paddingSmall),
              _buildFormulaRow('Q4 (최근 3개월)', '40%', '가장 높은 가중치'),
              _buildFormulaRow('Q3 (3-6개월)', '20%', ''),
              _buildFormulaRow('Q2 (6-9개월)', '20%', ''),
              _buildFormulaRow('Q1 (9-12개월)', '20%', ''),
              SizedBox(height: AppConstants.paddingMedium),
              Container(
                padding: EdgeInsets.all(AppConstants.paddingMedium),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusSmall,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 20, color: Colors.blue[700]),
                    SizedBox(width: AppConstants.paddingSmall),
                    const Expanded(
                      child: Text(
                        '최근 실적에 더 큰 비중을 두어\n현재 모멘텀을 중요시합니다.',
                        style: TextStyle(fontSize: 12, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }

  Widget _buildFormulaRow(String label, String weight, String note) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppConstants.paddingXSmall),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppConstants.rsScoreGood,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: AppConstants.paddingSmall),
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 13)),
          ),
          Text(
            weight,
            style: TextStyle(
              fontWeight: AppConstants.fontWeightBold,
              color: AppConstants.rsScoreGood,
            ),
          ),
          if (note.isNotEmpty) ...[
            SizedBox(width: AppConstants.paddingSmall),
            Text(
              note,
              style: TextStyle(
                fontSize: 11,
                color: AppConstants.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }


  void _showNoticeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info_outline, color: AppConstants.warningColor),
            SizedBox(width: AppConstants.paddingSmall),
            const Text('이용 주의 사항'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(AppConstants.paddingMedium),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusSmall,
                  ),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber,
                      color: AppConstants.warningColor, size: 24),
                    SizedBox(width: AppConstants.paddingSmall),
                    const Expanded(
                      child: Text(
                        '본 앱은 투자 권유가 아닙니다',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppConstants.paddingLarge),
              _buildNoticeItem(
                '1. 정보의 목적',
                'RS 지표는 상대적 강도를 나타내는 참고 지표일 뿐이며,\n'
                '투자 결정의 유일한 근거가 되어서는 안 됩니다.',
              ),
              _buildNoticeItem(
                '2. 투자 책임',
                '모든 투자 결정과 그에 따른 손익은\n'
                '전적으로 투자자 본인의 책임입니다.',
              ),
              _buildNoticeItem(
                '3. 데이터 정확성',
                '데이터는 최선을 다해 제공되지만,\n'
                '오류가 있을 수 있으니 반드시 확인하시기 바랍니다.',
              ),
              _buildNoticeItem(
                '4. 과거 성과',
                '과거의 수익률이 미래의 수익을 보장하지 않습니다.',
              ),
              _buildNoticeItem(
                '5. 분산 투자',
                '단일 지표에만 의존하지 말고,\n'
                '다양한 분석과 분산 투자를 권장합니다.',
              ),
              SizedBox(height: AppConstants.paddingLarge),

              // Legal Notice Section
              Container(
                padding: EdgeInsets.all(AppConstants.paddingMedium),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusSmall,
                  ),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.gavel,
                          color: AppConstants.textPrimary, size: 20),
                        SizedBox(width: AppConstants.paddingSmall),
                        const Text(
                          '6. 법적 고지사항',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppConstants.paddingMedium),
                    const Text(
                      '• 본 서비스는 자본시장법상 금융투자상품을 대상으로 한 유사투자자문업이나 투자자문업, 투자일임업에 해당하는 행위를 포함하지 않습니다.\n\n'
                      '• 본 어플리케이션은 사용자의 주식 투자 전략을 기반으로 하는 설정에 의해 작동하며 사용자의 개별적인 투자행위에 개입하거나 투자행위를 권유하지 않으며, 투자자문을 수행하지 않습니다.\n\n'
                      '• 투자 결정은 본인 판단과 책임 하에 이루어져야 하며 투자로 인한 손익은 투자자 본인에게 귀속됩니다.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.6,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: AppConstants.paddingMedium),
                    Divider(color: Colors.grey[300]),
                    SizedBox(height: AppConstants.paddingSmall),
                    const Text(
                      '• 투자자문업 등록번호 : 해당없음',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: AppConstants.paddingSmall),
                    Row(
                      children: [
                        Icon(Icons.email_outlined, size: 14, color: Colors.grey[700]),
                        SizedBox(width: AppConstants.paddingXSmall),
                        const Text(
                          '고객센터 : eggsoft.cs@gmail.com',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppConstants.paddingMedium),

              Container(
                padding: EdgeInsets.all(AppConstants.paddingMedium),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusSmall,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.account_balance,
                      color: AppConstants.rsScoreGood, size: 20),
                    SizedBox(width: AppConstants.paddingSmall),
                    const Expanded(
                      child: Text(
                        '투자는 신중하게, 여유 자금으로!',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.rsScoreGood,
              foregroundColor: Colors.white,
            ),
            child: const Text('확인했습니다'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoticeItem(String title, String content) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppConstants.paddingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          SizedBox(height: AppConstants.paddingXSmall),
          Text(
            content,
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: AppConstants.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
