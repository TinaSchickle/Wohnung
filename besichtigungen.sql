-- Tabelle für die Besichtigungen, ohne Anmeldung. Kann mehrfach ausgeführt werden.
create table if not exists public.besichtigungen (
  id text primary key,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Reste der früheren Version mit Anmeldung entfernen
drop policy if exists besichtigungen_owner_all on public.besichtigungen;
alter table public.besichtigungen drop column if exists owner_id;

alter table public.besichtigungen enable row level security;

drop policy if exists besichtigungen_offen on public.besichtigungen;
create policy besichtigungen_offen on public.besichtigungen
  for all to anon, authenticated
  using (true)
  with check (true);

grant select, insert, update, delete on public.besichtigungen to anon, authenticated;

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'besichtigungen'
  ) then
    alter publication supabase_realtime add table public.besichtigungen;
  end if;
end $$;
