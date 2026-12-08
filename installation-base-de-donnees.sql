-- FORTIS : table des quittances (à coller dans Supabase > SQL Editor > Run)
create table public.quittances (
  num text primary key check (num ~ '^FORTIS-[0-9]{8}-[0-9]{4}$'),
  cree timestamptz not null default now(),
  statut text not null default 'attente' check (statut in ('attente','validee')),
  nom text not null check (char_length(nom) <= 80),
  appr text check (char_length(appr) <= 80),
  contact text check (char_length(contact) <= 80),
  formation text check (char_length(formation) <= 100),
  periode text check (char_length(periode) <= 60),
  raw bigint not null check (raw > 0 and raw < 1000000000),
  mode text, dpay text, ref text check (char_length(ref) <= 60),
  validee timestamptz
);
alter table public.quittances enable row level security;
-- Un client peut seulement DÉPOSER une demande "en attente" (il ne peut rien lire).
create policy "client depose une demande" on public.quittances
  for insert to anon with check (statut = 'attente' and validee is null);
-- Seuls les administrateurs connectés lisent, valident, modifient, suppriment.
create policy "administrateurs" on public.quittances
  for all to authenticated using (true) with check (true);
