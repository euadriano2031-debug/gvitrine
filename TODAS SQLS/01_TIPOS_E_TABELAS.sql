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

-- Ordem: executar depois de habilitar as extensões necessárias.
-- Cria os tipos e as 11 tabelas da aplicação no schema public.
-- As constraints e índices estão no arquivo 02_CONSTRAINTS_E_INDICES.sql.
-- PRE-REQUISITO: habilitar extensões antes de criar funções e tipos que dependem delas.
-- Em projetos Supabase gerenciados, alguma extensão pode precisar ser ativada
-- primeiro no painel Database > Extensions.
CREATE EXTENSION IF NOT EXISTS pg_cron WITH SCHEMA pg_catalog;
CREATE EXTENSION IF NOT EXISTS pg_net WITH SCHEMA public;
CREATE EXTENSION IF NOT EXISTS pg_stat_statements WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS supabase_vault WITH SCHEMA vault;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA extensions;

SET search_path TO public, extensions, pg_catalog;

CREATE TYPE public.app_role AS ENUM ('admin', 'user');

CREATE TABLE IF NOT EXISTS public.categorias (
id uuid DEFAULT gen_random_uuid() NOT NULL,
nome text NOT NULL,
slug text NOT NULL,
ordem integer DEFAULT 0 NOT NULL,
created_at timestamp with time zone DEFAULT now() NOT NULL,
updated_at timestamp with time zone DEFAULT now() NOT NULL,
organization_id uuid NOT NULL
);

CREATE TABLE IF NOT EXISTS public.configuracoes (
id uuid DEFAULT gen_random_uuid() NOT NULL,
chave text NOT NULL,
valor jsonb DEFAULT '{}'::jsonb NOT NULL,
created_at timestamp with time zone DEFAULT now() NOT NULL,
updated_at timestamp with time zone DEFAULT now() NOT NULL,
organization_id uuid NOT NULL
);

CREATE TABLE IF NOT EXISTS public.crm_activities (
id uuid DEFAULT gen_random_uuid() NOT NULL,
lead_id uuid NOT NULL,
organization_id uuid NOT NULL,
type text DEFAULT 'nota'::text NOT NULL,
title text NOT NULL,
description text,
due_at timestamp with time zone,
completed_at timestamp with time zone,
created_by uuid DEFAULT auth.uid(),
created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.leads (
id uuid DEFAULT gen_random_uuid() NOT NULL,
nome text NOT NULL,
email text,
telefone text,
produto_id uuid,
mensagem text,
created_at timestamp with time zone DEFAULT now() NOT NULL,
organization_id uuid NOT NULL,
status text,
source text,
page_url text,
crm_stage text DEFAULT 'novo'::text,
crm_priority text DEFAULT 'media'::text,
crm_notes text,
crm_follow_up_at timestamp with time zone,
crm_estimated_value numeric(12,2),
crm_updated_at timestamp with time zone DEFAULT now(),
crm_final_value numeric(12,2)
);

CREATE TABLE IF NOT EXISTS public.loja_backups (
id uuid DEFAULT gen_random_uuid() NOT NULL,
organization_id uuid NOT NULL,
gerado_em timestamp with time zone DEFAULT now() NOT NULL,
expira_em timestamp with time zone DEFAULT (now() + '60 days'::interval) NOT NULL,
checksum text NOT NULL,
origem text DEFAULT 'manual'::text NOT NULL,
criado_por uuid,
payload jsonb NOT NULL
);

CREATE TABLE IF NOT EXISTS public.organization_members (
id uuid DEFAULT gen_random_uuid() NOT NULL,
organization_id uuid NOT NULL,
user_id uuid NOT NULL,
role text DEFAULT 'viewer'::text NOT NULL,
created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.organization_subscriptions (
id uuid DEFAULT gen_random_uuid() NOT NULL,
organization_id uuid NOT NULL,
plan_code text DEFAULT 'free'::text NOT NULL,
status text DEFAULT 'active'::text NOT NULL,
current_period_start timestamp with time zone DEFAULT now() NOT NULL,
current_period_end timestamp with time zone,
external_customer_id text,
external_subscription_id text,
created_at timestamp with time zone DEFAULT now() NOT NULL,
updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.organizations (
id uuid DEFAULT gen_random_uuid() NOT NULL,
owner_user_id uuid NOT NULL,
name text NOT NULL,
slug text NOT NULL,
description text DEFAULT ''::text NOT NULL,
logo_url text,
primary_color text DEFAULT '#16a34a'::text NOT NULL,
custom_domain text,
status text DEFAULT 'active'::text NOT NULL,
created_at timestamp with time zone DEFAULT now() NOT NULL,
updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.produtos (
id uuid DEFAULT gen_random_uuid() NOT NULL,
titulo text NOT NULL,
slug text,
descricao text DEFAULT ''::text NOT NULL,
imagem_url text,
preco numeric(10,2) DEFAULT 0 NOT NULL,
preco_antigo numeric(10,2),
parcelamento text,
selo text,
desconto text,
desconto_cor text DEFAULT '#f97316'::text NOT NULL,
desconto_ativo boolean DEFAULT true NOT NULL,
categoria_id uuid,
checkout_url text,
video_url text,
demo_url text,
whatsapp_url text,
popup_video_url text,
popup_video_tipo text DEFAULT 'auto'::text NOT NULL,
popup_imagem_url text,
secao text DEFAULT 'vitrine'::text NOT NULL,
tags text[] DEFAULT '{}'::text[] NOT NULL,
comprar_texto text DEFAULT 'Comprar'::text NOT NULL,
comprar_cor text DEFAULT '#3b82f6'::text NOT NULL,
comprar_provedor text DEFAULT 'personalizado'::text NOT NULL,
comprar_ativo boolean DEFAULT true NOT NULL,
demo_texto text DEFAULT 'Ver Demo'::text NOT NULL,
demo_cor text DEFAULT '#dc2626'::text NOT NULL,
demo_ativo boolean DEFAULT true NOT NULL,
destaque boolean DEFAULT false NOT NULL,
ativo boolean DEFAULT true NOT NULL,
ordem integer DEFAULT 0 NOT NULL,
created_at timestamp with time zone DEFAULT now() NOT NULL,
updated_at timestamp with time zone DEFAULT now() NOT NULL,
pix_icone text DEFAULT 'pix'::text NOT NULL,
site_url text,
site_texto text DEFAULT 'Ver Site'::text NOT NULL,
site_cor text DEFAULT '#16a34a'::text NOT NULL,
site_ativo boolean DEFAULT true NOT NULL,
botoes_ordem text[] DEFAULT ARRAY['comprar'::text, 'video'::text, 'site'::text, 'whatsapp'::text] NOT NULL,
whatsapp_compartilhar_ativo boolean DEFAULT true NOT NULL,
whatsapp_compartilhar_cor text DEFAULT '#25D366'::text NOT NULL,
whatsapp_compartilhar_texto text DEFAULT 'Compartilhar no WhatsApp'::text NOT NULL,
whatsapp_compartilhar_url text,
whatsapp_compartilhar_titulo text,
whatsapp_compartilhar_descricao text,
whatsapp_compartilhar_imagem_url text,
organization_id uuid NOT NULL,
whatsapp_compartilhar_mensagem text,
video_legenda_url text,
video_legenda_ativa boolean DEFAULT true NOT NULL
);

CREATE TABLE IF NOT EXISTS public.saas_plans (
code text NOT NULL,
name text NOT NULL,
description text DEFAULT ''::text NOT NULL,
price_monthly numeric(10,2) DEFAULT 0 NOT NULL,
max_products integer DEFAULT 20 NOT NULL,
max_leads integer DEFAULT 100 NOT NULL,
max_members integer DEFAULT 1 NOT NULL,
active boolean DEFAULT true NOT NULL,
created_at timestamp with time zone DEFAULT now() NOT NULL,
updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.user_roles (
id uuid DEFAULT gen_random_uuid() NOT NULL,
user_id uuid NOT NULL,
role app_role NOT NULL,
created_at timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE public.categorias ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.configuracoes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.crm_activities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.crm_activities FORCE ROW LEVEL SECURITY;
ALTER TABLE public.leads ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loja_backups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.organization_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.organization_subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.produtos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
