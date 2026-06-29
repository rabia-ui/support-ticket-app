import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shimmer_loaders.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../providers/ticket_providers.dart';
import '../widgets/status_filter_chips.dart';
import '../widgets/ticket_card.dart';

/// The regular user's home tab: a realtime list of their own tickets,
/// filterable by status, with pull-to-refresh and a FAB to raise a new one.
class MyTicketsScreen extends ConsumerWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketsAsync = ref.watch(myTicketsStreamProvider);
    final filter = ref.watch(myTicketsFilterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Tickets')),
      body: Column(
        children: [
          const SizedBox(height: AppSpacing.sm),
          StatusFilterChips(
            selected: filter,
            onChanged: (value) => ref.read(myTicketsFilterProvider.notifier).state = value,
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: ticketsAsync.when(
              loading: () => const ShimmerTicketList(),
              error: (err, st) => ErrorStateWidget(
                onRetry: () => ref.invalidate(myTicketsStreamProvider),
              ),
              data: (tickets) {
                if (tickets.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.inbox_outlined,
                    title: filter == null ? 'No tickets yet' : 'No ${filter.label.toLowerCase()} tickets',
                    message: filter == null
                        ? 'Raise your first support ticket to get help from our team.'
                        : 'Try a different filter or create a new ticket.',
                    action: filter == null
                        ? ElevatedButton.icon(
                            onPressed: () => context.push('/create-ticket'),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('New Ticket'),
                          )
                        : null,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(myTicketsStreamProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: tickets.length,
                    itemBuilder: (context, index) {
                      final ticket = tickets[index];
                      return TicketCard(
                        ticket: ticket,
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/create-ticket'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Ticket'),
      ),
    );
  }
}
