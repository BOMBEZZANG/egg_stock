import 'package:flutter/material.dart';
import '../../../models/stock.dart';
import '../../../utils/constants.dart';
import '../../../utils/formatters.dart';

/// Company Information Card - Basic company details
///
/// Features:
/// - Market (KOSPI/KOSDAQ/KONEX)
/// - Sector
/// - Market cap in 억원
/// - Clean, organized layout
class CompanyInformationCard extends StatelessWidget {
  final Stock stock;

  const CompanyInformationCard({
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
                  Icons.business,
                  color: AppConstants.rsScoreGood,
                ),
                SizedBox(width: AppConstants.paddingSmall),
                Text(
                  '기업 정보',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: AppConstants.fontWeightBold,
                      ),
                ),
              ],
            ),
            SizedBox(height: AppConstants.paddingMedium),
            Divider(color: AppConstants.dividerColor),
            SizedBox(height: AppConstants.paddingMedium),

            // Information rows
            _buildInfoRow(
              context,
              icon: Icons.store,
              label: '시장',
              value: stock.market,
              valueWidget: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingSmall,
                  vertical: AppConstants.paddingXSmall,
                ),
                decoration: BoxDecoration(
                  color: _getMarketColor(stock.market).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusSmall,
                  ),
                ),
                child: Text(
                  stock.market,
                  style: TextStyle(
                    color: _getMarketColor(stock.market),
                    fontWeight: AppConstants.fontWeightSemiBold,
                  ),
                ),
              ),
            ),
            SizedBox(height: AppConstants.paddingMedium),

            _buildInfoRow(
              context,
              icon: Icons.category,
              label: '업종',
              value: stock.sector,
            ),
            SizedBox(height: AppConstants.paddingMedium),

            _buildInfoRow(
              context,
              icon: Icons.account_balance,
              label: '시가총액',
              value: Formatters.formatKoreanWon(stock.marketCap),
            ),
            SizedBox(height: AppConstants.paddingMedium),

            _buildInfoRow(
              context,
              icon: Icons.trending_up,
              label: '현재가',
              value: Formatters.formatPrice(stock.price),
            ),
            SizedBox(height: AppConstants.paddingMedium),

            _buildInfoRow(
              context,
              icon: Icons.code,
              label: '종목코드',
              value: stock.ticker,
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
          flex: 2,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppConstants.textSecondary,
                ),
          ),
        ),

        // Value
        Expanded(
          flex: 3,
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

  Color _getMarketColor(String market) {
    switch (market) {
      case 'KOSPI':
        return AppConstants.rsScoreGood;
      case 'KOSDAQ':
        return AppConstants.pricePositive;
      case 'KONEX':
        return AppConstants.rsScoreFair;
      default:
        return AppConstants.textSecondary;
    }
  }
}
