alter table public.votos add constraint votos_categoria_perfume_email_key unique(categoria_id,perfume_id,email);
alter table public.votos add constraint votos_email_canonico check (email=lower(btrim(email))) not valid;
alter table public.votos validate constraint votos_email_canonico;
alter table public.votos add column ativo boolean not null default true;
alter table public.votos add constraint votos_indicacao_fk foreign key(categoria_id,perfume_id) references public.indicacoes(categoria_id,perfume_id);
notify pgrst, 'reload schema';
