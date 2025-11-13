import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Empty state widget
///
/// Displays when there's no data to show (e.g., empty search results,
/// no filter matches, etc.)
class EmptyState extends StatelessWidget {
  /// Message to display
  final String message;

  /// Optional title
  final String? title;

  /// Optional icon
  final IconData? icon;

  /// Optional action button
  final VoidCallback? onAction;

  /// Action button label
  final String? actionLabel;

  const EmptyState({
    super.key,
    required this.message,
    this.title,
    this.icon,
    this.onAction,
    this.actionLabel,
  });

  /// Factory constructor for empty search results
  factory EmptyState.search({String? query}) {
    return EmptyState(
      icon: Icons.search_off,
      message: query != null
          ? '\'$query\'에 대한 검색 결과가 없습니다.'
          : AppConstants.emptySearchResults,
    );
  }

  /// Factory constructor for empty filter results
  factory EmptyState.filter({VoidCallback? onReset}) {
    return EmptyState(
      icon: Icons.filter_list_off,
      message: AppConstants.emptyFilterResults,
      onAction: onReset,
      actionLabel: AppConstants.buttonReset,
    );
  }

  /// Factory constructor for no data
  factory EmptyState.noData({VoidCallback? onRetry}) {
    return EmptyState(
      icon: Icons.inbox_outlined,
      message: AppConstants.emptyDataMessage,
      onAction: onRetry,
      actionLabel: AppConstants.buttonRetry,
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
              icon ?? Icons.inbox_outlined,
              size: 80,
              color: AppConstants.textHint,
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
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppConstants.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            if (onAction != null && actionLabel != null) ...[
              SizedBox(height: AppConstants.paddingXLarge),
              OutlinedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Compact empty state for list views
class CompactEmptyState extends StatelessWidget {
  final String message;
  final IconData? icon;

  const CompactEmptyState({
    super.key,
    required this.message,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppConstants.paddingLarge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon ?? Icons.inbox_outlined,
            size: 48,
            color: AppConstants.textHint,
          ),
          SizedBox(height: AppConstants.paddingMedium),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppConstants.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
