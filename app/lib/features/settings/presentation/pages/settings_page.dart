import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authControllerProvider).session;
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      title: 'الإعدادات',
      subtitle: 'بيانات الجلسة الحالية ومعلومات إصدار التطبيق',
      currentRoute: AppRoutes.settings,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SurfaceCard(
                  backgroundColor: AppColors.surfaceBlue,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('بيانات الحساب الحالي', style: textTheme.titleLarge),
                      const SizedBox(height: 16),
                      DetailFieldRow(
                        icon: Icons.email_rounded,
                        label: 'البريد الإلكتروني',
                        value: (session?.email.isNotEmpty ?? false)
                            ? session!.email
                            : 'جلسة مستعادة من التخزين الآمن',
                      ),
                      DetailFieldRow(
                        icon: Icons.badge_rounded,
                        label: 'الدور الوظيفي',
                        value: AppFormatters.staffRoleLabel(
                          session?.role ?? '',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('عن النظام', style: textTheme.titleLarge),
                      const SizedBox(height: 16),
                      const DetailFieldRow(
                        icon: Icons.apartment_rounded,
                        label: 'النظام',
                        value: AppConstants.appName,
                      ),
                      const DetailFieldRow(
                        icon: Icons.school_rounded,
                        label: 'المؤسسة',
                        value: AppConstants.instituteName,
                      ),
                      const DetailFieldRow(
                        icon: Icons.info_outline_rounded,
                        label: 'إصدار التطبيق',
                        value: AppConstants.appVersion,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: AppColors.background,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    await ref.read(authControllerProvider.notifier).logout();
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('تسجيل الخروج'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
