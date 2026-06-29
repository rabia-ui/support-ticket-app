import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Single source of truth for the Supabase client instance.
/// Everything else (repositories) reads from this provider instead of
/// calling `Supabase.instance.client` directly — makes testing/mocking easy.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});
