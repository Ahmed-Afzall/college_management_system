import 'package:flutter/material.dart';

enum AppStateType { loading, empty, error }

class AppStateCard extends StatelessWidget {
  const AppStateCard.loading({
    this.title = 'Loading',
    this.message = 'Please wait while we get everything ready.',
    super.key,
  }) : type = AppStateType.loading,
       onRetry = null;

  const AppStateCard.empty({
    required this.title,
    required this.message,
    super.key,
  }) : type = AppStateType.empty,
       onRetry = null;

  const AppStateCard.error({
    required this.title,
    required this.message,
    this.onRetry,
    super.key,
  }) : type = AppStateType.error;

  final AppStateType type;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final IconData icon = switch (type) {
      AppStateType.loading => Icons.hourglass_top_rounded,
      AppStateType.empty => Icons.inbox_outlined,
      AppStateType.error => Icons.error_outline_rounded,
    };
    final Color containerColor = type == AppStateType.error
        ? colors.errorContainer
        : colors.primaryContainer;
    final Color foregroundColor = type == AppStateType.error
        ? colors.onErrorContainer
        : colors.onPrimaryContainer;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (type == AppStateType.loading)
              SizedBox(
                height: 38,
                width: 38,
                child: CircularProgressIndicator(
                  color: colors.primary,
                  strokeWidth: 3,
                ),
              )
            else
              CircleAvatar(
                radius: 26,
                backgroundColor: containerColor,
                foregroundColor: foregroundColor,
                child: Icon(icon, size: 28),
              ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            if (onRetry != null) ...<Widget>[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
