import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../models/rs_history_point.dart';
import '../../../providers/stock_provider.dart';
import '../../../utils/constants.dart';

/// RS Trend Chart - Visualizes RS score trend over 90 days
///
/// Features:
/// - Line chart showing RS score changes over time
/// - Trend indicator (+/- from first to last)
/// - Touch tooltips for detailed values
/// - Color-coded based on current RS score
class RsTrendChart extends ConsumerWidget {
  final String ticker;
  final int currentRsScore;

  const RsTrendChart({
    super.key,
    required this.ticker,
    required this.currentRsScore,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rsHistoryAsync = ref.watch(rsHistoryProvider(ticker));

    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: AppConstants.paddingLarge,
        vertical: AppConstants.paddingSmall,
      ),
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Row
            Row(
              children: [
                Icon(
                  Icons.trending_up,
                  color: AppConstants.getRsScoreColor(currentRsScore),
                  size: AppConstants.iconSizeMedium,
                ),
                SizedBox(width: AppConstants.paddingSmall),
                Text(
                  'RS 점수 추이 (90일)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: AppConstants.fontWeightBold,
                        color: AppConstants.textPrimary,
                      ),
                ),
              ],
            ),
            SizedBox(height: AppConstants.paddingMedium),
            Divider(color: AppConstants.dividerColor),
            SizedBox(height: AppConstants.paddingMedium),

            // Chart Content
            rsHistoryAsync.when(
              data: (history) => _buildChartContent(context, history),
              loading: () => _buildLoadingState(),
              error: (e, _) => _buildErrorState(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartContent(
      BuildContext context, List<RsHistoryPoint> history) {
    if (history.isEmpty) {
      return _buildEmptyState(context);
    }

    // Calculate trend
    final firstScore = history.first.rsScore;
    final lastScore = history.last.rsScore;
    final trend = lastScore - firstScore;

    return Column(
      children: [
        // Trend Indicator
        _buildTrendIndicator(context, trend, firstScore, lastScore),
        SizedBox(height: AppConstants.paddingMedium),

        // Chart
        SizedBox(
          height: 200,
          child: _buildLineChart(history),
        ),
      ],
    );
  }

  Widget _buildTrendIndicator(
      BuildContext context, int trend, int firstScore, int lastScore) {
    final isPositive = trend >= 0;
    final trendColor =
        isPositive ? AppConstants.pricePositive : AppConstants.priceNegative;
    final trendIcon = isPositive ? Icons.arrow_upward : Icons.arrow_downward;

    return Container(
      padding: EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: trendColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(trendIcon, color: trendColor, size: 20),
          SizedBox(width: AppConstants.paddingSmall),
          Text(
            '90일 변화: ${isPositive ? '+' : ''}$trend',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: trendColor,
                  fontWeight: AppConstants.fontWeightBold,
                ),
          ),
          SizedBox(width: AppConstants.paddingMedium),
          Text(
            '($firstScore → $lastScore)',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppConstants.textSecondary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart(List<RsHistoryPoint> history) {
    // Convert to chart data points
    final spots = history.asMap().entries.map((entry) {
      return FlSpot(
        entry.key.toDouble(),
        entry.value.rsScore.toDouble(),
      );
    }).toList();

    final chartColor = AppConstants.getRsScoreColor(currentRsScore);

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 100,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 25,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppConstants.dividerColor,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 35,
              interval: 25,
              getTitlesWidget: (value, meta) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  value.toInt().toString(),
                  style: TextStyle(
                    fontSize: 11,
                    color: AppConstants.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: _calculateBottomInterval(history.length),
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < history.length) {
                  final date = history[index].date;
                  // Show MM/DD format
                  final parts = date.split('-');
                  if (parts.length >= 3) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${parts[1]}/${parts[2]}',
                        style: TextStyle(
                          fontSize: 9,
                          color: AppConstants.textSecondary,
                        ),
                      ),
                    );
                  }
                }
                return const Text('');
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            bottom: BorderSide(color: AppConstants.dividerColor, width: 1),
            left: BorderSide(color: AppConstants.dividerColor, width: 1),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: chartColor,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: chartColor.withOpacity(0.1),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (touchedSpot) =>
                AppConstants.textPrimary.withOpacity(0.9),
            tooltipRoundedRadius: 8,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final index = spot.x.toInt();
                if (index >= 0 && index < history.length) {
                  final point = history[index];
                  return LineTooltipItem(
                    '${point.date}\nRS: ${point.rsScore}',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  );
                }
                return null;
              }).toList();
            },
          ),
          handleBuiltInTouches: true,
          getTouchedSpotIndicator: (barData, spotIndexes) {
            return spotIndexes.map((index) {
              return TouchedSpotIndicatorData(
                FlLine(
                  color: chartColor.withOpacity(0.5),
                  strokeWidth: 1,
                  dashArray: [4, 4],
                ),
                FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) {
                    return FlDotCirclePainter(
                      radius: 6,
                      color: Colors.white,
                      strokeWidth: 2,
                      strokeColor: chartColor,
                    );
                  },
                ),
              );
            }).toList();
          },
        ),
      ),
    );
  }

  double _calculateBottomInterval(int length) {
    if (length <= 30) return 7;
    if (length <= 60) return 15;
    return 22.5; // ~4 labels for 90 days
  }

  Widget _buildLoadingState() {
    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppConstants.getRsScoreColor(currentRsScore),
              ),
            ),
            SizedBox(height: AppConstants.paddingMedium),
            Text(
              'RS 이력 불러오는 중...',
              style: TextStyle(
                color: AppConstants.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.info_outline,
              color: AppConstants.textHint,
              size: 32,
            ),
            SizedBox(height: AppConstants.paddingMedium),
            Text(
              'RS 이력 데이터가 없습니다',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppConstants.textSecondary,
                  ),
            ),
            SizedBox(height: AppConstants.paddingXSmall),
            Text(
              '데이터가 수집되면 추이가 표시됩니다',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppConstants.textHint,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.show_chart,
              color: AppConstants.textHint,
              size: 48,
            ),
            SizedBox(height: AppConstants.paddingMedium),
            Text(
              'RS 이력 데이터가 없습니다',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppConstants.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
