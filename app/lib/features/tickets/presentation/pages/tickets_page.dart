import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/providers/students_providers.dart';
import '../../domain/entities/ticket.dart';
import '../providers/tickets_providers.dart';

class TicketsPage extends ConsumerStatefulWidget {
  const TicketsPage({super.key});

  @override
  ConsumerState<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends ConsumerState<TicketsPage> {
  String _statusFilter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final ticketsAsync = ref.watch(ticketsListProvider);
    final students =
        ref.watch(studentsDirectoryProvider).valueOrNull ?? const [];
    final studentsById = <String, StudentSummary>{
      for (final s in students) s.id: s,
    };
    final isBusy = ref.watch(ticketUpdatingProvider);
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      title: 'تذاكر الدعم والشكاوى',
      subtitle: 'متابعة تذاكر الطلاب وتحديث حالة المعالجة',
      currentRoute: AppRoutes.tickets,
      actions: [
        IconButton(
          onPressed: () => ref.invalidate(ticketsListProvider),
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'تحديث',
        ),
      ],
      body: Column(
        children: [
          PageToolbar(
            title: 'سجل التذاكر',
            countLabel: ticketsAsync.maybeWhen(
              data: (all) =>
                  'الإجمالي: ${AppFormatters.formatNumber(all.length)}',
              orElse: () => null,
            ),
            bottom: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('الكل'),
                  selected: _statusFilter == 'ALL',
                  onSelected: (_) => setState(() => _statusFilter = 'ALL'),
                ),
                for (final st in SupportTicket.allowedStatuses)
                  ChoiceChip(
                    label: Text(AppFormatters.statusLabel(st)),
                    selected: _statusFilter == st,
                    onSelected: (_) => setState(() => _statusFilter = st),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ticketsAsync.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                message:
                    error is Failure ? error.message : 'تعذر تحميل التذاكر',
                isInDevelopment: error is FeatureNotAvailableFailure,
                onRetry: () => ref.invalidate(ticketsListProvider),
              ),
              data: (rawTickets) {
                final tickets = _statusFilter == 'ALL'
                    ? rawTickets
                    : rawTickets
                        .where((t) => t.status.toUpperCase() == _statusFilter)
                        .toList();
                if (tickets.isEmpty) {
                  return const EmptyView(
                    title: 'لا توجد تذاكر مطابقة للتصفية الحالية',
                    icon: Icons.support_agent_rounded,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: tickets.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final ticket = tickets[index];
                    final student = ticket.studentId != null
                        ? studentsById[ticket.studentId!]
                        : null;
                    return SurfaceCard(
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
                                  Icons.support_agent_rounded,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  ticket.subject,
                                  style: textTheme.titleMedium,
                                ),
                              ),
                              StatusBadge(code: ticket.status),
                            ],
                          ),
                          if (ticket.description != null &&
                              ticket.description!.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              ticket.description!,
                              style: textTheme.bodyMedium,
                            ),
                          ],
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 12,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (student != null)
                                Text(
                                  'الطالب: ${student.fullName} (${student.email})',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                )
                              else if (ticket.studentId != null &&
                                  ticket.studentId!.isNotEmpty)
                                Text(
                                  'الطالب: ${ticket.studentId}',
                                  style: textTheme.bodySmall,
                                ),
                              if (ticket.studentEmail != null &&
                                  ticket.studentEmail!.isNotEmpty)
                                Text(
                                  'البريد: ${ticket.studentEmail}',
                                  style: textTheme.bodySmall,
                                ),
                              Text(
                                'التاريخ: ${AppFormatters.formatDateTime(ticket.createdAt)}',
                                style: textTheme.bodySmall,
                              ),
                              if (ticket.studentId != null &&
                                  ticket.studentId!.isNotEmpty)
                                TextButton.icon(
                                  onPressed: () => context.push(
                                    AppRoutes.studentDetails(ticket.studentId!),
                                  ),
                                  icon: const Icon(
                                    Icons.person_search_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('ملف الطالب'),
                                ),
                            ],
                          ),
                          const Divider(height: 22),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text('تحديث الحالة:', style: textTheme.labelMedium),
                              for (final status in SupportTicket.allowedStatuses)
                                ChoiceChip(
                                  label: Text(AppFormatters.statusLabel(status)),
                                  selected:
                                      ticket.status.toUpperCase() == status,
                                  onSelected: isBusy ||
                                          ticket.status.toUpperCase() == status
                                      ? null
                                      : (_) async {
                                          final (_, msg) = await ref
                                              .read(ticketActionsProvider)
                                              .updateStatus(
                                                id: ticket.id,
                                                status: status,
                                              );
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(content: Text(msg)),
                                            );
                                          }
                                        },
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
