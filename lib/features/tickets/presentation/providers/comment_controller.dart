import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../presentation/providers/ticket_providers.dart';

/// Drives the "post reply" action on a ticket detail screen.
class CommentController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  CommentController(this._ref) : super(const AsyncValue.data(null));

  Future<bool> post({required String ticketId, required String comment}) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() async {
      await _ref.read(ticketRepositoryProvider).addComment(
            ticketId: ticketId,
            comment: comment,
          );
    });
    state = result;
    return !result.hasError;
  }
}

final commentControllerProvider =
    StateNotifierProvider.autoDispose<CommentController, AsyncValue<void>>((ref) {
  return CommentController(ref);
});
