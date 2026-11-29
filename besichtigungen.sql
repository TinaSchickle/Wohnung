-- Tabelle für die Besichtigungen. Kann mehrfach ausgeführt werden.
create table if not exists public.besichtigungen (
  id text primary key,
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.besichtigungen enable row level security;

drop policy if exists besichtigungen_owner_all on public.besichtigungen;
create policy besichtigungen_owner_all on public.besichtigungen
  for all to authenticated
  using (owner_id = auth.uid())
  with check (owner_id = auth.uid());

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'besichtigungen'
  ) then
    alter publication supabase_realtime add table public.besichtigungen;
  end if;
end $$;
