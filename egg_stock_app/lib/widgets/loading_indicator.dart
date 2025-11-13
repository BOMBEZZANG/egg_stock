import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Loading indicator widget
///
/// Displays a centered loading spinner with optional message.
/// Used throughout the app for async operations.
class LoadingIndicator extends StatelessWidget {
  /// Optional loading message to display
  final String? message;

  /// Size of the loading indicator
  final double size;

  const LoadingIndicator({
    super.key,
    this.message,
    this.size = 40.0,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: 3.0,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppConstants.rsScoreGood,
              ),
            ),
          ),
          if (message != null) ...[
            SizedBox(height: AppConstants.paddingLarge),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Small loading indicator for inline use
class SmallLoadingIndicator extends StatelessWidget {
  const SmallLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2.0,
        valueColor: AlwaysStoppedAnimation<Color>(
          AppConstants.rsScoreGood,
        ),
      ),
    );
  }
}
