-- TGX Gaming Zone: Supabase database setup
-- Run this whole script in Supabase Dashboard > SQL Editor.
-- Safe to run once on a new project.

create extension if not exists pgcrypto;

create table if not exists public.game_categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique check (char_length(name) between 1 and 70),
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin'))
);

alter table public.game_categories enable row level security;
alter table public.user_roles enable row level security;

-- SECURITY DEFINER avoids recursive RLS when checking the role table.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.user_roles
    where user_id = (select auth.uid()) and role = 'admin'
  );
$$;

revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

drop policy if exists "Categories are visible to everyone" on public.game_categories;
create policy "Categories are visible to everyone"
on public.game_categories for select
to anon, authenticated
using (true);

drop policy if exists "Admins can add categories" on public.game_categories;
create policy "Admins can add categories"
on public.game_categories for insert
to authenticated
with check (public.is_admin());

drop policy if exists "Admins can update categories" on public.game_categories;
create policy "Admins can update categories"
on public.game_categories for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "Admins can delete categories" on public.game_categories;
create policy "Admins can delete categories"
on public.game_categories for delete
to authenticated
using (public.is_admin());

-- A user can only read their own role. Role changes are performed by trusted
-- project owners in the SQL editor, never from the public website.
drop policy if exists "Users can read own role" on public.user_roles;
create policy "Users can read own role"
on public.user_roles for select
to authenticated
using (user_id = (select auth.uid()));

grant select on public.game_categories to anon, authenticated;
grant insert, update, delete on public.game_categories to authenticated;
grant select on public.user_roles to authenticated;

insert into public.game_categories (name, sort_order) values
  ('PC GAMES', 1),
  ('NINTENDO SWITCH GAMES', 2),
  ('PS2 GAMES', 3),
  ('PSP GAMES', 4),
  ('WII U GAMES', 5),
  ('3DS GAMES', 6),
  ('NDS GAMES', 7),
  ('GAMECUBE GAMES', 8),
  ('DREAMCAST GAMES', 9),
  ('GBA GAMES', 10),
  ('ANDROID GAMES', 11),
  ('macOS GAMES', 12)
on conflict (name) do nothing;

-- IMPORTANT: after creating your admin account in Supabase Authentication,
-- run the separate INSERT statement shown in SETUP.md with that user's UUID.
