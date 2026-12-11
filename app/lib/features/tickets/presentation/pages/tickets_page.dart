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
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/providers/students_providers.dart';
import '../../domain/entities/ticket.dart';
import '../providers/tickets_providers.dart';

class TicketsPage extends ConsumerWidget {
  const TicketsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      currentRoute: AppRoutes.tickets,
      actions: [
        IconButton(
          onPressed: () => ref.invalidate(ticketsListProvider),
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'تحديث',
        ),
      ],
      body: ticketsAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          message: error is Failure ? error.message : 'تعذر تحميل التذاكر',
          isInDevelopment: error is FeatureNotAvailableFailure,
          onRetry: () => ref.invalidate(ticketsListProvider),
        ),
        data: (tickets) {
          if (tickets.isEmpty) {
            return const EmptyView(
              title: 'لا توجد تذاكر مسجلة حالياً',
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
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceBlue,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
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
                      const SizedBox(height: 8),
                      Text(ticket.description!, style: textTheme.bodyMedium),
                    ],
                    const SizedBox(height: 8),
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
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final status in SupportTicket.allowedStatuses)
                          ChoiceChip(
                            label: Text(AppFormatters.statusLabel(status)),
                            selected: ticket.status.toUpperCase() == status,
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
    );
  }
}
