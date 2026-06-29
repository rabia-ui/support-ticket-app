import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../data/ticket_repository.dart';
import '../../domain/ticket_model.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  return TicketRepository(ref.watch(supabaseClientProvider));
});

/// Currently selected status filter chip on the "My Tickets" screen.
/// null = "All".
final myTicketsFilterProvider = StateProvider<TicketStatus?>((ref) => null);

/// Realtime stream of the logged-in user's own tickets, filtered client-side
/// by the selected status chip. Using a stream (not a one-shot future) means
/// new tickets/status changes appear instantly without manual refresh.
final myTicketsStreamProvider = StreamProvider.autoDispose<List<Ticket>>((ref) {
  final user = ref.watch(supabaseClientProvider).auth.currentUser;
  if (user == null) return Stream.value([]);

  final filter = ref.watch(myTicketsFilterProvider);
  final stream = ref.watch(ticketRepositoryProvider).watchMyTickets(user.id);

  if (filter == null) return stream;
  return stream.map((tickets) => tickets.where((t) => t.status == filter).toList());
});

/// Status filter for the admin "All Tickets" screen.
final adminTicketsFilterProvider = StateProvider<TicketStatus?>((ref) => null);

/// Search query for the admin "All Tickets" screen (bonus: search functionality).
final adminTicketsSearchProvider = StateProvider<String>((ref) => '');

/// Realtime stream of ALL tickets (admin only — RLS blocks this for regular users).
final allTicketsStreamProvider = StreamProvider.autoDispose<List<Ticket>>((ref) {
  final filter = ref.watch(adminTicketsFilterProvider);
  final search = ref.watch(adminTicketsSearchProvider).trim().toLowerCase();
  final stream = ref.watch(ticketRepositoryProvider).watchAllTickets();

  return stream.map((tickets) {
    var result = tickets;
    if (filter != null) {
      result = result.where((t) => t.status == filter).toList();
    }
    if (search.isNotEmpty) {
      result = result.where((t) => t.title.toLowerCase().contains(search)).toList();
    }
    return result;
  });
});

/// Single ticket detail, re-fetched whenever [ticketId] changes.
final ticketDetailProvider =
    FutureProvider.autoDispose.family<Ticket, String>((ref, ticketId) async {
  return ref.watch(ticketRepositoryProvider).getTicketById(ticketId);
});

/// Realtime stream of comments on one ticket — powers the live "Add Reply" thread.
final ticketCommentsStreamProvider =
    StreamProvider.autoDispose.family((ref, String ticketId) {
  return ref.watch(ticketRepositoryProvider).watchComments(ticketId);
});
