-- Schema do "Prêmios da Turma 2026" — votação por categorias (estilo premiação,
-- não mais nota de 1 a 10). Já aplicado no projeto Supabase "perfumaria-votos"
-- (jhgemvhzzwnlytbrcfza). Este arquivo é a referência/histórico — pra recriar
-- do zero em outro projeto, rode na ordem abaixo e depois popule perfumes,
-- categorias e indicacoes com os dados reais.

create extension if not exists "pgcrypto";

-- perfumes: pool geral de perfumes (676 catalogados a partir do histórico
-- pessoal de uso, com gênero/tipo levantados no Fragrantica).
create table if not exists perfumes (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  marca text,
  imagem_url text,
  adicionado_por text not null,
  created_at timestamptz not null default now()
);

-- pessoas: guarda o sexo informado no primeiro acesso.
-- Sem policy de update/delete de propósito: uma vez cadastrado, ninguém
-- (nem o próprio dono do e-mail) consegue alterar o sexo via API.
create table if not exists pessoas (
  email text primary key,
  sexo text not null check (sexo in ('M','F')),
  created_at timestamptz not null default now()
);

-- categorias: as 6 categorias do prêmio. sexo_restrito, quando preenchido,
-- indica que só pessoas desse sexo podem votar nessa categoria
-- (ex.: "Mulheres escolhem: Melhor Perfume Masculino" -> sexo_restrito = 'F').
create table if not exists categorias (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  ordem int not null,
  sexo_restrito text check (sexo_restrito in ('M','F')),
  created_at timestamptz not null default now()
);

-- indicacoes: lista de concorrentes (perfumes) de cada categoria.
-- Nem todo perfume concorre em toda categoria.
create table if not exists indicacoes (
  id uuid primary key default gen_random_uuid(),
  categoria_id uuid not null references categorias(id) on delete cascade,
  perfume_id uuid not null references perfumes(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (categoria_id, perfume_id)
);

-- Cada e-mail pode votar uma vez por perfume em cada categoria.
create table if not exists votos (
  id uuid primary key default gen_random_uuid(),
  categoria_id uuid not null references categorias(id) on delete cascade,
  perfume_id uuid not null references perfumes(id) on delete cascade,
  email text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  ativo boolean not null default true,
  constraint votos_email_canonico check (email = lower(btrim(email))),
  constraint votos_indicacao_fk foreign key (categoria_id, perfume_id) references indicacoes(categoria_id, perfume_id),
  constraint votos_categoria_perfume_email_key unique (categoria_id, perfume_id, email)
);

create index if not exists indicacoes_categoria_id_idx on indicacoes(categoria_id);
create index if not exists votos_categoria_id_idx on votos(categoria_id);
create index if not exists votos_perfume_id_idx on votos(perfume_id);

alter table perfumes enable row level security;
alter table pessoas enable row level security;
alter table categorias enable row level security;
alter table indicacoes enable row level security;
alter table votos enable row level security;

create policy "perfumes_select_all" on perfumes for select using (true);
create policy "pessoas_select_all" on pessoas for select using (true);
create policy "categorias_select_all" on categorias for select using (true);
create policy "indicacoes_select_all" on indicacoes for select using (true);
create policy "votos_select_all" on votos for select using (true);

create policy "perfumes_insert_all" on perfumes for insert with check (
  length(trim(nome)) > 0 and length(trim(adicionado_por)) > 0
);

create policy "pessoas_insert_all" on pessoas for insert with check (
  sexo in ('M','F') and length(trim(email)) > 0
);

-- A restrição de sexo_restrito (ex.: só mulheres podem votar em "Mulheres
-- escolhem: Melhor Perfume Masculino") é aplicada aqui no banco também, não
-- só no front-end: um INSERT/UPDATE em votos só passa se a categoria não for
-- restrita, ou se o sexo cadastrado em `pessoas` pra aquele e-mail bater com
-- `categorias.sexo_restrito`.
create policy "votos_insert_all" on votos for insert with check (
  length(trim(email)) > 0
  and exists (
    select 1 from categorias c
    left join pessoas pe on pe.email = votos.email
    where c.id = votos.categoria_id
      and (c.sexo_restrito is null or c.sexo_restrito = pe.sexo)
  )
);

create policy "votos_update_all" on votos for update using (true) with check (
  length(trim(email)) > 0
  and exists (
    select 1 from categorias c
    left join pessoas pe on pe.email = votos.email
    where c.id = votos.categoria_id
      and (c.sexo_restrito is null or c.sexo_restrito = pe.sexo)
  )
);
create policy prazo_votos_2026_insert on public.votos as restrictive for insert with check (statement_timestamp() < timestamptz '2026-12-31 23:59:00-03');
create policy prazo_votos_2026_update on public.votos as restrictive for update using (statement_timestamp() < timestamptz '2026-12-31 23:59:00-03') with check (statement_timestamp() < timestamptz '2026-12-31 23:59:00-03');
