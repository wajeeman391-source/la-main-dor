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
