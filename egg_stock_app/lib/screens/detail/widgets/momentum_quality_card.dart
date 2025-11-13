import 'package:flutter/material.dart';
import '../../../models/stock.dart';
import '../../../utils/constants.dart';

/// Momentum Quality Card - Momentum analysis
///
/// Features:
/// - Positive quarters display (e.g., "3/4")
/// - Recent momentum indicator (Q4 > 0)
/// - Momentum quality badge
/// - Extreme volatility warning
class MomentumQualityCard extends StatelessWidget {
  final Stock stock;

  const MomentumQualityCard({
    super.key,
    required this.stock,
  });

  @override
  Widget build(BuildContext context) {
    final positiveQuarters = _countPositiveQuarters();
    final hasRecentMomentum = stock.q4Return > 0;
    final momentumQuality = _getMomentumQuality();
    final hasExtremeVolatility = stock.hasExtremeVolatility;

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
                  Icons.rocket_launch,
                  color: AppConstants.rsScoreGood,
                ),
                SizedBox(width: AppConstants.paddingSmall),
                Text(
                  '모멘텀 품질',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: AppConstants.fontWeightBold,
                      ),
                ),
              ],
            ),
            SizedBox(height: AppConstants.paddingMedium),
            Divider(color: AppConstants.dividerColor),
            SizedBox(height: AppConstants.paddingMedium),

            // Positive Quarters
            _buildMetricRow(
              context,
              icon: Icons.check_circle_outline,
              label: '양호 분기 수',
              value: '$positiveQuarters/4',
              valueColor: _getPositiveQuartersColor(positiveQuarters),
            ),
            SizedBox(height: AppConstants.paddingMedium),

            // Recent Momentum
            _buildMetricRow(
              context,
              icon: Icons.trending_up,
              label: '최근 모멘텀 (Q4)',
              value: hasRecentMomentum ? '양호' : '부진',
              valueColor: hasRecentMomentum
                  ? AppConstants.pricePositive
                  : AppConstants.priceNegative,
              badge: hasRecentMomentum
                  ? Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppConstants.paddingSmall,
                        vertical: AppConstants.paddingXSmall,
                      ),
                      decoration: BoxDecoration(
                        color: AppConstants.pricePositive.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(
                          AppConstants.borderRadiusSmall,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_upward,
                            size: 14,
                            color: AppConstants.pricePositive,
                          ),
                          SizedBox(width: AppConstants.paddingXSmall),
                          Text(
                            '상승',
                            style: TextStyle(
                              color: AppConstants.pricePositive,
                              fontSize: AppConstants.fontSizeCaption,
                              fontWeight: AppConstants.fontWeightBold,
                            ),
                          ),
                        ],
                      ),
                    )
                  : null,
            ),
            SizedBox(height: AppConstants.paddingLarge),

            // Momentum Quality Badge
            Container(
              padding: EdgeInsets.all(AppConstants.paddingMedium),
              decoration: BoxDecoration(
                color: _getMomentumQualityColor(momentumQuality)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(
                  AppConstants.borderRadiusSmall,
                ),
                border: Border.all(
                  color: _getMomentumQualityColor(momentumQuality),
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _getMomentumQualityIcon(momentumQuality),
                    color: _getMomentumQualityColor(momentumQuality),
                    size: 32,
                  ),
                  SizedBox(width: AppConstants.paddingMedium),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '모멘텀 평가',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppConstants.textSecondary,
                                  ),
                        ),
                        SizedBox(height: AppConstants.paddingXSmall),
                        Text(
                          _getMomentumQualityLabel(momentumQuality),
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: AppConstants.fontWeightBold,
                                    color:
                                        _getMomentumQualityColor(momentumQuality),
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Extreme Volatility Warning
            if (hasExtremeVolatility) ...[
              SizedBox(height: AppConstants.paddingMedium),
              Container(
                padding: EdgeInsets.all(AppConstants.paddingMedium),
                decoration: BoxDecoration(
                  color: AppConstants.warningColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusSmall,
                  ),
                  border: Border.all(
                    color: AppConstants.warningColor,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: AppConstants.warningColor,
                    ),
                    SizedBox(width: AppConstants.paddingSmall),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '극심한 변동성 주의',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: AppConstants.fontWeightBold,
                                  color: AppConstants.warningColor,
                                ),
                          ),
                          SizedBox(height: AppConstants.paddingXSmall),
                          Text(
                            '이 종목은 급격한 가격 변동이 있을 수 있습니다.',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: AppConstants.textSecondary,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color valueColor,
    Widget? badge,
  }) {
    return Row(
      children: [
        // Icon
        Icon(
          icon,
          size: 20,
          color: AppConstants.textSecondary,
        ),
        SizedBox(width: AppConstants.paddingSmall),

        // Label
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppConstants.textSecondary,
                ),
          ),
        ),

        // Badge (if provided)
        if (badge != null) ...[
          badge,
          SizedBox(width: AppConstants.paddingSmall),
        ],

        // Value
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: AppConstants.fontWeightBold,
                color: valueColor,
              ),
        ),
      ],
    );
  }

  int _countPositiveQuarters() {
    int count = 0;
    if (stock.q1Return > 0) count++;
    if (stock.q2Return > 0) count++;
    if (stock.q3Return > 0) count++;
    if (stock.q4Return > 0) count++;
    return count;
  }

  String _getMomentumQuality() {
    final positiveQuarters = _countPositiveQuarters();
    final hasRecentMomentum = stock.q4Return > 0;

    if (positiveQuarters == 4 && hasRecentMomentum) {
      return 'excellent'; // Perfect
    } else if (positiveQuarters >= 3 && hasRecentMomentum) {
      return 'good'; // Strong
    } else if (positiveQuarters >= 2 || hasRecentMomentum) {
      return 'fair'; // Moderate
    } else {
      return 'poor'; // Weak
    }
  }

  String _getMomentumQualityLabel(String quality) {
    switch (quality) {
      case 'excellent':
        return '완벽한 모멘텀';
      case 'good':
        return '강한 모멘텀';
      case 'fair':
        return '보통 모멘텀';
      case 'poor':
        return '약한 모멘텀';
      default:
        return '알 수 없음';
    }
  }

  Color _getMomentumQualityColor(String quality) {
    switch (quality) {
      case 'excellent':
        return AppConstants.rsScoreExcellent;
      case 'good':
        return AppConstants.rsScoreGood;
      case 'fair':
        return AppConstants.rsScoreFair;
      case 'poor':
        return AppConstants.rsScorePoor;
      default:
        return AppConstants.textSecondary;
    }
  }

  IconData _getMomentumQualityIcon(String quality) {
    switch (quality) {
      case 'excellent':
        return Icons.star;
      case 'good':
        return Icons.thumb_up;
      case 'fair':
        return Icons.horizontal_rule;
      case 'poor':
        return Icons.thumb_down;
      default:
        return Icons.help_outline;
    }
  }

  Color _getPositiveQuartersColor(int count) {
    if (count == 4) return AppConstants.rsScoreExcellent;
    if (count >= 3) return AppConstants.rsScoreGood;
    if (count >= 2) return AppConstants.rsScoreFair;
    return AppConstants.rsScorePoor;
  }
}
