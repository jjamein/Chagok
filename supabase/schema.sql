-- Chagok: per-user study notebook cloud storage.
-- Run in the Supabase SQL editor of the dedicated Chagok project.
create table if not exists public.chagok_notebooks (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null check (jsonb_typeof(payload) = 'object'),
  revision bigint not null default 1 check (revision > 0),
  updated_at timestamptz not null default now()
);
alter table public.chagok_notebooks enable row level security;
revoke all on public.chagok_notebooks from anon;
grant select, insert, update, delete on public.chagok_notebooks to authenticated;
drop policy if exists "chagok_read_own" on public.chagok_notebooks;
create policy "chagok_read_own" on public.chagok_notebooks for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "chagok_insert_own" on public.chagok_notebooks;
create policy "chagok_insert_own" on public.chagok_notebooks for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "chagok_update_own" on public.chagok_notebooks;
create policy "chagok_update_own" on public.chagok_notebooks for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
drop policy if exists "chagok_delete_own" on public.chagok_notebooks;
create policy "chagok_delete_own" on public.chagok_notebooks for delete to authenticated using ((select auth.uid()) = user_id);
-- Client must use conditional revision updates to avoid silently overwriting concurrent edits.
-- Never place service-role credentials in GitHub Pages.
