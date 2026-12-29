-- TGX Gaming Zone — fresh Supabase schema
-- Run this in Supabase SQL Editor on a NEW project (or after reviewing conflicts).
-- Uses Supabase Auth. Never store plaintext passwords in these tables.

create extension if not exists pgcrypto;

create table if not exists public.game_categories (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null unique,
  icon text not null default '🎮',
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.games (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.game_categories(id) on delete cascade,
  title text not null,
  description text,
  cover_image_url text,
  details_url text,
  sort_order integer not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (category_id, title)
);

-- Roles are granted by a trusted project owner in SQL; users cannot self-promote.
create table if not exists public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin')),
  created_at timestamptz not null default now()
);

create index if not exists games_category_sort_idx
  on public.games(category_id, sort_order, title);
create index if not exists games_title_search_idx
  on public.games using gin (to_tsvector('simple', title));

create or replace function public.tgx_is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.user_roles r
    where r.user_id = (select auth.uid()) and r.role = 'admin'
  );
$$;

create or replace function public.tgx_set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists games_set_updated_at on public.games;
create trigger games_set_updated_at
before update on public.games
for each row execute function public.tgx_set_updated_at();

alter table public.game_categories enable row level security;
alter table public.games enable row level security;
alter table public.user_roles enable row level security;

drop policy if exists "Published categories are readable" on public.game_categories;
create policy "Published categories are readable"
on public.game_categories for select to anon, authenticated
using (true);

drop policy if exists "Admins manage categories" on public.game_categories;
create policy "Admins manage categories"
on public.game_categories for all to authenticated
using ((select public.tgx_is_admin()))
with check ((select public.tgx_is_admin()));

drop policy if exists "Published games are readable" on public.games;
create policy "Published games are readable"
on public.games for select to anon, authenticated
using (is_published = true or (select public.tgx_is_admin()));

drop policy if exists "Admins manage games" on public.games;
create policy "Admins manage games"
on public.games for all to authenticated
using ((select public.tgx_is_admin()))
with check ((select public.tgx_is_admin()));

drop policy if exists "Users can read their own role" on public.user_roles;
create policy "Users can read their own role"
on public.user_roles for select to authenticated
using (user_id = (select auth.uid()));

-- No client INSERT/UPDATE/DELETE policy exists for user_roles by design.
-- Grant admin after creating the user in Supabase Authentication > Users:
-- insert into public.user_roles (user_id, role)
-- values ('PASTE_AUTH_USER_UUID_HERE', 'admin')
-- on conflict (user_id) do update set role = excluded.role;

insert into public.game_categories (slug, name, icon, sort_order) values
  ('pc-games', 'PC GAMES', '🖥️', 0),
  ('nintendo-switch', 'NINTENDO SWITCH GAMES', '🎮', 1),
  ('ps2', 'PS2 GAMES', '🎮', 2),
  ('psp', 'PSP GAMES', '🎮', 3),
  ('wii-u', 'WII U GAMES', '🎮', 4),
  ('3ds', '3DS GAMES', '🎮', 5),
  ('nds', 'NDS GAMES', '🎮', 6),
  ('gamecube', 'GAMECUBE GAMES', '🎮', 7),
  ('dreamcast', 'DREAMCAST GAMES', '🎮', 8),
  ('gba', 'GBA GAMES', '🎮', 9),
  ('android', 'ANDROID GAMES', '📱', 10),
  ('macos', 'macOS GAMES', '🍎', 11)
on conflict (slug) do update set name = excluded.name, icon = excluded.icon, sort_order = excluded.sort_order;

insert into public.games (category_id, title, sort_order)
select c.id, v.title, v.sort_order
from public.game_categories c
cross join (values
  ('Assassins Creed Odyssey', 0),
  ('Assassins Creed Brotherhood', 1),
  ('Assassins Creed 3', 2),
  ('Assassins Creed 4 Black Flag', 3),
  ('Assassins Creed Origins', 4),
  ('Hitman 2016 GOTY', 5),
  ('Terminator 2D No Fate', 6),
  ('Alan Wake Remastered', 7),
  ('Bully', 8),
  ('Dead Space Remake', 9),
  ('Dead Space 2', 10),
  ('Devil May Cry 4 Special Edition', 11),
  ('Devil May Cry 5', 12),
  ('Euro Truck Simulator 2', 13),
  ('FEAR 1 2 3 Complete Edition', 14),
  ('FEAR Platinum', 15),
  ('GTA IV', 16),
  ('GTA V', 17),
  ('Just Cause 2', 18),
  ('Just Cause 3', 19),
  ('Just Cause 4 Complete Edition', 20),
  ('Need for Speed Most Wanted 2012', 21),
  ('One Piece Pirate Warriors 3', 22),
  ('Resident Evil 2 Remake', 23),
  ('Resident Evil 4 Remake', 24),
  ('Resident Evil 5', 25),
  ('Resident Evil 6', 26),
  ('Street Fighter V Champion Edition', 27),
  ('The Legend of Korra', 28),
  ('NieR: Automata', 29),
  ('BioShock 2 Remastered', 30),
  ('Borderlands 2', 31),
  ('Tomb Raider GOTY', 32),
  ('Call of Duty Modern Warfare 2', 33),
  ('Call of Duty Black Ops 3', 34),
  ('Call of Duty Advanced Warfare', 35),
  ('Call of Duty 2', 36),
  ('Left 4 Dead 2', 37),
  ('NBA 2K27', 38),
  ('Far Cry 3', 39),
  ('Far Cry 4', 40),
  ('Far Cry 5', 41),
  ('Far Cry 2', 42),
  ('Call of Duty World at War', 43),
  ('God of War Ragnarok', 44),
  ('God of War 2018', 45),
  ('Dragon Ball Sparking Zero', 46),
  ('The Evil Within 2', 47),
  ('The Amazing Spider-Man 2', 48),
  ('The Amazing Spider-Man', 49),
  ('Tekken 7', 50),
  ('Final Fantasy VII Rebirth', 51),
  ('Final Fantasy VII Remake Intergrade', 52),
  ('Hitman Absolution', 53),
  ('Dragon''s Dogma Dark Arisen', 54),
  ('Prince of Persia 2008', 55),
  ('DiRT 3 Complete Edition', 56),
  ('Need for Speed Shift', 57),
  ('Sonic Generations', 58),
  ('Resident Evil 4 Ultimate HD Edition', 59),
  ('Watch Dogs 1', 60),
  ('Counter-Strike Condition Zero', 61),
  ('Resident Evil Revelations 2', 62),
  ('Need for Speed Rivals', 63),
  ('Rise of the Tomb Raider', 64),
  ('Black Mesa Definitive Edition', 65),
  ('Alien vs Predator', 66),
  ('Max Payne 3', 67),
  ('Sleeping Dogs Definitive Edition', 68),
  ('Cyberpunk 2077', 69),
  ('World War Z Aftermath', 70),
  ('Naruto Shippuden Ultimate Ninja Storm 3', 71),
  ('Naruto Shippuden Ultimate Ninja Storm 4', 72),
  ('Monster Hunter Rise Sunbreak', 73),
  ('Monster Hunter World Iceborne', 74),
  ('GrandChase Classic', 75),
  ('Jump Force', 76),
  ('Silent Hill 2 Remake', 77),
  ('Assassins Creed Unity', 78),
  ('Trails in the Sky 1st Chapter', 79),
  ('Metal Gear Solid 3 Snake Eater', 80),
  ('Ori and the Blind Forest', 81),
  ('Sea of Stars', 82),
  ('Medal of Honor 2010', 83),
  ('Crysis', 84),
  ('Ghost of Tsushima', 85),
  ('Mortal Kombat Complete Edition', 86),
  ('Burnout Paradise Remastered', 87),
  ('Naruto x Boruto Ultimate Ninja Storm Connections', 88),
  ('Stray', 89),
  ('Control Ultimate Edition', 90),
  ('Ryse Son of Rome', 91),
  ('The Witcher 3 Wild Hunt', 92),
  ('MiSide', 93),
  ('DMC Devil May Cry', 94),
  ('Little Nightmares', 95),
  ('Little Nightmares 2', 96),
  ('Reanimal', 97),
  ('The Elder Scrolls V Skyrim Legendary Edition', 98),
  ('Red Dead Redemption', 99),
  ('Red Dead Redemption 2', 100),
  ('Mad Max', 101),
  ('Resident Evil 3 Remake', 102),
  ('Bleach Rebirth of Souls', 103),
  ('Monster Hunter Stories 2 Wings of Ruin', 104),
  ('Monster Hunter Stories', 105),
  ('Slay the Spire 2', 106),
  ('Attack on Titan Wings of Freedom', 107),
  ('The Walking Dead Final Season', 108),
  ('Project Zomboid', 109),
  ('Prototype 2', 110),
  ('Warcraft 3', 111),
  ('Shadow of the Tomb Raider Definitive Edition', 112),
  ('Idate', 113),
  ('Forza Horizon 5', 114),
  ('Forza Horizon 4', 115),
  ('GTA San Andreas', 116),
  ('Assassins Creed Rogue', 117),
  ('Batman Arkham Knight', 118),
  ('Sekiro Shadows Die Twice', 119),
  ('Need for Speed Carbon', 120),
  ('It Takes Two', 121),
  ('Tekken 8', 122)
) as v(title, sort_order)
where c.slug = 'pc-games'
on conflict (category_id, title) do update set sort_order = excluded.sort_order;

-- Optional grants for standard Supabase API roles.
grant usage on schema public to anon, authenticated;
grant select on public.game_categories to anon, authenticated;
grant select on public.games to anon, authenticated;
grant select on public.user_roles to authenticated;
grant insert, update, delete on public.game_categories to authenticated;
grant insert, update, delete on public.games to authenticated;
