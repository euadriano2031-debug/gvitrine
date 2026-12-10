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

-- Consultas somente leitura para conferir a instalação e o estado da origem.
SELECT 'organizations' AS tabela, count(*)::bigint AS total FROM public.organizations
UNION ALL SELECT 'user_roles', count(*) FROM public.user_roles
UNION ALL SELECT 'saas_plans', count(*) FROM public.saas_plans
UNION ALL SELECT 'organization_members', count(*) FROM public.organization_members
UNION ALL SELECT 'organization_subscriptions', count(*) FROM public.organization_subscriptions
UNION ALL SELECT 'categorias', count(*) FROM public.categorias
UNION ALL SELECT 'produtos', count(*) FROM public.produtos
UNION ALL SELECT 'configuracoes', count(*) FROM public.configuracoes
UNION ALL SELECT 'leads', count(*) FROM public.leads
UNION ALL SELECT 'crm_activities', count(*) FROM public.crm_activities
UNION ALL SELECT 'loja_backups', count(*) FROM public.loja_backups
UNION ALL SELECT 'auth.users', count(*) FROM auth.users
UNION ALL SELECT 'auth.identities', count(*) FROM auth.identities
UNION ALL SELECT 'storage.buckets', count(*) FROM storage.buckets
UNION ALL SELECT 'storage.objects', count(*) FROM storage.objects
ORDER BY tabela;

-- Contagem por loja (não retorna nomes nem contatos de clientes).
SELECT
  o.slug,
  (SELECT count(*) FROM public.produtos p WHERE p.organization_id=o.id) AS produtos,
  (SELECT count(*) FROM public.categorias c WHERE c.organization_id=o.id) AS categorias,
  (SELECT count(*) FROM public.configuracoes x WHERE x.organization_id=o.id) AS configuracoes,
  (SELECT count(*) FROM public.leads l WHERE l.organization_id=o.id) AS leads,
  (SELECT count(*) FROM public.crm_activities a WHERE a.organization_id=o.id) AS atividades_crm,
  (SELECT count(*) FROM public.loja_backups b WHERE b.organization_id=o.id) AS backups
FROM public.organizations o
ORDER BY o.slug;

-- Versões de migração encontradas no projeto de origem; não reaplicar sobre schema já restaurado.
SELECT '20261012073507' AS version, 'tenant_admin_isolation' AS name
UNION ALL SELECT '20261012074129','tenant_reference_integrity'
UNION ALL SELECT '20261012074232','isolate_public_storefront_reads'
UNION ALL SELECT '20261012080602','restore_neutral_admin_active_tab_color'
UNION ALL SELECT '20261012085125','crm_kanban_leads'
UNION ALL SELECT '20261012085201','crm_manual_lead_insert'
UNION ALL SELECT '20261012092658','crm_commercial_values';

-- Resumo da captura validada: organizations=2; users=2;
-- produtos=9; categorias=13; configuracoes=20;
-- leads=1; crm_activities=1; loja_backups=16;
-- storage buckets=1; storage objects=2.
-- As contagens históricas por loja foram consultadas separadamente: AP SISTEMAS e KI-VITRINE.
