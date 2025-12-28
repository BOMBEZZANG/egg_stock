import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/stock.dart';
import '../../utils/constants.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/error_widget.dart';
import 'widgets/rs_information_card.dart';
import 'widgets/rs_trend_chart.dart';
import 'widgets/quarterly_returns_card.dart';
import 'widgets/company_information_card.dart';
import 'widgets/trading_information_card.dart';
import 'widgets/momentum_quality_card.dart';

/// Detail screen displaying comprehensive stock information
///
/// Features:
/// - Stock header with price and change
/// - RS Information Card
/// - Quarterly Returns Table with bar charts
/// - Company Information Card
/// - Trading Information Card
/// - Momentum Quality Card
class DetailScreen extends ConsumerWidget {
  final Stock stock;

  const DetailScreen({
    super.key,
    required this.stock,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with stock info
          _buildAppBar(context),

          // Content
          SliverToBoxAdapter(
            child: Column(
              children: [
                // RS Information Card
                RSInformationCard(stock: stock),

                // RS Trend Chart (90-day history)
                RsTrendChart(
                  ticker: stock.ticker,
                  currentRsScore: stock.rsScore,
                ),

                // Quarterly Returns Card
                QuarterlyReturnsCard(stock: stock),

                // Company Information Card
                CompanyInformationCard(stock: stock),

                // Trading Information Card
                TradingInformationCard(stock: stock),

                // Momentum Quality Card
                MomentumQualityCard(stock: stock),

                // Bottom padding
                SizedBox(height: AppConstants.paddingXLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== App Bar ====================

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: AppConstants.rsScoreGood,
      flexibleSpace: FlexibleSpaceBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              stock.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              stock.ticker,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppConstants.getRsScoreColor(stock.rsScore),
                AppConstants.getRsScoreColor(stock.rsScore).withOpacity(0.7),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(AppConstants.paddingLarge),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Market Badge
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingSmall,
                      vertical: AppConstants.paddingXSmall,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(
                        AppConstants.borderRadiusSmall,
                      ),
                    ),
                    child: Text(
                      stock.market,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
