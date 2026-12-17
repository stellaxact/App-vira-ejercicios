-- Supabase Auth owns credentials in auth.users. Never store plaintext passwords
-- or copy email/password into an application table.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
drop policy if exists "users can read their own profile" on public.profiles;
create policy "users can read their own profile"
  on public.profiles for select to authenticated
  using ((select auth.uid()) = id);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id) values (new.id)
  on conflict (id) do nothing;
  return new;
end;
$$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

create table if not exists public.workout_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  routine_id text,
  routine_name text not null,
  started_at timestamptz not null,
  finished_at timestamptz not null,
  duration_seconds integer not null default 0 check (duration_seconds >= 0),
  total_sets integer not null default 0 check (total_sets >= 0),
  total_reps integer not null default 0 check (total_reps >= 0),
  total_volume numeric(12, 2) not null default 0 check (total_volume >= 0),
  created_at timestamptz not null default now()
);
create index if not exists workout_sessions_user_started_idx
  on public.workout_sessions (user_id, started_at desc);
alter table public.workout_sessions enable row level security;
grant select, insert on public.workout_sessions to authenticated;
drop policy if exists "users can read their own workout sessions" on public.workout_sessions;
create policy "users can read their own workout sessions"
  on public.workout_sessions for select to authenticated
  using ((select auth.uid()) = user_id);
drop policy if exists "users can create their own workout sessions" on public.workout_sessions;
create policy "users can create their own workout sessions"
  on public.workout_sessions for insert to authenticated
  with check ((select auth.uid()) = user_id);

create table if not exists public.workout_sets (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.workout_sessions(id) on delete cascade,
  exercise_id text,
  exercise_name text not null,
  set_number integer not null check (set_number > 0),
  reps integer check (reps is null or reps >= 0),
  weight_kg numeric(8, 2) check (weight_kg is null or weight_kg >= 0),
  completed boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists workout_sets_session_idx on public.workout_sets (session_id);
alter table public.workout_sets enable row level security;
grant select, insert on public.workout_sets to authenticated;
drop policy if exists "users can read sets from their own sessions" on public.workout_sets;
create policy "users can read sets from their own sessions"
  on public.workout_sets for select to authenticated
  using (exists (select 1 from public.workout_sessions s
    where s.id = session_id and s.user_id = (select auth.uid())));
drop policy if exists "users can add sets to their own sessions" on public.workout_sets;
create policy "users can add sets to their own sessions"
  on public.workout_sets for insert to authenticated
  with check (exists (select 1 from public.workout_sessions s
    where s.id = session_id and s.user_id = (select auth.uid())));
