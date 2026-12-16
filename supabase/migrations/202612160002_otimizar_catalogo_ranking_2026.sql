create or replace function public.catalogo_2026() returns jsonb
language sql stable security invoker set search_path='' as $$
 select jsonb_build_object(
 'categorias',(select jsonb_agg(jsonb_build_object('id',id,'ordem',ordem,'nome',nome,'sexo_restrito',sexo_restrito) order by ordem) from public.categorias),
 'itens',jsonb_agg(jsonb_build_array(p.id,p.nome,p.marca,
 replace(p.imagem_url,'https://jhgemvhzzwnlytbrcfza.supabase.co/storage/v1/object/public/frascos-extraitart/',''),i.ordens) order by p.id))
 from public.perfumes p join (
 select perfume_id,array_agg(c.ordem order by c.ordem) ordens
 from public.indicacoes i join public.categorias c on c.id=i.categoria_id group by perfume_id
 ) i on i.perfume_id=p.id
$$;
create or replace function public.ranking_2026(categoria uuid) returns jsonb
language sql stable security invoker set search_path='' as $$
 select coalesce(jsonb_object_agg(perfume_id,n),'{}'::jsonb)
 from (select perfume_id,count(*) n from public.votos where categoria_id=categoria and ativo group by perfume_id) t
$$;
grant execute on function public.catalogo_2026(), public.ranking_2026(uuid) to anon,authenticated;
create index if not exists votos_email_recente on public.votos(email,updated_at desc);
create or replace function public.limitar_votos_2026() returns trigger
language plpgsql security invoker set search_path='' as $$
begin
 if tg_op='UPDATE' and (new.email,new.categoria_id,new.perfume_id) is distinct from (old.email,old.categoria_id,old.perfume_id) then
   raise exception 'Identificação do voto não pode ser alterada';
 end if;
 if not pg_try_advisory_xact_lock(52626,hashtext(new.email)) or
 exists(select from public.votos where email=new.email and updated_at>clock_timestamp()-interval '1 minute' offset 59 limit 1)
 then raise sqlstate 'PT429' using message='Muitas solicitações. Aguarde um minuto e tente novamente.'; end if;
 new.updated_at=clock_timestamp();
 return new;
end $$;
create trigger limitar_votos_2026 before insert or update on public.votos for each row execute function public.limitar_votos_2026();
notify pgrst,'reload schema';
