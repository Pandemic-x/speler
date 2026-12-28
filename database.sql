-- Speler: automatische back-up (zelfde Supabase-project en login als Resonance)
-- Eén rij per video. Verwijderd = weg:true; de inhoud blijft staan, zodat terugzetten kan.
create table if not exists public.speler_videos (
  user_id   uuid not null default auth.uid() references auth.users (id) on delete cascade,
  v         text not null check (v ~ '^[A-Za-z0-9_-]{11}$'),
  data      text not null check (length(data) < 2000000),
  upd       bigint not null,
  weg       boolean not null default false,
  gewijzigd timestamptz not null default now(),
  primary key (user_id, v)
);
alter table public.speler_videos enable row level security;
create policy "eigen video's lezen"     on public.speler_videos for select to authenticated using (user_id = (select auth.uid()));
create policy "eigen video's toevoegen" on public.speler_videos for insert to authenticated with check (user_id = (select auth.uid()));
create policy "eigen video's wijzigen"  on public.speler_videos for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
revoke all on public.speler_videos from anon, authenticated;
grant select, insert, update on public.speler_videos to authenticated;
