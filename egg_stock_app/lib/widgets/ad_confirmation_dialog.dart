import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Confirmation dialog for watching rewarded ad
///
/// Shows a modal asking user if they want to watch an ad to apply filter
class AdConfirmationDialog extends StatelessWidget {
  const AdConfirmationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingXLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppConstants.rsScoreGood.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.play_circle_outline,
                size: 36,
                color: AppConstants.rsScoreGood,
              ),
            ),

            SizedBox(height: AppConstants.paddingLarge),

            // Title
            Text(
              '광고 시청',
              style: TextStyle(
                fontSize: 20,
                fontWeight: AppConstants.fontWeightBold,
                color: AppConstants.textPrimary,
              ),
            ),

            SizedBox(height: AppConstants.paddingMedium),

            // Message
            Text(
              '광고를 보고 해당 필터를 적용하시겠습니까?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: AppConstants.textSecondary,
                height: 1.5,
              ),
            ),

            SizedBox(height: AppConstants.paddingXLarge),

            // Buttons
            Row(
              children: [
                // No Button
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop(false); // Return false
                    },
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        vertical: AppConstants.paddingMedium,
                      ),
                      side: BorderSide(
                        color: AppConstants.textSecondary.withOpacity(0.3),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppConstants.borderRadiusSmall),
                      ),
                    ),
                    child: Text(
                      '아니오',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: AppConstants.fontWeightMedium,
                        color: AppConstants.textSecondary,
                      ),
                    ),
                  ),
                ),

                SizedBox(width: AppConstants.paddingMedium),

                // Yes Button
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(true); // Return true
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        vertical: AppConstants.paddingMedium,
                      ),
                      backgroundColor: AppConstants.rsScoreGood,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppConstants.borderRadiusSmall),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      '네 시청하기',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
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

  /// Show the confirmation dialog
  ///
  /// Returns true if user clicked "네 시청하기", false if "아니오"
  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => const AdConfirmationDialog(),
    );
  }
}
