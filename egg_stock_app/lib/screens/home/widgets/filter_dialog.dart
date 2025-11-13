import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/rs_filter.dart';
import '../../../utils/constants.dart';
import '../../../utils/formatters.dart';
import '../../../providers/stock_provider.dart';
import '../../../services/reward_ad_manager.dart';
import '../../../widgets/ad_confirmation_dialog.dart';
import '../../../widgets/searchable_sector_dialog.dart';

/// Filter dialog for configuring stock filters
///
/// Provides comprehensive filtering options:
/// - RS score range
/// - Market cap range
/// - Sector selection
/// - Volume surge threshold
/// - Momentum quality
/// - Market selection
/// - Exclude options (ETF, SPAC, extreme volatility)
class FilterDialog extends ConsumerStatefulWidget {
  final RSFilter initialFilter;

  const FilterDialog({
    super.key,
    required this.initialFilter,
  });

  @override
  ConsumerState<FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends ConsumerState<FilterDialog> {
  late RSFilter _currentFilter;
  late RangeValues _rsScoreRange;
  double? _minMarketCap;
  double? _maxMarketCap;
  double _minVolumeSurge = 0;
  final RewardAdManager _rewardAdManager = RewardAdManager();

  // TextEditingControllers for market cap inputs
  late TextEditingController _minMarketCapController;
  late TextEditingController _maxMarketCapController;

  @override
  void initState() {
    super.initState();
    _currentFilter = widget.initialFilter;
    _rsScoreRange = RangeValues(
      _currentFilter.minRsScore.toDouble(),
      _currentFilter.maxRsScore.toDouble(),
    );
    _minMarketCap = _currentFilter.minMarketCap;
    _maxMarketCap = _currentFilter.maxMarketCap;
    _minVolumeSurge = _currentFilter.minVolumeSurge ?? 0;

    // Initialize TextEditingControllers
    _minMarketCapController = TextEditingController(
      text: _minMarketCap?.toStringAsFixed(0) ?? '',
    );
    _maxMarketCapController = TextEditingController(
      text: _maxMarketCap?.toStringAsFixed(0) ?? '',
    );

    // Preload reward ad
    _rewardAdManager.loadAd();
  }

  @override
  void dispose() {
    _minMarketCapController.dispose();
    _maxMarketCapController.dispose();
    _rewardAdManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uniqueSectors = ref.watch(uniqueSectorsProvider);
    final filterStats = ref.watch(filterStatisticsProvider);
    final resultCount = filterStats['filteredCount'] ?? 0;

    return Dialog(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
          maxWidth: 600,
        ),
        child: Column(
          children: [
            // Header
            _buildHeader(context, resultCount),

            // Filter options (scrollable)
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(AppConstants.paddingLarge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRsScoreFilter(),
                    _buildDivider(),
                    _buildMarketCapFilter(),
                    _buildDivider(),
                    _buildSectorFilter(uniqueSectors),
                    _buildDivider(),
                    _buildVolumeSurgeFilter(),
                    _buildDivider(),
                    _buildMomentumFilter(),
                    _buildDivider(),
                    _buildMarketSelection(),
                    _buildDivider(),
                    _buildExcludeOptions(),
                  ],
                ),
              ),
            ),

            // Action buttons
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  // ==================== Header ====================

  Widget _buildHeader(BuildContext context, int resultCount) {
    return Container(
      padding: EdgeInsets.all(AppConstants.paddingLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppConstants.borderRadiusLarge),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.titleFilter,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: AppConstants.paddingXSmall),
              Text(
                '결과: $resultCount개',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppConstants.textSecondary,
                    ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  // ==================== RS Score Filter ====================

  Widget _buildRsScoreFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'RS 점수 범위',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: AppConstants.paddingSmall),
        Text(
          '${_rsScoreRange.start.toInt()} ~ ${_rsScoreRange.end.toInt()}',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppConstants.rsScoreGood,
                fontWeight: AppConstants.fontWeightSemiBold,
              ),
        ),
        RangeSlider(
          values: _rsScoreRange,
          min: 1,
          max: 99,
          divisions: 98,
          labels: RangeLabels(
            _rsScoreRange.start.toInt().toString(),
            _rsScoreRange.end.toInt().toString(),
          ),
          onChanged: (values) {
            setState(() {
              _rsScoreRange = values;
              _currentFilter = _currentFilter.copyWith(
                minRsScore: values.start.toInt(),
                maxRsScore: values.end.toInt(),
              );
            });
          },
        ),
        // Quick preset buttons
        Wrap(
          spacing: AppConstants.paddingSmall,
          children: [
            _buildPresetChip('전체 (1-99)', () {
              setState(() {
                _rsScoreRange = const RangeValues(1, 99);
                _currentFilter = _currentFilter.copyWith(
                  minRsScore: 1,
                  maxRsScore: 99,
                );
              });
            }),
            _buildPresetChip('70+', () {
              setState(() {
                _rsScoreRange = const RangeValues(70, 99);
                _currentFilter = _currentFilter.copyWith(
                  minRsScore: 70,
                  maxRsScore: 99,
                );
              });
            }),
            _buildPresetChip('80+', () {
              setState(() {
                _rsScoreRange = const RangeValues(80, 99);
                _currentFilter = _currentFilter.copyWith(
                  minRsScore: 80,
                  maxRsScore: 99,
                );
              });
            }),
            _buildPresetChip('90+', () {
              setState(() {
                _rsScoreRange = const RangeValues(90, 99);
                _currentFilter = _currentFilter.copyWith(
                  minRsScore: 90,
                  maxRsScore: 99,
                );
              });
            }),
          ],
        ),
      ],
    );
  }

  // ==================== Market Cap Filter ====================

  Widget _buildMarketCapFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '시가총액 (억원)',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: AppConstants.paddingMedium),
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  labelText: '최소',
                  hintText: '0',
                  suffixText: '억',
                ),
                keyboardType: TextInputType.number,
                controller: _minMarketCapController,
                onChanged: (value) {
                  final parsed = double.tryParse(value);
                  setState(() {
                    _minMarketCap = parsed;
                    _currentFilter = _currentFilter.copyWith(
                      minMarketCap: parsed,
                    );
                  });
                },
              ),
            ),
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: AppConstants.paddingMedium),
              child: const Text('~'),
            ),
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  labelText: '최대',
                  hintText: '무제한',
                  suffixText: '억',
                ),
                keyboardType: TextInputType.number,
                controller: _maxMarketCapController,
                onChanged: (value) {
                  final parsed = double.tryParse(value);
                  setState(() {
                    _maxMarketCap = parsed;
                    _currentFilter = _currentFilter.copyWith(
                      maxMarketCap: parsed,
                    );
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ==================== Sector Filter ====================

  Widget _buildSectorFilter(List<String> sectors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '업종',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: AppConstants.paddingMedium),
        InkWell(
          onTap: () async {
            final result = await SearchableSectorDialog.show(
              context,
              sectors: sectors,
              currentSector: _currentFilter.sector,
            );

            // Update filter only if user made a selection (not cancelled)
            if (!mounted) return;

            if (result != null && result.wasSelected) {
              setState(() {
                _currentFilter = _currentFilter.copyWith(
                  sector: result.sector,
                );
              });
            }
          },
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
          child: InputDecorator(
            decoration: const InputDecoration(
              hintText: '전체 업종',
              prefixIcon: Icon(Icons.business),
              suffixIcon: Icon(Icons.arrow_drop_down),
            ),
            child: Text(
              _currentFilter.sector ?? '전체 업종',
              style: Theme.of(context).textTheme.bodyLarge,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ),
      ],
    );
  }

  // ==================== Volume Surge Filter ====================

  Widget _buildVolumeSurgeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '거래량 급증',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: AppConstants.paddingSmall),
        Text(
          _minVolumeSurge == 0
              ? '필터 없음'
              : '${_minVolumeSurge.toStringAsFixed(1)}배 이상',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppConstants.rsScoreGood,
                fontWeight: AppConstants.fontWeightSemiBold,
              ),
        ),
        Slider(
          value: _minVolumeSurge,
          min: 0,
          max: 5,
          divisions: 50,
          label: _minVolumeSurge == 0
              ? '없음'
              : '${_minVolumeSurge.toStringAsFixed(1)}x',
          onChanged: (value) {
            setState(() {
              _minVolumeSurge = value;
              _currentFilter = _currentFilter.copyWith(
                minVolumeSurge: value == 0 ? null : value,
              );
            });
          },
        ),
      ],
    );
  }

  // ==================== Momentum Filter ====================

  Widget _buildMomentumFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '모멘텀 품질',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: AppConstants.paddingMedium),
        CheckboxListTile(
          title: const Text('최근 모멘텀만 (Q4 > 0)'),
          value: _currentFilter.onlyRecentMomentum,
          contentPadding: EdgeInsets.zero,
          onChanged: (value) {
            setState(() {
              _currentFilter = _currentFilter.copyWith(
                onlyRecentMomentum: value ?? false,
              );
            });
          },
        ),
        SizedBox(height: AppConstants.paddingSmall),
        Text(
          '최소 양호 분기 수',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppConstants.textSecondary,
              ),
        ),
        DropdownButtonFormField<int?>(
          value: _currentFilter.minPositiveQuarters,
          decoration: const InputDecoration(
            hintText: '제한 없음',
          ),
          items: const [
            DropdownMenuItem(value: null, child: Text('제한 없음')),
            DropdownMenuItem(value: 1, child: Text('1개 이상')),
            DropdownMenuItem(value: 2, child: Text('2개 이상')),
            DropdownMenuItem(value: 3, child: Text('3개 이상')),
            DropdownMenuItem(value: 4, child: Text('4개 (완벽)')),
          ],
          onChanged: (value) {
            setState(() {
              _currentFilter = _currentFilter.copyWith(
                minPositiveQuarters: value,
              );
            });
          },
        ),
      ],
    );
  }

  // ==================== Market Selection ====================

  Widget _buildMarketSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '시장 선택',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: AppConstants.paddingMedium),
        Wrap(
          spacing: AppConstants.paddingSmall,
          children: ['KOSPI', 'KOSDAQ', 'KONEX'].map((market) {
            final isSelected = _currentFilter.selectedMarkets.contains(market);
            return FilterChip(
              label: Text(market),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  final markets =
                      List<String>.from(_currentFilter.selectedMarkets);
                  if (selected) {
                    markets.add(market);
                  } else {
                    markets.remove(market);
                  }
                  _currentFilter = _currentFilter.copyWith(
                    selectedMarkets: markets,
                  );
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  // ==================== Exclude Options ====================

  Widget _buildExcludeOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '제외 옵션',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        CheckboxListTile(
          title: const Text('ETF/ETN 제외'),
          value: _currentFilter.excludeEtf,
          contentPadding: EdgeInsets.zero,
          onChanged: (value) {
            setState(() {
              _currentFilter = _currentFilter.copyWith(
                excludeEtf: value ?? false,
              );
            });
          },
        ),
        CheckboxListTile(
          title: const Text('SPAC 제외'),
          value: _currentFilter.excludeSpac,
          contentPadding: EdgeInsets.zero,
          onChanged: (value) {
            setState(() {
              _currentFilter = _currentFilter.copyWith(
                excludeSpac: value ?? false,
              );
            });
          },
        ),
        CheckboxListTile(
          title: const Text('극심한 변동성 제외'),
          value: _currentFilter.excludeExtremeVolatility,
          contentPadding: EdgeInsets.zero,
          onChanged: (value) {
            setState(() {
              _currentFilter = _currentFilter.copyWith(
                excludeExtremeVolatility: value ?? false,
              );
            });
          },
        ),
      ],
    );
  }

  // ==================== Action Buttons ====================

  Widget _buildActionButtons(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppConstants.paddingLarge),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppConstants.dividerColor),
        ),
      ),
      child: Row(
        children: [
          // Reset button
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                setState(() {
                  _currentFilter = RSFilter.defaultFilter();
                  _rsScoreRange = RangeValues(
                    _currentFilter.minRsScore.toDouble(),
                    _currentFilter.maxRsScore.toDouble(),
                  );
                  _minMarketCap = null;
                  _maxMarketCap = null;
                  _minVolumeSurge = 0;
                });
              },
              child: const Text(AppConstants.buttonReset),
            ),
          ),
          SizedBox(width: AppConstants.paddingMedium),
          // Apply button
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: () async {
                // Show confirmation dialog
                final shouldWatchAd = await AdConfirmationDialog.show(context);

                if (shouldWatchAd == true) {
                  // User clicked "네 시청하기"
                  if (!mounted) return;

                  await _rewardAdManager.showAdWithReward(
                    onReward: () {
                      // Ad was watched successfully, apply filter
                      if (mounted) {
                        Navigator.pop(context, _currentFilter);
                      }
                    },
                    onAdNotAvailable: () {
                      // Ad not available, apply filter anyway
                      if (mounted) {
                        Navigator.pop(context, _currentFilter);
                      }
                    },
                  );
                } else if (shouldWatchAd == false) {
                  // User clicked "아니오", stay on filter page (do nothing)
                  return;
                }
                // If shouldWatchAd is null (dialog dismissed), do nothing
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.rsScoreGood,
                foregroundColor: Colors.white,
              ),
              child: const Text(AppConstants.buttonApply),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== Helper Widgets ====================

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppConstants.paddingLarge),
      child: Divider(
        color: AppConstants.dividerColor,
        thickness: 1,
      ),
    );
  }

  Widget _buildPresetChip(String label, VoidCallback onTap) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: Colors.grey[200],
      labelStyle: TextStyle(
        fontSize: AppConstants.fontSizeCaption,
        fontWeight: AppConstants.fontWeightMedium,
      ),
    );
  }
}
