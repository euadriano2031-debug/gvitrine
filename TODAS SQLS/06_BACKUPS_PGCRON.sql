-- GVITRINE | Snapshot estrutural do Supabase
-- Projeto de origem: jxyhzpvgihfkeduvomlu
-- Captura do banco vivo: 2026-12-10T03:10:25.457805+00 (timestamp retornado pelo PostgreSQL)
-- PostgreSQL: 17.11
-- Referência solicitada pelo proprietário: 09/12/2026.
-- Limitação: a captura ao vivo foi feita em 10/12/2026; não há backup interno registrado em 09/12/2026.
-- Este diretório é de um repositório GitHub PÚBLICO: não inclui dados pessoais, credenciais,
-- hashes de senha, sessões, refresh tokens, leads, identidades Auth ou payloads dos backups.
-- Execute somente em projeto Supabase NOVO e vazio, revisando cada arquivo em ordem.
-- Não execute no projeto de produção de origem.

-- Rotina automática observada no pg_cron da origem.
-- Execute somente depois de instalar pg_cron e criar a função public.rotina_backups_60_dias().
DO $$
BEGIN
  IF to_regprocedure('public.rotina_backups_60_dias()') IS NULL THEN
    RAISE EXCEPTION 'A função public.rotina_backups_60_dias() não existe. Execute primeiro 03_FUNCOES_E_TRIGGERS.sql.';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM cron.job WHERE jobname = 'loja-backups-7d-60d'
  ) THEN
    PERFORM cron.schedule(
      'loja-backups-7d-60d',
      '17 6 * * *',
      'select public.rotina_backups_60_dias();'
    );
  END IF;
END
$$;
