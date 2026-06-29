import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../data/auth_repository.dart';
import '../../domain/profile_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider));
});

/// Streams every auth change (login, logout, token refresh). The router
/// listens to this to decide whether to show the login screen or the home screen.
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// The logged-in user's profile row (contains their role: user/admin).
/// Re-fetches whenever the auth state changes (e.g. after login).
final currentProfileProvider = FutureProvider<Profile?>((ref) async {
  // Re-run this provider whenever auth state changes.
  ref.watch(authStateProvider);
  return ref.watch(authRepositoryProvider).getCurrentProfile();
});

/// Convenience bool: is the current user an admin? Defaults to false
/// while loading or if not logged in, so UI can branch safely.
final isAdminProvider = Provider<bool>((ref) {
  final profile = ref.watch(currentProfileProvider).valueOrNull;
  return profile?.isAdmin ?? false;
});
