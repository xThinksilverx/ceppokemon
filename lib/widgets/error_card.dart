// lib/widgets/error_card.dart

import 'package:flutter/material.dart';

import '../services/api_service.dart';

class ErrorCard extends StatelessWidget {
  final String message;
  final ApiErrorType? errorType;
  final VoidCallback? onRetry;

  const ErrorCard({
    super.key,
    required this.message,
    this.errorType,
    this.onRetry,
  });

  IconData get _icon {
    switch (errorType) {
      case ApiErrorType.timeout:
        return Icons.timer_off_outlined;
      case ApiErrorType.noConnection:
        return Icons.wifi_off_rounded;
      case ApiErrorType.serverError:
        return Icons.cloud_off_outlined;
      case ApiErrorType.notFound:
        return Icons.search_off_rounded;
      default:
        return Icons.error_outline_rounded;
    }
  }

  Color _color(BuildContext context) {
    switch (errorType) {
      case ApiErrorType.noConnection:
        return Colors.orange.shade700;
      case ApiErrorType.serverError:
        return Colors.red.shade700;
      default:
        return Theme.of(context).colorScheme.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color(context);
    return Card(
      color: color.withOpacity(0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withOpacity(0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(_icon, color: color, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  if (onRetry != null) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: onRetry,
                      icon: Icon(Icons.refresh, size: 16, color: color),
                      label: Text('Tentar novamente',
                          style: TextStyle(color: color)),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}