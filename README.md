# Support Ticket Management App

A Flutter + Supabase support ticket system with user and admin roles, built with clean architecture and Riverpod state management.

## Features

**User**
- Sign up / login (Supabase Auth)
- Create tickets with title, description, priority, optional image attachment
- View own tickets, filter by status, pull-to-refresh
- Realtime updates — ticket status changes appear instantly
- Reply/comment on own tickets

**Admin**
- View all tickets from every user
- Search tickets by title
- Filter by status
- Update ticket status (Pending → In Progress → Resolved)
- Reply to any ticket

**Engineering**
- Clean architecture: `data` (Supabase calls) → `domain` (models) → `presentation` (UI + Riverpod providers), per feature
- Riverpod for state management (StreamProvider for realtime, StateNotifier for form/action state)
- Row Level Security on every table — users can only ever see their own data at the database level, not just hidden in the UI
- Shimmer loading skeletons, empty states, error states with retry
- Form validation throughout

## Project Structure

```
lib/
  core/                    # Shared: theme, router, reusable widgets, constants
  features/
    auth/                  # Login, signup, profile, auth state
    tickets/               # Ticket models, repository, user-facing screens
    admin/                 # Admin-only screens and controllers
supabase/
  schema.sql               # Full DB schema + RLS policies + storage setup
```

## Setup Instructions

### 1. Create a Supabase project
1. Go to [supabase.com](https://supabase.com) → New Project
2. Save your **Project URL** and **anon public key** from Project Settings → API

### 2. Run the database schema
1. In your Supabase dashboard, open **SQL Editor → New query**
2. Paste the entire contents of `supabase/schema.sql`
3. Click **Run**

This creates the `profiles`, `tickets`, and `ticket_comments` tables, all RLS policies, the storage bucket for attachments, and enables realtime.

### 3. Configure the Flutter app
Open `lib/core/utils/app_constants.dart` and replace the two placeholder values:

```dart
static const String supabaseUrl = 'YOUR_SUPABASE_URL';
static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
```

### 4. Install dependencies and run
```bash
flutter pub get
flutter run
```

### 5. Create a test admin user
1. Sign up normally in the app with an email (e.g. `admin@example.com`)
2. In Supabase SQL Editor, run:
```sql
update public.profiles set role = 'admin' where email = 'admin@example.com';
```
3. Sign out and back in — you'll now see the Admin dashboard instead of the regular user view.

## Test Credentials

> Fill these in after you've created your own test accounts, before submitting.

| Role  | Email | Password |
|-------|-------|----------|
| User | rabia@zulfi.com | 123456 |
| Admin | admin@test.com | 098765 |

## Database Schema Overview

- **profiles** — mirrors `auth.users`, adds a `role` column (`user`/`admin`). Auto-created on signup via a Postgres trigger.
- **tickets** — `title`, `description`, `priority`, `status`, `attachment_url`, owned by `user_id`.
- **ticket_comments** — replies on a ticket, linked to both the ticket and the commenting user.

All three tables have RLS enabled: regular users can only read/write their own rows; admins (checked via a `is_admin()` SQL function) can read/write everything.

## Notes

- Storage bucket `ticket-attachments` is public-read so attachment images load directly via URL, but uploads are restricted to each user's own folder (`{user_id}/...`) by RLS.
- Realtime is enabled on `tickets` and `ticket_comments` — both the ticket list and the comment thread update live with no manual refresh needed.
