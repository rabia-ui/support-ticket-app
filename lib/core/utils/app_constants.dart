/// App-wide constants.
///
/// IMPORTANT: Replace the two values below with YOUR Supabase project's
/// credentials. You can find them in:
/// Supabase Dashboard → Project Settings → API
class AppConstants {
  AppConstants._();

  /// Your Supabase project URL, e.g. https://abcdefgh.supabase.co
  static const String supabaseUrl = 'https://hpfwlehgmtfsyhugalvc.supabase.co';

  /// Your Supabase "anon public" key (safe to embed in client apps —
  /// Row Level Security policies protect your data, not this key).
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhwZndsZWhnbXRmc3lodWdhbHZjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODI1NDI1NjQsImV4cCI6MjA5ODExODU2NH0.40lDwLaCt02QOZLo_3bF-wSBaLb2wbBuRFvqUB6WWhE';

  /// Storage bucket name used for ticket attachments.
  static const String attachmentsBucket = 'ticket-attachments';

  // Table names — kept as constants so a typo becomes a compile-time
  // search-and-replace instead of a silent runtime bug.
  static const String profilesTable = 'profiles';
  static const String ticketsTable = 'tickets';
  static const String commentsTable = 'ticket_comments';
}
