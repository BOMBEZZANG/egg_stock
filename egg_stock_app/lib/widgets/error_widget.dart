import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Error display widget with retry functionality
///
/// Shows an error icon, message, and optional retry button.
/// Used throughout the app for error states.
class AppErrorWidget extends StatelessWidget {
  /// Error message to display
  final String message;

  /// Optional error title (defaults to generic error)
  final String? title;

  /// Optional retry callback
  final VoidCallback? onRetry;

  /// Optional custom icon
  final IconData? icon;

  const AppErrorWidget({
    super.key,
    required this.message,
    this.title,
    this.onRetry,
    this.icon,
  });

  /// Factory constructor for network errors
  factory AppErrorWidget.network({VoidCallback? onRetry}) {
    return AppErrorWidget(
      title: AppConstants.errorNetworkTitle,
      message: AppConstants.errorNetworkMessage,
      icon: Icons.wifi_off,
      onRetry: onRetry,
    );
  }

  /// Factory constructor for data errors
  factory AppErrorWidget.data({VoidCallback? onRetry}) {
    return AppErrorWidget(
      title: AppConstants.errorDataTitle,
      message: AppConstants.errorDataMessage,
      icon: Icons.error_outline,
      onRetry: onRetry,
    );
  }

  /// Factory constructor for unknown errors
  factory AppErrorWidget.unknown({VoidCallback? onRetry}) {
    return AppErrorWidget(
      title: AppConstants.errorUnknownTitle,
      message: AppConstants.errorUnknownMessage,
      icon: Icons.error_outline,
      onRetry: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingXLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon ?? Icons.error_outline,
              size: 64,
              color: AppConstants.errorColor,
            ),
            SizedBox(height: AppConstants.paddingLarge),
            if (title != null) ...[
              Text(
                title!,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppConstants.textPrimary,
                    ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppConstants.paddingSmall),
            ],
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              SizedBox(height: AppConstants.paddingXLarge),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text(AppConstants.buttonRetry),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.rsScoreGood,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Inline error widget for smaller error displays
class InlineErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const InlineErrorWidget({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppConstants.paddingLarge),
      decoration: BoxDecoration(
        color: AppConstants.errorColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(
          color: AppConstants.errorColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: AppConstants.errorColor,
            size: AppConstants.iconSizeMedium,
          ),
          SizedBox(width: AppConstants.paddingMedium),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppConstants.errorColor,
                  ),
            ),
          ),
          if (onRetry != null) ...[
            SizedBox(width: AppConstants.paddingMedium),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: onRetry,
              color: AppConstants.errorColor,
              iconSize: AppConstants.iconSizeMedium,
            ),
          ],
        ],
      ),
    );
  }
}
