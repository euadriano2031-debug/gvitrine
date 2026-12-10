-- GVITRINE | SQL ORIGINAL DE MIGRACAO APLICADA NO SUPABASE
-- Versao: 20261012080602
-- Nome: restore_neutral_admin_active_tab_color
-- Conteudo recuperado de supabase_migrations.schema_migrations no projeto de origem.
-- Arquivo historico: faz parte da cadeia aplicada; nao execute sobre o estado final ja instalado.

-- Restore the prior neutral highlight color for the selected admin sidebar item.
-- This is scoped to KI-VITRINE; other stores retain their own theme settings.
UPDATE public.configuracoes c
SET valor = jsonb_set(
  COALESCE(c.valor, '{}'::jsonb),
  '{tema_item_ativo_cor}',
  to_jsonb('#ebe5e5'::text),
  true
)
FROM public.organizations o
WHERE c.organization_id = o.id
  AND c.chave = 'admin_tema'
  AND o.slug = 'ki-vitrine';


