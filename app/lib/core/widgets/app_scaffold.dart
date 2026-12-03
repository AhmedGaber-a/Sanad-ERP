import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../config/app_constants.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';

class _NavItem {
  const _NavItem({
    required this.label,
    required this.route,
    required this.icon,
  });

  final String label;
  final String route;
  final IconData icon;
}

const List<_NavItem> _erpNavItems = [
  _NavItem(
    label: 'لوحة التحكم',
    route: AppRoutes.dashboard,
    icon: Icons.dashboard_rounded,
  ),
  _NavItem(
    label: 'التسليمات',
    route: AppRoutes.submissions,
    icon: Icons.assignment_turned_in_rounded,
  ),
  _NavItem(
    label: 'الطلاب',
    route: AppRoutes.students,
    icon: Icons.groups_rounded,
  ),
  _NavItem(
    label: 'المشاريع العملية',
    route: AppRoutes.projects,
    icon: Icons.work_outline_rounded,
  ),
  _NavItem(
    label: 'الشركات الشريكة',
    route: AppRoutes.companies,
    icon: Icons.business_rounded,
  ),
  _NavItem(
    label: 'إشراف المجتمع',
    route: AppRoutes.community,
    icon: Icons.forum_rounded,
  ),
  _NavItem(
    label: 'تبادل المهارات',
    route: AppRoutes.peers,
    icon: Icons.handshake_rounded,
  ),
  _NavItem(
    label: 'التذاكر',
    route: AppRoutes.tickets,
    icon: Icons.support_agent_rounded,
  ),
  _NavItem(
    label: 'الفحص الأمني',
    route: AppRoutes.securityReview,
    icon: Icons.verified_user_rounded,
  ),
  _NavItem(
    label: 'الصلاحيات',
    route: AppRoutes.permissions,
    icon: Icons.admin_panel_settings_rounded,
  ),
  _NavItem(
    label: 'سجل التدقيق',
    route: AppRoutes.audit,
    icon: Icons.history_rounded,
  ),
  _NavItem(
    label: 'الإعدادات',
    route: AppRoutes.settings,
    icon: Icons.settings_rounded,
  ),
];

/// Responsive white RTL application scaffold with persistent desktop sidebar
/// and phone drawer navigation.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.currentRoute,
    required this.body,
    this.actions,
    this.floatingActionButton,
  });

  final String title;
  final String currentRoute;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 880;

    if (isWide) {
      return Scaffold(
        backgroundColor: AppColors.background,
        floatingActionButton: floatingActionButton,
        body: Row(
          children: [
            Container(
              width: 264,
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border(
                  left: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: _SidebarContent(currentRoute: currentRoute),
            ),
            Expanded(
              child: Column(
                children: [
                  AppBar(
                    automaticallyImplyLeading: false,
                    title: Text(title),
                    actions: actions,
                  ),
                  Expanded(
                    child: Container(
                      color: AppColors.background,
                      child: body,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: floatingActionButton,
      appBar: AppBar(
        title: Text(title),
        actions: actions,
      ),
      drawer: Drawer(
        child: SafeArea(
          child: _SidebarContent(
            currentRoute: currentRoute,
            closeDrawerOnTap: true,
          ),
        ),
      ),
      body: body,
    );
  }
}

class _SidebarContent extends StatelessWidget {
  const _SidebarContent({
    required this.currentRoute,
    this.closeDrawerOnTap = false,
  });

  final String currentRoute;
  final bool closeDrawerOnTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            decoration: BoxDecoration(
              color: AppColors.background,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceBlue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.apartment_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppConstants.appName,
                        style: textTheme.titleSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  AppConstants.instituteName,
                  style: textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _erpNavItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final item = _erpNavItems[index];
                final selected = currentRoute == item.route ||
                    (item.route != AppRoutes.dashboard &&
                        currentRoute.startsWith('${item.route}/'));

                return Material(
                  color: selected ? AppColors.surfaceBlue : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      if (closeDrawerOnTap) {
                        Navigator.of(context).pop();
                      }
                      if (currentRoute != item.route) {
                        context.go(item.route);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            item.icon,
                            size: 20,
                            color: selected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item.label,
                              style: textTheme.bodyMedium?.copyWith(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
