create policy prazo_votos_2026_insert on public.votos as restrictive for insert with check (statement_timestamp() < timestamptz '2026-12-31 23:59:00-03');
create policy prazo_votos_2026_update on public.votos as restrictive for update using (statement_timestamp() < timestamptz '2026-12-31 23:59:00-03') with check (statement_timestamp() < timestamptz '2026-12-31 23:59:00-03');
