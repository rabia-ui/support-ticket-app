import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/utils/app_constants.dart';
import '../domain/profile_model.dart';

/// Wraps all authentication-related Supabase calls.
///
/// Why a repository at all? The UI/state-management layer should never
/// call `Supabase.instance.client` directly — if we ever swap auth
/// providers, only this file changes, nothing else.
class AuthRepository {
  final SupabaseClient _client;

  AuthRepository(this._client);

  /// Currently logged in user, or null if signed out.
  User? get currentUser => _client.auth.currentUser;

  /// Fires on every login/logout/token refresh — used to drive app-wide
  /// "am I logged in" state reactively.
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName}, // picked up by our DB trigger
    );
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Fetches the full profile row (with role) for the logged in user.
  Future<Profile?> getCurrentProfile() async {
    final user = currentUser;
    if (user == null) return null;

    final response = await _client
        .from(AppConstants.profilesTable)
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (response == null) return null;
    return Profile.fromJson(response);
  }
}
