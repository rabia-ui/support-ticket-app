import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../tickets/domain/ticket_model.dart';
import '../../../tickets/presentation/providers/ticket_providers.dart';

/// Drives the admin "change status" dropdown on the ticket detail screen.
class AdminTicketController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  AdminTicketController(this._ref) : super(const AsyncValue.data(null));

  Future<bool> updateStatus({required String ticketId, required TicketStatus status}) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() async {
      await _ref.read(ticketRepositoryProvider).updateTicketStatus(ticketId, status);
    });
    state = result;
    return !result.hasError;
  }
}

final adminTicketControllerProvider =
    StateNotifierProvider.autoDispose<AdminTicketController, AsyncValue<void>>((ref) {
  return AdminTicketController(ref);
});
