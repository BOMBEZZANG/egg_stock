import 'package:flutter/material.dart';
import '../../../models/stock.dart';
import '../../../utils/constants.dart';
import '../../../utils/formatters.dart';

/// RS Information Card - Large visual display of RS score
///
/// Features:
/// - Large RS score with color-coded background
/// - Rank display (e.g., "#85 / 2,681")
/// - Percentile display (e.g., "상위 3.2%")
/// - Visual gauge or progress indicator
class RSInformationCard extends StatelessWidget {
  final Stock stock;

  const RSInformationCard({
    super.key,
    required this.stock,
  });

  @override
  Widget build(BuildContext context) {
    final rsScore = stock.rsScore;
    final rsRank = stock.rank;
    final percentile = stock.percentile;

    return Card(
      margin: EdgeInsets.all(AppConstants.paddingLarge),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppConstants.getRsScoreColor(rsScore),
              AppConstants.getRsScoreColor(rsScore).withOpacity(0.7),
            ],
          ),
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        ),
        padding: EdgeInsets.all(AppConstants.paddingXLarge),
        child: Column(
          children: [
            // Title
            Text(
              'RS 점수',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: AppConstants.fontWeightBold,
                  ),
            ),
            SizedBox(height: AppConstants.paddingMedium),

            // Large RS Score
            Text(
              rsScore.toString(),
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: AppConstants.fontWeightBold,
                    fontSize: 80,
                  ),
            ),
            SizedBox(height: AppConstants.paddingSmall),

            // RS Score Label
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppConstants.paddingMedium,
                vertical: AppConstants.paddingXSmall,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(
                  AppConstants.borderRadiusSmall,
                ),
              ),
              child: Text(
                _getRsScoreLabel(rsScore),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: AppConstants.fontWeightSemiBold,
                ),
              ),
            ),
            SizedBox(height: AppConstants.paddingLarge),

            // Divider
            Divider(
              color: Colors.white.withOpacity(0.3),
              thickness: 1,
            ),
            SizedBox(height: AppConstants.paddingLarge),

            // Rank and Percentile
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Rank
                Column(
                  children: [
                    Text(
                      '순위',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                    SizedBox(height: AppConstants.paddingXSmall),
                    Text(
                      '#$rsRank / 2,681',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: AppConstants.fontWeightBold,
                          ),
                    ),
                  ],
                ),

                // Vertical divider
                Container(
                  height: 50,
                  width: 1,
                  color: Colors.white.withOpacity(0.3),
                ),

                // Percentile
                Column(
                  children: [
                    Text(
                      '백분위',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                    SizedBox(height: AppConstants.paddingXSmall),
                    Text(
                      '상위 ${percentile.toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: AppConstants.fontWeightBold,
                          ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: AppConstants.paddingLarge),

            // Progress Bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RS 점수 분포',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                ),
                SizedBox(height: AppConstants.paddingSmall),
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusSmall,
                  ),
                  child: LinearProgressIndicator(
                    value: rsScore / 99.0,
                    minHeight: 12,
                    backgroundColor: Colors.white.withOpacity(0.3),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getRsScoreLabel(int rsScore) {
    if (rsScore >= 90) return '우수';
    if (rsScore >= 80) return '양호';
    if (rsScore >= 70) return '보통';
    return '부진';
  }
}
