alter table public.votos drop constraint votos_categoria_id_email_key;
notify pgrst, 'reload schema';
