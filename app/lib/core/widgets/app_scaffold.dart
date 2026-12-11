import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import '../config/app_constants.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';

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

class _NavGroup {
  const _NavGroup({
    required this.title,
    required this.items,
  });

  final String title;
  final List<_NavItem> items;
}

const List<_NavGroup> _erpNavGroups = [
  _NavGroup(
    title: 'المتابعة والمراجعة',
    items: [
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
    ],
  ),
  _NavGroup(
    title: 'المشاريع والشركات',
    items: [
      _NavItem(
        label: 'المشاريع العملية',
        route: AppRoutes.projects,
        icon: Icons.work_outline_rounded,
      ),
      _NavItem(
        label: 'الشركات والتقييم المهني',
        route: AppRoutes.companies,
        icon: Icons.business_rounded,
      ),
    ],
  ),
  _NavGroup(
    title: 'المجتمع والدعم',
    items: [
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
    ],
  ),
  _NavGroup(
    title: 'الأمان والإدارة',
    items: [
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
    ],
  ),
];

/// Responsive white RTL application scaffold with grouped desktop sidebar
/// and phone drawer navigation.
class AppScaffold extends ConsumerWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.currentRoute,
    required this.body,
    this.subtitle,
    this.actions,
    this.floatingActionButton,
  });

  final String title;
  final String currentRoute;
  final Widget body;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 880;
    final session = ref.watch(authControllerProvider).session;
    final textTheme = Theme.of(context).textTheme;

    if (isWide) {
      return Scaffold(
        backgroundColor: AppColors.background,
        floatingActionButton: floatingActionButton,
        body: Row(
          children: [
            Container(
              width: 276,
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
                  Container(
                    height: 68,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      border: Border(
                        bottom: BorderSide(color: AppColors.border),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: textTheme.titleLarge,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (subtitle != null && subtitle!.isNotEmpty)
                                Text(
                                  subtitle!,
                                  style: textTheme.labelSmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                        if (session != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceBlue,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.verified_user_rounded,
                                  size: 15,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  AppFormatters.staffRoleLabel(session.role),
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (actions != null) ...actions!,
                      ],
                    ),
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

class _SidebarContent extends ConsumerWidget {
  const _SidebarContent({
    required this.currentRoute,
    this.closeDrawerOnTap = false,
  });

  final String currentRoute;
  final bool closeDrawerOnTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final session = ref.watch(authControllerProvider).session;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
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
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (var g = 0; g < _erpNavGroups.length; g++) ...[
                  if (g > 0) const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
                    child: Text(
                      _erpNavGroups[g].title,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  for (final item in _erpNavGroups[g].items) ...[
                    _SidebarNavTile(
                      item: item,
                      selected: currentRoute == item.route ||
                          (item.route != AppRoutes.dashboard &&
                              currentRoute.startsWith('${item.route}/')),
                      closeDrawerOnTap: closeDrawerOnTap,
                    ),
                    const SizedBox(height: 3),
                  ],
                ],
              ],
            ),
          ),
          if (session != null)
            Material(
              color: AppColors.surfaceBlue,
              child: InkWell(
                onTap: () {
                  if (closeDrawerOnTap) {
                    Navigator.of(context).pop();
                  }
                  if (currentRoute != AppRoutes.settings) {
                    context.go(AppRoutes.settings);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: AppColors.infoBg,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.badge_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppFormatters.staffRoleLabel(session.role),
                              style: textTheme.labelLarge?.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            if (session.email.isNotEmpty)
                              Text(
                                session.email,
                                style: textTheme.labelSmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.settings_rounded,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SidebarNavTile extends StatelessWidget {
  const _SidebarNavTile({
    required this.item,
    required this.selected,
    required this.closeDrawerOnTap,
  });

  final _NavItem item;
  final bool selected;
  final bool closeDrawerOnTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? AppColors.surfaceBlue : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (closeDrawerOnTap) {
            Navigator.of(context).pop();
          }
          if (!selected) {
            context.go(item.route);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 3,
                height: 20,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 9),
              Icon(
                item.icon,
                size: 20,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.label,
                  style: textTheme.bodyMedium?.copyWith(
                    color: selected ? AppColors.primary : AppColors.textPrimary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
