import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_providers.dart';

/// Holds the async state (loading / error / data) of a single auth action
/// like "sign in" or "sign up", so the login screen can show a spinner
/// and surface error messages without manual setState bookkeeping.
class AuthController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  AuthController(this._ref) : super(const AsyncValue.data(null));

  Future<void> signIn({required String email, required String password}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _ref.read(authRepositoryProvider).signIn(email: email, password: password);
    });
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _ref.read(authRepositoryProvider).signUp(
            email: email,
            password: password,
            fullName: fullName,
          );
    });
  }

  Future<void> signOut() async {
    await _ref.read(authRepositoryProvider).signOut();
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController(ref);
});
