import 'package:flutter/material.dart';

class ApiStateView extends StatelessWidget {
  const ApiStateView({
    super.key,
    required this.isLoading,
    required this.isEmpty,
    required this.child,
    this.errorMessage,
    this.onRetry,
    this.emptyMessage = 'No items available.',
    this.emptyIcon = Icons.inbox_outlined,
  });

  final bool isLoading;
  final bool isEmpty;
  final String? errorMessage;
  final Future<void> Function()? onRetry;
  final String emptyMessage;
  final IconData emptyIcon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (errorMessage != null && isEmpty) {
      return _MessageState(
        icon: Icons.cloud_off_outlined,
        message: errorMessage!,
        actionLabel: 'Try again',
        onAction: onRetry,
      );
    }
    if (isEmpty) {
      return _MessageState(icon: emptyIcon, message: emptyMessage);
    }
    return child;
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final Future<void> Function()? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (onAction != null) ...[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh),
                label: Text(actionLabel ?? 'Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
