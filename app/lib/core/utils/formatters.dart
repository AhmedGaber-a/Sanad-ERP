import 'package:intl/intl.dart';

/// Arabic date, number, and technical-code label formatters.
abstract final class AppFormatters {
  static String formatNumber(num value) {
    return NumberFormat.decimalPattern('ar').format(value);
  }

  static String formatPercent(num value) {
    return '${NumberFormat.decimalPattern('ar').format(value)}%';
  }

  static String formatDate(DateTime? date) {
    if (date == null) return '—';
    return DateFormat('yyyy/MM/dd', 'ar').format(date.toLocal());
  }

  static String formatDateTime(DateTime? date) {
    if (date == null) return '—';
    return DateFormat('yyyy/MM/dd - HH:mm', 'ar').format(date.toLocal());
  }

  static DateTime? parseIsoDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value.trim());
    }
    return null;
  }

  /// Translates staff roles returned by the API into Arabic labels.
  static String staffRoleLabel(String role) {
    switch (role.toUpperCase()) {
      case 'ADMIN':
        return 'مدير النظام';
      case 'REVIEWER':
        return 'مراجع مشاريع';
      case 'MODERATOR':
        return 'مشرف مجتمع';
      case 'STAFF':
        return 'موظف';
      default:
        return role.isEmpty ? 'غير محدد' : role;
    }
  }

  /// Translates project/case types into Arabic labels.
  static String projectTypeLabel(String type) {
    switch (type.toUpperCase()) {
      case 'SOLO':
        return 'فردي';
      case 'TEAM':
        return 'جماعي';
      default:
        return type;
    }
  }

  /// Translates submission/moderation/endorsement/ticket/case codes into Arabic.
  static String statusLabel(String code) {
    switch (code.toUpperCase()) {
      case 'PENDING':
        return 'بانتظار المراجعة';
      case 'APPROVED':
        return 'مقبول';
      case 'REJECTED':
        return 'مرفوض';
      case 'REMOVED':
        return 'محذوف';
      case 'PASSED':
        return 'ناجح';
      case 'FAILED':
        return 'لم يجتز';
      case 'EXAM_PENDING':
        return 'بانتظار الاختبار';
      case 'ISSUE':
        return 'توجد ملاحظة أمنية';
      case 'CORRECT':
        return 'قرار صحيح';
      case 'WRONG':
        return 'قرار خاطئ';
      case 'OPEN':
        return 'مفتوحة';
      case 'IN_PROGRESS':
        return 'قيد المعالجة';
      case 'CLOSED':
        return 'مغلقة';
      case 'RECEIVED':
        return 'تم الاستلام';
      case 'FILES_REVIEWED':
        return 'تمت مراجعة الملفات';
      case 'DEMO_CHECKED':
        return 'تم فحص العرض التجريبي';
      case 'SENT_TO_COMPANY':
        return 'أُرسلت للشركة';
      case 'COMPANY_REVIEWED':
        return 'راجعتها الشركة';
      case 'PUBLISHED':
        return 'منشور';
      case 'DRAFT':
        return 'مسودة';
      case 'OPERATIONAL':
        return 'يعمل بكفاءة';
      default:
        return code;
    }
  }
}
