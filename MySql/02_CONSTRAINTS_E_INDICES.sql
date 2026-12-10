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

-- Adiciona PKs, FKs, UNIQUE, CHECK e índices secundários do schema public.
-- Execute após 01_TIPOS_E_TABELAS.sql.

SET search_path TO public, extensions, pg_catalog;

ALTER TABLE public.categorias ADD CONSTRAINT categorias_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;
ALTER TABLE public.categorias ADD CONSTRAINT categorias_organization_id_slug_key UNIQUE (organization_id, slug);
ALTER TABLE public.categorias ADD CONSTRAINT categorias_pkey PRIMARY KEY (id);
ALTER TABLE public.configuracoes ADD CONSTRAINT configuracoes_organization_id_chave_key UNIQUE (organization_id, chave);
ALTER TABLE public.configuracoes ADD CONSTRAINT configuracoes_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;
ALTER TABLE public.configuracoes ADD CONSTRAINT configuracoes_pkey PRIMARY KEY (id);
ALTER TABLE public.crm_activities ADD CONSTRAINT crm_activities_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE CASCADE;
ALTER TABLE public.crm_activities ADD CONSTRAINT crm_activities_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;
ALTER TABLE public.crm_activities ADD CONSTRAINT crm_activities_pkey PRIMARY KEY (id);
ALTER TABLE public.crm_activities ADD CONSTRAINT crm_activities_title_check CHECK (length(TRIM(BOTH FROM title)) >= 1 AND length(TRIM(BOTH FROM title)) <= 180);
ALTER TABLE public.crm_activities ADD CONSTRAINT crm_activities_type_check CHECK (type = ANY (ARRAY['nota'::text, 'ligacao'::text, 'email'::text, 'reuniao'::text, 'tarefa'::text, 'etapa'::text]));
ALTER TABLE public.leads ADD CONSTRAINT leads_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;
ALTER TABLE public.leads ADD CONSTRAINT leads_pkey PRIMARY KEY (id);
ALTER TABLE public.leads ADD CONSTRAINT leads_produto_id_fkey FOREIGN KEY (produto_id) REFERENCES produtos(id) ON DELETE SET NULL;
ALTER TABLE public.loja_backups ADD CONSTRAINT loja_backups_criado_por_fkey FOREIGN KEY (criado_por) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.loja_backups ADD CONSTRAINT loja_backups_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;
ALTER TABLE public.loja_backups ADD CONSTRAINT loja_backups_origem_check CHECK (origem = ANY (ARRAY['automatico'::text, 'manual'::text, 'pre_restauracao'::text]));
ALTER TABLE public.loja_backups ADD CONSTRAINT loja_backups_pkey PRIMARY KEY (id);
ALTER TABLE public.organization_members ADD CONSTRAINT organization_members_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;
ALTER TABLE public.organization_members ADD CONSTRAINT organization_members_organization_id_user_id_key UNIQUE (organization_id, user_id);
ALTER TABLE public.organization_members ADD CONSTRAINT organization_members_pkey PRIMARY KEY (id);
ALTER TABLE public.organization_members ADD CONSTRAINT organization_members_role_check CHECK (role = ANY (ARRAY['owner'::text, 'admin'::text, 'editor'::text, 'viewer'::text]));
ALTER TABLE public.organization_members ADD CONSTRAINT organization_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.organization_subscriptions ADD CONSTRAINT organization_subscriptions_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;
ALTER TABLE public.organization_subscriptions ADD CONSTRAINT organization_subscriptions_organization_id_key UNIQUE (organization_id);
ALTER TABLE public.organization_subscriptions ADD CONSTRAINT organization_subscriptions_pkey PRIMARY KEY (id);
ALTER TABLE public.organization_subscriptions ADD CONSTRAINT organization_subscriptions_plan_code_fkey FOREIGN KEY (plan_code) REFERENCES saas_plans(code);
ALTER TABLE public.organization_subscriptions ADD CONSTRAINT organization_subscriptions_status_check CHECK (status = ANY (ARRAY['trialing'::text, 'active'::text, 'past_due'::text, 'cancelled'::text]));
ALTER TABLE public.organizations ADD CONSTRAINT organizations_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.organizations ADD CONSTRAINT organizations_pkey PRIMARY KEY (id);
ALTER TABLE public.organizations ADD CONSTRAINT organizations_slug_key UNIQUE (slug);
ALTER TABLE public.organizations ADD CONSTRAINT organizations_status_check CHECK (status = ANY (ARRAY['active'::text, 'suspended'::text, 'cancelled'::text]));
ALTER TABLE public.produtos ADD CONSTRAINT produtos_categoria_id_fkey FOREIGN KEY (categoria_id) REFERENCES categorias(id) ON DELETE SET NULL;
ALTER TABLE public.produtos ADD CONSTRAINT produtos_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;
ALTER TABLE public.produtos ADD CONSTRAINT produtos_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_plans ADD CONSTRAINT saas_plans_pkey PRIMARY KEY (code);
ALTER TABLE public.user_roles ADD CONSTRAINT user_roles_pkey PRIMARY KEY (id);
ALTER TABLE public.user_roles ADD CONSTRAINT user_roles_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.user_roles ADD CONSTRAINT user_roles_user_id_role_key UNIQUE (user_id, role);

CREATE UNIQUE INDEX categorias_organization_id_slug_uidx ON public.categorias USING btree (organization_id, slug);
CREATE UNIQUE INDEX configuracoes_organization_chave_uidx ON public.configuracoes USING btree (organization_id, chave);
CREATE UNIQUE INDEX configuracoes_organization_id_chave_uidx ON public.configuracoes USING btree (organization_id, chave);
CREATE INDEX crm_activities_open_tasks_idx ON public.crm_activities USING btree (organization_id, due_at) WHERE ((type = 'tarefa'::text) AND (completed_at IS NULL));
CREATE INDEX crm_activities_tenant_lead_created_idx ON public.crm_activities USING btree (organization_id, lead_id, created_at DESC);
CREATE INDEX leads_org_created_idx ON public.leads USING btree (organization_id, created_at DESC);
CREATE INDEX leads_organization_follow_up_idx ON public.leads USING btree (organization_id, crm_follow_up_at) WHERE (crm_follow_up_at IS NOT NULL);
CREATE INDEX leads_organization_stage_created_idx ON public.leads USING btree (organization_id, crm_stage, created_at DESC);
CREATE INDEX loja_backups_expira_idx ON public.loja_backups USING btree (expira_em);
CREATE INDEX loja_backups_org_gerado_idx ON public.loja_backups USING btree (organization_id, gerado_em DESC);
CREATE INDEX produtos_categoria_idx ON public.produtos USING btree (categoria_id);
CREATE INDEX produtos_org_ordem_idx ON public.produtos USING btree (organization_id, ordem);
CREATE UNIQUE INDEX produtos_org_slug_uidx ON public.produtos USING btree (organization_id, slug) WHERE (slug IS NOT NULL);
CREATE UNIQUE INDEX produtos_organization_id_slug_uidx ON public.produtos USING btree (organization_id, slug);
