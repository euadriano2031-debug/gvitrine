-- Conferencia estrutural, somente leitura.
SELECT
  (SELECT count(*) FROM information_schema.tables
   WHERE table_schema='public' AND table_type='BASE TABLE') AS public_tables,
  (SELECT count(*) FROM pg_type t
   JOIN pg_namespace n ON n.oid=t.typnamespace
   WHERE n.nspname='public' AND t.typtype='e') AS public_enums,
  (SELECT count(*) FROM pg_constraint c
   JOIN pg_class r ON r.oid=c.conrelid
   JOIN pg_namespace n ON n.oid=r.relnamespace
   WHERE n.nspname='public') AS public_constraints,
  (SELECT count(*) FROM pg_indexes WHERE schemaname='public') AS public_indexes,
  (SELECT count(*) FROM pg_proc p
   JOIN pg_namespace n ON n.oid=p.pronamespace
   WHERE n.nspname='public' AND p.prokind='f') AS public_functions,
  (SELECT count(*) FROM pg_trigger t
   JOIN pg_class r ON r.oid=t.tgrelid
   JOIN pg_namespace n ON n.oid=r.relnamespace
   WHERE n.nspname='public' AND NOT t.tgisinternal) AS public_triggers,
  (SELECT count(*) FROM pg_policies WHERE schemaname='public') AS public_rls_policies,
  (SELECT count(*) FROM pg_policies WHERE schemaname='storage') AS storage_policies,
  (SELECT count(*) FROM pg_publication_tables
   WHERE pubname='supabase_realtime' AND schemaname='public' AND tablename='configuracoes') AS realtime_configuracoes,
  (SELECT count(*) FROM cron.job WHERE jobname='loja-backups-7d-60d') AS backup_cron_jobs;
