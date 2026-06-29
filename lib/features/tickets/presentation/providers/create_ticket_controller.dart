import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/ticket_model.dart';
import 'ticket_providers.dart';

/// Drives the "Create Ticket" form's submit button: shows a spinner while
/// uploading/saving, and surfaces any error (e.g. network failure) to the UI.
class CreateTicketController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  CreateTicketController(this._ref) : super(const AsyncValue.data(null));

  Future<bool> submit({
    required String title,
    required String description,
    required TicketPriority priority,
    Uint8List? attachmentBytes,
    String? attachmentFileName,
  }) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() async {
     await _ref.read(ticketRepositoryProvider).createTicket(
            title: title,
            description: description,
            priority: priority,
            attachmentBytes: attachmentBytes,
            attachmentFileName: attachmentFileName,
          );
    });
    state = result;
    return !result.hasError;
  }
}

final createTicketControllerProvider =
    StateNotifierProvider.autoDispose<CreateTicketController, AsyncValue<void>>((ref) {
  return CreateTicketController(ref);
});