import 'package:flutter/material.dart';
import '../../../models/stock.dart';
import '../../../utils/constants.dart';
import '../../../utils/formatters.dart';

/// Stock list item widget
///
/// Displays a single stock in the list with all relevant information.
/// Tappable to navigate to detail screen.
class StockListItem extends StatelessWidget {
  final Stock stock;
  final VoidCallback? onTap;

  const StockListItem({
    super.key,
    required this.stock,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: AppConstants.paddingLarge,
        vertical: AppConstants.paddingSmall,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        child: Padding(
          padding: EdgeInsets.all(AppConstants.paddingLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Name, Ticker, Market Badge
              _buildHeaderRow(context),

              SizedBox(height: AppConstants.paddingMedium),

              // Main Info Row: RS Score, Price, Change
              _buildMainInfoRow(context),

              SizedBox(height: AppConstants.paddingMedium),

              // Bottom Row: Q4 Return, Momentum Quality
              _buildBottomRow(context),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== Header Row ====================

  Widget _buildHeaderRow(BuildContext context) {
    return Row(
      children: [
        // Stock Name
        Expanded(
          child: Text(
            stock.name,
            style: Theme.of(context).textTheme.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),

        SizedBox(width: AppConstants.paddingSmall),

        // Market Badge
        _buildMarketBadge(context),
      ],
    );
  }

  Widget _buildMarketBadge(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppConstants.paddingSmall,
        vertical: AppConstants.paddingXSmall,
      ),
      decoration: BoxDecoration(
        color: AppConstants.getMarketColor(stock.market).withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
        border: Border.all(
          color: AppConstants.getMarketColor(stock.market),
          width: 1,
        ),
      ),
      child: Text(
        stock.market,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppConstants.getMarketColor(stock.market),
              fontWeight: AppConstants.fontWeightSemiBold,
            ),
      ),
    );
  }

  // ==================== Main Info Row ====================

  Widget _buildMainInfoRow(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // RS Score (large, prominent)
        _buildRsScore(context),

        SizedBox(width: AppConstants.paddingLarge),

        // Vertical Divider
        Container(
          height: 40,
          width: 1,
          color: AppConstants.dividerColor,
        ),

        SizedBox(width: AppConstants.paddingLarge),

        // Price and Change Rate
        Expanded(child: _buildPriceInfo(context)),
      ],
    );
  }

  Widget _buildRsScore(BuildContext context) {
    final rsColor = AppConstants.getRsScoreColor(stock.rsScore);

    return Column(
      children: [
        Text(
          'RS',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppConstants.textSecondary,
              ),
        ),
        SizedBox(height: AppConstants.paddingXSmall),
        Text(
          Formatters.formatRsScore(stock.rsScore),
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: rsColor,
                fontWeight: AppConstants.fontWeightBold,
              ),
        ),
      ],
    );
  }

  Widget _buildPriceInfo(BuildContext context) {
    final changeColor = AppConstants.getPriceChangeColor(stock.changeRate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Ticker code
        Text(
          stock.ticker,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppConstants.textSecondary,
              ),
        ),

        SizedBox(height: AppConstants.paddingXSmall),

        // Price
        Text(
          Formatters.formatPrice(stock.price),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: AppConstants.fontWeightSemiBold,
              ),
        ),

        SizedBox(height: AppConstants.paddingXSmall),

        // Change Rate
        Row(
          children: [
            Icon(
              stock.changeRate > 0
                  ? Icons.arrow_upward
                  : stock.changeRate < 0
                      ? Icons.arrow_downward
                      : Icons.remove,
              size: AppConstants.iconSizeSmall,
              color: changeColor,
            ),
            SizedBox(width: AppConstants.paddingXSmall),
            Text(
              Formatters.formatPercentage(stock.changeRate),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: changeColor,
                    fontWeight: AppConstants.fontWeightMedium,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  // ==================== Bottom Row ====================

  Widget _buildBottomRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Q4 Return
        _buildQ4Return(context),

        // Momentum Quality Badge
        _buildMomentumBadge(context),
      ],
    );
  }

  Widget _buildQ4Return(BuildContext context) {
    final returnColor = AppConstants.getPriceChangeColor(stock.q4Return);

    return Row(
      children: [
        Text(
          'Q4: ',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppConstants.textSecondary,
              ),
        ),
        Text(
          Formatters.formatReturn(stock.q4Return),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: returnColor,
                fontWeight: AppConstants.fontWeightSemiBold,
              ),
        ),
      ],
    );
  }

  Widget _buildMomentumBadge(BuildContext context) {
    final momentumColor = AppConstants.getMomentumColor(stock.momentumQuality);
    final momentumLabel = AppConstants.getMomentumLabel(stock.momentumQuality);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppConstants.paddingSmall,
        vertical: AppConstants.paddingXSmall,
      ),
      decoration: BoxDecoration(
        color: momentumColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getMomentumIcon(stock.momentumQuality),
            size: AppConstants.iconSizeSmall,
            color: momentumColor,
          ),
          SizedBox(width: AppConstants.paddingXSmall),
          Text(
            momentumLabel,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: momentumColor,
                  fontWeight: AppConstants.fontWeightMedium,
                ),
          ),
        ],
      ),
    );
  }

  IconData _getMomentumIcon(String quality) {
    switch (quality.toLowerCase()) {
      case 'excellent':
        return Icons.trending_up;
      case 'good':
        return Icons.arrow_upward;
      case 'fair':
        return Icons.remove;
      case 'poor':
      default:
        return Icons.trending_down;
    }
  }
}
