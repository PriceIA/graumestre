-- ============================================================
-- GrauMestre — ping() passa a tocar uma tabela de verdade
--
-- Em 2026-12 o projeto foi pausado por inatividade mesmo com o cron da 015
-- chamando ping() (que só fazia `select 1`, sem ler tabela). Não dá para
-- saber com certeza o que a Supabase conta como atividade, então o ping passa
-- a ler uma linha real de `alunos`.
--
-- `security definer` porque o `anon` não tem SELECT em `alunos` (009) — e
-- continua sem ter: a função devolve sempre 1, nunca dado nenhum. O
-- `search_path` fixo é o cuidado padrão de função security definer.
-- Não muda tabela, RLS nem GRANT de tabela. A view `alunos_frequencia` não é
-- tocada.
-- ============================================================

create or replace function public.ping()
returns integer
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
begin
  perform 1 from public.alunos limit 1;
  return 1;
end;
$$;

revoke all on function public.ping() from public;
grant execute on function public.ping() to anon, authenticated;

-- Conferir depois do Run (deve devolver 1):
-- select public.ping();
