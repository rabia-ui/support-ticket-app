import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shimmer_loaders.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../tickets/presentation/providers/ticket_providers.dart';
import '../../../tickets/presentation/widgets/status_filter_chips.dart';
import '../../../tickets/presentation/widgets/ticket_card.dart';

/// Admin's home tab: every ticket in the system (RLS enforces this is only
/// reachable for actual admins), with search (bonus feature) and status
/// filtering, updating live as new tickets come in.
class AdminTicketsScreen extends ConsumerWidget {
  const AdminTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketsAsync = ref.watch(allTicketsStreamProvider);
    final filter = ref.watch(adminTicketsFilterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('All Tickets')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search tickets by title...',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
              ),
              onChanged: (value) => ref.read(adminTicketsSearchProvider.notifier).state = value,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          StatusFilterChips(
            selected: filter,
            onChanged: (value) => ref.read(adminTicketsFilterProvider.notifier).state = value,
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: ticketsAsync.when(
              loading: () => const ShimmerTicketList(),
              error: (err, st) => ErrorStateWidget(
                onRetry: () => ref.invalidate(allTicketsStreamProvider),
              ),
              data: (tickets) {
                if (tickets.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.inbox_outlined,
                    title: 'No tickets found',
                    message: 'No tickets match your current filters.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(allTicketsStreamProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: tickets.length,
                    itemBuilder: (context, index) {
                      final ticket = tickets[index];
                      return TicketCard(
                        ticket: ticket,
                        showRaisedBy: true,
                        onTap: () => context.push('/ticket/${ticket.id}'),
                      );
                    },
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
