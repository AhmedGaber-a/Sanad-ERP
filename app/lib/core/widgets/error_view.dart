import 'package:flutter/material.dart';

import '../config/app_constants.dart';
import '../theme/app_colors.dart';

/// Displays an Arabic error message or the "الميزة قيد التطوير" notice.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    this.onRetry,
    this.isInDevelopment = false,
  });

  final String message;
  final VoidCallback? onRetry;
  final bool isInDevelopment;

  @override
  Widget build(BuildContext context) {
    final inDev = isInDevelopment ||
        message.trim() == AppConstants.inDevelopmentMessage;

    final iconColor = inDev ? AppColors.info : AppColors.error;
    final iconBg = inDev ? AppColors.infoBg : AppColors.errorBg;
    final icon = inDev ? Icons.construction_rounded : Icons.error_outline_rounded;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.softShadow,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                  textAlign: TextAlign.center,
                ),
                if (inDev) ...[
                  const SizedBox(height: 8),
                  Text(
                    'هذه الوحدة متصلة بواجهة التطوير المستقبلية وسيتم تفعيل بياناتها فور نشر التحديث.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
                if (onRetry != null) ...[
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('إعادة المحاولة'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
