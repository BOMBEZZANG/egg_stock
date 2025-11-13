import 'package:flutter/material.dart';
import '../../../models/stock.dart';
import '../../../utils/constants.dart';
import '../../../utils/formatters.dart';

/// Trading Information Card - Volume and trading data
///
/// Features:
/// - Average volume (20D)
/// - Volume surge multiplier
/// - Average trading value
/// - Visual indicators for high volume surge
class TradingInformationCard extends StatelessWidget {
  final Stock stock;

  const TradingInformationCard({
    super.key,
    required this.stock,
  });

  @override
  Widget build(BuildContext context) {
    final volumeSurge = stock.volumeSurge;
    final hasHighVolumeSurge = volumeSurge >= 2.0;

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
                  Icons.show_chart,
                  color: AppConstants.rsScoreGood,
                ),
                SizedBox(width: AppConstants.paddingSmall),
                Text(
                  '거래 정보',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: AppConstants.fontWeightBold,
                      ),
                ),
              ],
            ),
            SizedBox(height: AppConstants.paddingMedium),
            Divider(color: AppConstants.dividerColor),
            SizedBox(height: AppConstants.paddingMedium),

            // Average Volume
            _buildInfoRow(
              context,
              icon: Icons.bar_chart,
              label: '평균 거래량 (20일)',
              value: Formatters.formatVolume(stock.avgVolume),
            ),
            SizedBox(height: AppConstants.paddingMedium),

            // Volume Surge
            _buildInfoRow(
              context,
              icon: Icons.trending_up,
              label: '거래량 급증',
              value: '${volumeSurge.toStringAsFixed(2)}배',
              valueWidget: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (hasHighVolumeSurge)
                    Container(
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
                            Icons.whatshot,
                            size: 16,
                            color: AppConstants.pricePositive,
                          ),
                          SizedBox(width: AppConstants.paddingXSmall),
                          Text(
                            '급등',
                            style: TextStyle(
                              color: AppConstants.pricePositive,
                              fontWeight: AppConstants.fontWeightBold,
                              fontSize: AppConstants.fontSizeCaption,
                            ),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(width: AppConstants.paddingSmall),
                  Text(
                    '${volumeSurge.toStringAsFixed(2)}배',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: AppConstants.fontWeightBold,
                          color: hasHighVolumeSurge
                              ? AppConstants.pricePositive
                              : AppConstants.textPrimary,
                        ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppConstants.paddingMedium),

            // Average Trading Value
            _buildInfoRow(
              context,
              icon: Icons.attach_money,
              label: '평균 거래대금 (20일)',
              value: Formatters.formatKoreanWon(stock.avgTradingValue),
            ),
            SizedBox(height: AppConstants.paddingLarge),

            // Volume surge visualization
            if (volumeSurge > 0)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '거래량 급증도',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppConstants.textSecondary,
                        ),
                  ),
                  SizedBox(height: AppConstants.paddingSmall),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusSmall,
                    ),
                    child: LinearProgressIndicator(
                      value: (volumeSurge / 5.0).clamp(0.0, 1.0),
                      minHeight: 12,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        hasHighVolumeSurge
                            ? AppConstants.pricePositive
                            : AppConstants.rsScoreFair,
                      ),
                    ),
                  ),
                  SizedBox(height: AppConstants.paddingXSmall),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '0배',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppConstants.textSecondary,
                            ),
                      ),
                      Text(
                        '5배+',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppConstants.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    Widget? valueWidget,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
          flex: 3,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppConstants.textSecondary,
                ),
          ),
        ),

        // Value
        Expanded(
          flex: 2,
          child: valueWidget ??
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: AppConstants.fontWeightMedium,
                    ),
                textAlign: TextAlign.right,
              ),
        ),
      ],
    );
  }
}
