-- LA MAIN D'OR — schéma de l'espace équipe
-- À exécuter dans Supabase > SQL Editor.
-- Les comptes Auth se créent séparément dans Authentication > Users.
create table if not exists public.team_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  role text not null check (role in ('employee','boss')),
  created_at timestamptz not null default now()
);

alter table public.team_profiles enable row level security;

-- Chaque compte ne peut lire que sa propre fiche.
drop policy if exists "Read own team profile" on public.team_profiles;
create policy "Read own team profile"
on public.team_profiles for select
to authenticated
using (auth.uid() = user_id);

-- Aucun droit d'écriture public/authenticated : les profils sont gérés
-- par le propriétaire dans le SQL Editor ou via un backend de confiance.
revoke all on public.team_profiles from anon, authenticated;
grant select on public.team_profiles to authenticated;

-- Après création d'un utilisateur dans Authentication > Users,
-- ajouter sa fiche depuis le SQL Editor, en remplaçant les valeurs :
-- insert into public.team_profiles (user_id, full_name, role)
-- values ('UUID_DE_AUTH_USERS', 'Prénom Nom', 'employee');
-- Pour M. Fellah, utiliser role = 'boss'.


-- Autoriser la direction à consulter l'annuaire de l'équipe.
-- La fonction SECURITY DEFINER évite une récursion des politiques RLS.
create or replace function public.is_team_boss()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.team_profiles
    where user_id = auth.uid() and role = 'boss'
  );
$$;

revoke all on function public.is_team_boss() from public;
grant execute on function public.is_team_boss() to authenticated;

drop policy if exists "Boss can read team profiles" on public.team_profiles;
create policy "Boss can read team profiles"
on public.team_profiles for select
to authenticated
using (public.is_team_boss());
