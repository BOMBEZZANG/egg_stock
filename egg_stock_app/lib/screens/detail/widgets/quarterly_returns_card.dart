import 'package:flutter/material.dart';
import '../../../models/stock.dart';
import '../../../utils/constants.dart';
import '../../../utils/formatters.dart';

/// Quarterly Returns Card - Table with bar charts
///
/// Features:
/// - Q1-Q4 returns in a table format
/// - Horizontal bar charts for each quarter
/// - Color coding (red for positive, blue for negative)
/// - Visual comparison of quarterly performance
class QuarterlyReturnsCard extends StatelessWidget {
  final Stock stock;

  const QuarterlyReturnsCard({
    super.key,
    required this.stock,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(AppConstants.paddingLarge),
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Row(
              children: [
                Icon(
                  Icons.bar_chart,
                  color: AppConstants.rsScoreGood,
                ),
                SizedBox(width: AppConstants.paddingSmall),
                Text(
                  '분기별 수익률',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: AppConstants.fontWeightBold,
                      ),
                ),
              ],
            ),
            SizedBox(height: AppConstants.paddingMedium),
            Divider(color: AppConstants.dividerColor),
            SizedBox(height: AppConstants.paddingMedium),

            // Quarterly returns
            _buildQuarterRow(context, 'Q4 (최근)', stock.q4Return),
            SizedBox(height: AppConstants.paddingMedium),
            _buildQuarterRow(context, 'Q3', stock.q3Return),
            SizedBox(height: AppConstants.paddingMedium),
            _buildQuarterRow(context, 'Q2', stock.q2Return),
            SizedBox(height: AppConstants.paddingMedium),
            _buildQuarterRow(context, 'Q1', stock.q1Return),
            SizedBox(height: AppConstants.paddingLarge),

            // Summary
            Container(
              padding: EdgeInsets.all(AppConstants.paddingMedium),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(
                  AppConstants.borderRadiusSmall,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '양호 분기 수',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: AppConstants.fontWeightMedium,
                        ),
                  ),
                  Text(
                    '${_countPositiveQuarters()}/4',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: AppConstants.fontWeightBold,
                          color: _countPositiveQuarters() >= 3
                              ? AppConstants.rsScoreGood
                              : AppConstants.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuarterRow(
    BuildContext context,
    String label,
    double returnValue,
  ) {
    final isPositive = returnValue > 0;
    final barColor =
        isPositive ? AppConstants.pricePositive : AppConstants.priceNegative;
    final maxAbsValue = _getMaxAbsValue();
    final barWidth = maxAbsValue > 0 ? (returnValue.abs() / maxAbsValue) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label and value
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: AppConstants.fontWeightMedium,
                  ),
            ),
            Text(
              Formatters.formatPercentage(returnValue),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: AppConstants.fontWeightBold,
                    color: barColor,
                  ),
            ),
          ],
        ),
        SizedBox(height: AppConstants.paddingXSmall),

        // Bar chart
        Row(
          children: [
            // Negative side (left)
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: returnValue < 0
                    ? Container(
                        height: 24,
                        width: MediaQuery.of(context).size.width *
                            0.35 *
                            barWidth,
                        decoration: BoxDecoration(
                          color: barColor.withOpacity(0.2),
                          borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(4),
                          ),
                        ),
                        child: Container(
                          margin: const EdgeInsets.only(left: 4),
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(4),
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),

            // Center line
            Container(
              width: 2,
              height: 24,
              color: AppConstants.dividerColor,
            ),

            // Positive side (right)
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: returnValue > 0
                    ? Container(
                        height: 24,
                        width: MediaQuery.of(context).size.width *
                            0.35 *
                            barWidth,
                        decoration: BoxDecoration(
                          color: barColor.withOpacity(0.2),
                          borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(4),
                          ),
                        ),
                        child: Container(
                          margin: const EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: const BorderRadius.horizontal(
                              right: Radius.circular(4),
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  double _getMaxAbsValue() {
    final values = [
      stock.q1Return.abs(),
      stock.q2Return.abs(),
      stock.q3Return.abs(),
      stock.q4Return.abs(),
    ];
    return values.reduce((a, b) => a > b ? a : b);
  }

  int _countPositiveQuarters() {
    int count = 0;
    if (stock.q1Return > 0) count++;
    if (stock.q2Return > 0) count++;
    if (stock.q3Return > 0) count++;
    if (stock.q4Return > 0) count++;
    return count;
  }
}
