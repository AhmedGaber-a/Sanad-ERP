import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/formatters.dart';

enum StatusTone { success, warning, error, info }

/// Soft light pill badge for statuses, translating technical codes into Arabic.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.code,
    this.customLabel,
    this.tone,
  });

  final String code;
  final String? customLabel;
  final StatusTone? tone;

  @override
  Widget build(BuildContext context) {
    final resolvedTone = tone ?? _inferTone(code);
    final (fg, bg) = switch (resolvedTone) {
      StatusTone.success => (AppColors.success, AppColors.successBg),
      StatusTone.warning => (AppColors.warning, AppColors.warningBg),
      StatusTone.error => (AppColors.error, AppColors.errorBg),
      StatusTone.info => (AppColors.info, AppColors.infoBg),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        customLabel ?? AppFormatters.statusLabel(code),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }

  static StatusTone _inferTone(String code) {
    switch (code.toUpperCase()) {
      case 'APPROVED':
      case 'PASSED':
      case 'CORRECT':
      case 'PUBLISHED':
      case 'OPERATIONAL':
      case 'CLOSED':
        return StatusTone.success;
      case 'PENDING':
      case 'EXAM_PENDING':
      case 'RECEIVED':
      case 'DRAFT':
        return StatusTone.warning;
      case 'REJECTED':
      case 'REMOVED':
      case 'FAILED':
      case 'ISSUE':
      case 'WRONG':
        return StatusTone.error;
      default:
        return StatusTone.info;
    }
  }
}
