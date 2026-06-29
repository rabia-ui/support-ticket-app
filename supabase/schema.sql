-- ============================================================
-- Support Ticket Management App — Supabase Schema
-- ============================================================
-- HOW TO RUN THIS FILE:
-- 1. Go to your Supabase project dashboard
-- 2. Click "SQL Editor" in the left sidebar
-- 3. Click "New query"
-- 4. Paste this ENTIRE file
-- 5. Click "Run" (bottom right)
-- It is safe to run this file multiple times (uses IF NOT EXISTS / DROP IF EXISTS).
-- ============================================================

-- ------------------------------------------------------------
-- 1. EXTENSIONS
-- ------------------------------------------------------------
create extension if not exists "uuid-ossp";

-- ------------------------------------------------------------
-- 2. TABLES
-- ------------------------------------------------------------

-- profiles: one row per signed-up user, extends Supabase's built-in auth.users.
-- We can't add custom columns (like "role") directly to auth.users, so we
-- mirror each user into our own "profiles" table instead.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  full_name text,
  role text not null default 'user' check (role in ('user', 'admin')),
  created_at timestamptz not null default now()
);

-- tickets: one row per support ticket raised by a user.
create table if not exists public.tickets (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  description text not null,
  priority text not null default 'medium' check (priority in ('low', 'medium', 'high')),
  status text not null default 'pending' check (status in ('pending', 'in_progress', 'resolved')),
  attachment_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ticket_comments: replies/comments on a ticket (mainly used by admins).
create table if not exists public.ticket_comments (
  id uuid primary key default uuid_generate_v4(),
  ticket_id uuid not null references public.tickets(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  comment text not null,
  created_at timestamptz not null default now()
);

-- Indexes for common queries (filtering by user, status, ticket).
create index if not exists idx_tickets_user_id on public.tickets(user_id);
create index if not exists idx_tickets_status on public.tickets(status);
create index if not exists idx_comments_ticket_id on public.ticket_comments(ticket_id);

-- ------------------------------------------------------------
-- 3. AUTO-CREATE PROFILE ON SIGNUP
-- ------------------------------------------------------------
-- Whenever a new user signs up via Supabase Auth, automatically create
-- a matching row in "profiles" so we always have a place to store their role.
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, full_name, role)
  values (
    new.id,
    new.email,
    new.raw_user_meta_data->>'full_name',
    coalesce(new.raw_user_meta_data->>'role', 'user')
  );
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ------------------------------------------------------------
-- 4. AUTO-UPDATE "updated_at" ON TICKETS
-- ------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists on_ticket_updated on public.tickets;
create trigger on_ticket_updated
  before update on public.tickets
  for each row execute function public.set_updated_at();

-- ------------------------------------------------------------
-- 5. ROW LEVEL SECURITY (RLS)
-- ------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.tickets enable row level security;
alter table public.ticket_comments enable row level security;

-- Helper function: is the currently logged-in user an admin?
-- (security definer lets it read profiles even though RLS is on)
create or replace function public.is_admin()
returns boolean as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$ language sql security definer stable;

-- ---------- PROFILES POLICIES ----------
drop policy if exists "Users can view own profile" on public.profiles;
create policy "Users can view own profile"
  on public.profiles for select
  using (auth.uid() = id);

drop policy if exists "Admins can view all profiles" on public.profiles;
create policy "Admins can view all profiles"
  on public.profiles for select
  using (public.is_admin());

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id);

-- ---------- TICKETS POLICIES ----------
drop policy if exists "Users can view own tickets" on public.tickets;
create policy "Users can view own tickets"
  on public.tickets for select
  using (auth.uid() = user_id);

drop policy if exists "Admins can view all tickets" on public.tickets;
create policy "Admins can view all tickets"
  on public.tickets for select
  using (public.is_admin());

drop policy if exists "Users can create own tickets" on public.tickets;
create policy "Users can create own tickets"
  on public.tickets for insert
  with check (auth.uid() = user_id);

drop policy if exists "Admins can update any ticket" on public.tickets;
create policy "Admins can update any ticket"
  on public.tickets for update
  using (public.is_admin());

drop policy if exists "Users can update own pending tickets" on public.tickets;
create policy "Users can update own pending tickets"
  on public.tickets for update
  using (auth.uid() = user_id and status = 'pending');

-- ---------- TICKET_COMMENTS POLICIES ----------
drop policy if exists "Users can view comments on own tickets" on public.ticket_comments;
create policy "Users can view comments on own tickets"
  on public.ticket_comments for select
  using (
    exists (
      select 1 from public.tickets
      where tickets.id = ticket_comments.ticket_id
      and tickets.user_id = auth.uid()
    )
  );

drop policy if exists "Admins can view all comments" on public.ticket_comments;
create policy "Admins can view all comments"
  on public.ticket_comments for select
  using (public.is_admin());

drop policy if exists "Admins can insert comments" on public.ticket_comments;
create policy "Admins can insert comments"
  on public.ticket_comments for insert
  with check (public.is_admin());

drop policy if exists "Users can insert comments on own tickets" on public.ticket_comments;
create policy "Users can insert comments on own tickets"
  on public.ticket_comments for insert
  with check (
    auth.uid() = user_id and
    exists (
      select 1 from public.tickets
      where tickets.id = ticket_comments.ticket_id
      and tickets.user_id = auth.uid()
    )
  );

-- ------------------------------------------------------------
-- 6. STORAGE BUCKET FOR ATTACHMENTS
-- ------------------------------------------------------------
insert into storage.buckets (id, name, public)
values ('ticket-attachments', 'ticket-attachments', true)
on conflict (id) do nothing;

-- Anyone signed in can upload to their own folder: {user_id}/filename.jpg
drop policy if exists "Users can upload own attachments" on storage.objects;
create policy "Users can upload own attachments"
  on storage.objects for insert
  with check (
    bucket_id = 'ticket-attachments' and
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Public read since the bucket is public (simplifies displaying images)
drop policy if exists "Public can view attachments" on storage.objects;
create policy "Public can view attachments"
  on storage.objects for select
  using (bucket_id = 'ticket-attachments');

drop policy if exists "Users can delete own attachments" on storage.objects;
create policy "Users can delete own attachments"
  on storage.objects for delete
  using (
    bucket_id = 'ticket-attachments' and
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- ------------------------------------------------------------
-- 7. ENABLE REALTIME (for bonus points: live ticket updates)
-- ------------------------------------------------------------
alter publication supabase_realtime add table public.tickets;
alter publication supabase_realtime add table public.ticket_comments;

-- ============================================================
-- DONE. Next steps:
-- 1. Create a test admin user by signing up normally, then run:
--    update public.profiles set role = 'admin' where email = 'admin@example.com';
-- 2. See README.md for app setup instructions.
-- ============================================================