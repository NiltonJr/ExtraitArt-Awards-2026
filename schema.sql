-- Schema para a página de votação de perfumes (estilo Fragrantica)
-- Já aplicado no projeto Supabase "perfumaria-votos". Este arquivo é só
-- a referência/histórico — pra recriar do zero em outro projeto, rode na ordem abaixo.

create extension if not exists "pgcrypto";

create table if not exists perfumes (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  marca text,
  imagem_url text,
  adicionado_por text not null,
  created_at timestamptz not null default now()
);

create table if not exists votos (
  id uuid primary key default gen_random_uuid(),
  perfume_id uuid not null references perfumes(id) on delete cascade,
  email text not null,
  nota smallint not null check (nota between 1 and 10),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (perfume_id, email)
);

create index if not exists votos_perfume_id_idx on votos(perfume_id);

-- pessoas: guarda o sexo informado no primeiro acesso.
-- Sem policy de update/delete de propósito: uma vez cadastrado, ninguém
-- (nem o próprio dono do e-mail) consegue alterar o sexo via API.
create table if not exists pessoas (
  email text primary key,
  sexo text not null check (sexo in ('M','F')),
  created_at timestamptz not null default now()
);

alter table perfumes enable row level security;
alter table votos enable row level security;
alter table pessoas enable row level security;

create policy "perfumes_select_all" on perfumes for select using (true);
create policy "votos_select_all" on votos for select using (true);
create policy "pessoas_select_all" on pessoas for select using (true);

create policy "perfumes_insert_all" on perfumes for insert with check (
  length(trim(nome)) > 0 and length(trim(adicionado_por)) > 0
);

create policy "votos_insert_all" on votos for insert with check (
  nota between 1 and 10 and length(trim(email)) > 0
);
create policy "votos_update_all" on votos for update using (true) with check (
  nota between 1 and 10
);

create policy "pessoas_insert_all" on pessoas for insert with check (
  sexo in ('M','F') and length(trim(email)) > 0
);

-- view com média geral e por sexo, mais contagem de votos por perfume
create or replace view perfume_stats as
select
  p.id as perfume_id,
  coalesce(avg(v.nota), 0)::numeric(4,2) as media,
  count(v.id) as total_votos,
  coalesce(avg(v.nota) filter (where pe.sexo = 'M'), 0)::numeric(4,2) as media_m,
  count(v.id) filter (where pe.sexo = 'M') as total_m,
  coalesce(avg(v.nota) filter (where pe.sexo = 'F'), 0)::numeric(4,2) as media_f,
  count(v.id) filter (where pe.sexo = 'F') as total_f
from perfumes p
left join votos v on v.perfume_id = p.id
left join pessoas pe on pe.email = v.email
group by p.id;
