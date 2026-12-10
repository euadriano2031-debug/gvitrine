-- =====================================================================
-- GVITRINE | INSTALACAO DO ESQUEMA SQL ATUAL (SNAPSHOT DO BANCO VIVO)
-- Supabase project_ref: jxyhzpvgihfkeduvomlu
-- PostgreSQL observado: 17.11
-- Captura efetiva do catalogo: 10/12/2026 (UTC; ver inventario 00)
--
-- ESTE ARQUIVO RECRIA O ESQUEMA, NAO OS REGISTROS PRIVADOS.
-- O projeto Supabase de destino deve ser NOVO e VAZIO.
-- Os schemas gerenciados auth e storage precisam existir no Supabase novo.
-- Nao execute no banco de producao de origem.
--
-- Conteudo extraido do catalogo atual:
-- 11 tabelas public; 1 enum; 39 constraints; 31 indices;
-- 29 funcoes; 12 triggers; 34 politicas public + 1 de Storage;
-- 1 bucket privado; Realtime ativo para public.configuracoes;
-- 1 rotina pg_cron.
--
-- O script nao inclui:
-- dados de clientes/leads/CRM; usuarios Auth e hashes de senha;
-- payloads da tabela loja_backups; arquivos binarios do Storage;
-- configuracoes externas de Auth, chaves, secrets ou Edge Functions.
--
-- Execute com usuario postgres/Supabase SQL Editor num projeto novo.
-- Extensoes indisponiveis devem ser habilitadas pelo Dashboard > Database > Extensions.
-- =====================================================================



-- =====================================================================
-- SECAO 01_TIPOS_E_TABELAS.sql
-- =====================================================================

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



-- =====================================================================
-- SECAO 02_CONSTRAINTS_E_INDICES.sql
-- =====================================================================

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



-- =====================================================================
-- SECAO 03_FUNCOES_E_TRIGGERS.sql
-- =====================================================================

-- Funções e triggers extraídos do catálogo PostgreSQL ativo.
-- Inclui as funções SECURITY DEFINER exatamente como estão na origem.
-- Revise permissões EXECUTE e search_path antes de produção em um projeto novo.
SET search_path TO public, extensions, pg_catalog;

CREATE OR REPLACE FUNCTION public._criar_backup_da_loja_com_origem(_organization_id uuid, _origem text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
declare
  v_payload jsonb;
  v_checksum text;
  v_id uuid;
  v_origem text;
begin
  if not (
    public.has_role(auth.uid(),'admin'::public.app_role)
    or public.is_organization_admin(_organization_id)
  ) then
    raise exception 'Apenas administradores da loja podem criar backups.';
  end if;

  v_origem := case
    when _origem in ('manual','automatico','pre_restauracao') then _origem
    else 'manual'
  end;

  v_payload := public.gerar_payload_backup_loja(_organization_id);
  v_checksum := encode(extensions.digest(v_payload::text,'sha256'),'hex');

  insert into public.loja_backups(
    organization_id,gerado_em,expira_em,checksum,origem,criado_por,payload
  )
  values(
    _organization_id,now(),now()+interval '60 days',
    v_checksum,v_origem,auth.uid(),v_payload
  )
  returning id into v_id;

  return v_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.criar_backup_da_loja(_organization_id uuid)
 RETURNS uuid
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select public._criar_backup_da_loja_com_origem(_organization_id,'manual');
$function$
;

CREATE OR REPLACE FUNCTION public.criar_backup_pre_restauracao_da_loja(_organization_id uuid)
 RETURNS uuid
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select public._criar_backup_da_loja_com_origem(_organization_id,'pre_restauracao');
$function$
;

CREATE OR REPLACE FUNCTION public.criar_lead_publico(_organization_slug text, _nome text, _email text DEFAULT NULL::text, _telefone text DEFAULT NULL::text, _mensagem text DEFAULT NULL::text, _produto_id uuid DEFAULT NULL::uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_org_id uuid;
  v_prod_org_id uuid;
  v_lead_id uuid;
begin
  if length(trim(coalesce(_nome,''))) < 2
     or length(trim(coalesce(_nome,''))) > 120 then
    raise exception 'Nome inválido.';
  end if;

  select o.id into v_org_id
  from public.organizations o
  where o.slug = trim(_organization_slug)
    and o.status = 'active'
  limit 1;

  if v_org_id is null then
    raise exception 'Loja não encontrada ou inativa.';
  end if;

  if _produto_id is not null then
    select p.organization_id into v_prod_org_id
    from public.produtos p
    where p.id = _produto_id and p.ativo = true
    limit 1;

    if v_prod_org_id is distinct from v_org_id then
      raise exception 'Produto não pertence a esta loja.';
    end if;
  end if;

  insert into public.leads(
    nome,email,telefone,produto_id,mensagem,
    organization_id,status,source
  )
  values (
    trim(_nome),
    nullif(trim(coalesce(_email,'')),''),
    nullif(trim(coalesce(_telefone,'')),''),
    _produto_id,
    nullif(trim(coalesce(_mensagem,'')),''),
    v_org_id,
    'novo',
    'site'
  )
  returning id into v_lead_id;

  return v_lead_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.crm_preencher_valores_lead()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
BEGIN
  IF NEW.crm_estimated_value IS NULL AND NEW.produto_id IS NOT NULL THEN
    SELECT p.preco
      INTO NEW.crm_estimated_value
    FROM public.produtos p
    WHERE p.id = NEW.produto_id
      AND p.organization_id = NEW.organization_id;
  END IF;
  RETURN NEW;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.excluir_backup_da_loja(_organization_id uuid, _backup_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_deleted integer := 0;
begin
  if not (
    public.has_role(auth.uid(),'admin'::public.app_role)
    or public.is_organization_admin(_organization_id)
  ) then
    raise exception 'Apenas administradores da loja podem excluir backups.';
  end if;

  if _organization_id is null or _backup_id is null then
    raise exception 'Loja ou backup inválido.';
  end if;

  delete from public.loja_backups
  where id = _backup_id
    and organization_id = _organization_id;

  get diagnostics v_deleted = row_count;

  if v_deleted = 0 then
    raise exception 'Backup não encontrado para esta loja.';
  end if;

  return true;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.gerar_payload_backup_loja(_organization_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  select jsonb_build_object(
    'backup_version', 1,
    'gerado_em', now(),
    'organization_id', _organization_id,
    'organization', (
      select to_jsonb(o) from public.organizations o where o.id = _organization_id
    ),
    'categorias', (
      select coalesce(
        jsonb_agg(to_jsonb(c) order by c.ordem,c.id),
        '[]'::jsonb
      )
      from public.categorias c
      where c.organization_id = _organization_id
    ),
    'produtos', (
      select coalesce(
        jsonb_agg(to_jsonb(p) order by p.ordem,p.created_at,p.id),
        '[]'::jsonb
      )
      from public.produtos p
      where p.organization_id = _organization_id
    ),
    'configuracoes', (
      select coalesce(
        jsonb_agg(to_jsonb(c) order by c.chave,c.id),
        '[]'::jsonb
      )
      from public.configuracoes c
      where c.organization_id = _organization_id
    ),
    'leads', (
      select coalesce(
        jsonb_agg(to_jsonb(l) order by l.created_at,l.id),
        '[]'::jsonb
      )
      from public.leads l
      where l.organization_id = _organization_id
    )
  );
$function$
;

CREATE OR REPLACE FUNCTION public.has_role(_user_id uuid, _role app_role)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT _user_id = auth.uid()
     AND EXISTS (
       SELECT 1
       FROM public.user_roles ur
       WHERE ur.user_id = _user_id
         AND ur.role = _role
     )
     AND (
       _role <> 'admin'::public.app_role
       OR (
         NOT EXISTS (
           SELECT 1 FROM public.organization_members m
           WHERE m.user_id = _user_id
         )
         AND NOT EXISTS (
           SELECT 1 FROM public.organizations o
           WHERE o.owner_user_id = _user_id
         )
       )
     );
$function$
;

CREATE OR REPLACE FUNCTION public.initialize_organization_from_legacy(_organization_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  -- Compatibilidade: se houver registros legados sem organization_id,
  -- eles podem ser clonados uma única vez para a loja recém-criada.
  if not exists (
    select 1 from public.organizations where id = _organization_id and status = 'active'
  ) then
    return;
  end if;

  insert into public.categorias(nome,slug,ordem,created_at,updated_at,organization_id)
  select c.nome, c.slug || '-' || substr(_organization_id::text,1,8),
         c.ordem, c.created_at, c.updated_at, _organization_id
  from public.categorias c
  where c.organization_id is null
    and not exists (
      select 1 from public.categorias x
      where x.organization_id = _organization_id and x.slug = c.slug
    );

  insert into public.produtos(
    id,titulo,slug,descricao,imagem_url,preco,preco_antigo,parcelamento,selo,desconto,
    desconto_cor,desconto_ativo,categoria_id,checkout_url,video_url,demo_url,whatsapp_url,
    popup_video_url,popup_video_tipo,popup_imagem_url,secao,tags,comprar_texto,comprar_cor,
    comprar_provedor,comprar_ativo,demo_texto,demo_cor,demo_ativo,destaque,ativo,ordem,
    created_at,updated_at,pix_icone,site_url,site_texto,site_cor,site_ativo,botoes_ordem,
    whatsapp_compartilhar_ativo,whatsapp_compartilhar_cor,whatsapp_compartilhar_texto,
    whatsapp_compartilhar_url,whatsapp_compartilhar_titulo,whatsapp_compartilhar_descricao,
    whatsapp_compartilhar_imagem_url,organization_id,whatsapp_compartilhar_mensagem,
    video_legenda_url,video_legenda_ativa
  )
  select
    gen_random_uuid(),
    p.titulo,
    case when p.slug is null then null else p.slug || '-' || substr(_organization_id::text,1,8) end,
    p.descricao,p.imagem_url,p.preco,p.preco_antigo,p.parcelamento,p.selo,p.desconto,
    p.desconto_cor,p.desconto_ativo,
    null,
    p.checkout_url,p.video_url,p.demo_url,p.whatsapp_url,p.popup_video_url,p.popup_video_tipo,
    p.popup_imagem_url,p.secao,p.tags,p.comprar_texto,p.comprar_cor,p.comprar_provedor,
    p.comprar_ativo,p.demo_texto,p.demo_cor,p.demo_ativo,p.destaque,p.ativo,p.ordem,
    p.created_at,p.updated_at,p.pix_icone,p.site_url,p.site_texto,p.site_cor,p.site_ativo,
    p.botoes_ordem,p.whatsapp_compartilhar_ativo,p.whatsapp_compartilhar_cor,
    p.whatsapp_compartilhar_texto,p.whatsapp_compartilhar_url,p.whatsapp_compartilhar_titulo,
    p.whatsapp_compartilhar_descricao,p.whatsapp_compartilhar_imagem_url,_organization_id,
    p.whatsapp_compartilhar_mensagem,p.video_legenda_url,p.video_legenda_ativa
  from public.produtos p
  where p.organization_id is null
    and not exists (
      select 1 from public.produtos x
      where x.organization_id = _organization_id
        and lower(trim(x.titulo)) = lower(trim(p.titulo))
    );
end;
$function$
;

CREATE OR REPLACE FUNCTION public.is_organization_active(_organization_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.organizations
    where id = _organization_id
      and status = 'active'
  );
$function$
;

CREATE OR REPLACE FUNCTION public.is_organization_admin(_organization_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.organization_members
    where organization_id = _organization_id
      and user_id = auth.uid()
      and role in ('owner','admin')
  );
$function$
;

CREATE OR REPLACE FUNCTION public.is_organization_member(_organization_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.organization_members
    where organization_id = _organization_id
      and user_id = auth.uid()
  );
$function$
;

CREATE OR REPLACE FUNCTION public.normalizar_campos_crm_lead()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
BEGIN
  NEW.crm_stage := COALESCE(NULLIF(trim(NEW.crm_stage), ''), 'novo');
  IF NEW.crm_stage NOT IN ('novo','contato','qualificado','proposta','negociacao','ganho','perdido') THEN
    RAISE EXCEPTION 'Etapa de CRM inválida.';
  END IF;

  NEW.crm_priority := COALESCE(NULLIF(trim(NEW.crm_priority), ''), 'media');
  IF NEW.crm_priority NOT IN ('baixa','media','alta','urgente') THEN
    RAISE EXCEPTION 'Prioridade de CRM inválida.';
  END IF;

  IF NEW.crm_estimated_value IS NOT NULL AND NEW.crm_estimated_value < 0 THEN
    RAISE EXCEPTION 'O valor estimado não pode ser negativo.';
  END IF;

  IF NEW.crm_final_value IS NOT NULL AND NEW.crm_final_value < 0 THEN
    RAISE EXCEPTION 'O valor fechado não pode ser negativo.';
  END IF;

  -- When a deal is marked won, initialize the closed amount from the estimate
  -- unless the operator supplied an explicit closing amount.
  IF NEW.crm_stage = 'ganho' AND NEW.crm_final_value IS NULL THEN
    NEW.crm_final_value := NEW.crm_estimated_value;
  END IF;

  NEW.crm_updated_at := now();
  RETURN NEW;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.organizations_after_insert()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_main_org_id uuid;
begin
  insert into public.organization_members(organization_id,user_id,role)
  values(new.id,new.owner_user_id,'owner')
  on conflict (organization_id,user_id) do nothing;

  insert into public.organization_subscriptions(organization_id,plan_code,status)
  values(new.id,'free','active')
  on conflict (organization_id) do nothing;

  perform public.sync_products_from_main_store(new.id);
  perform public.initialize_organization_from_legacy(new.id);

  -- Novas lojas recebem o mesmo banner de apresentação do YouTube da loja principal.
  select id into v_main_org_id
  from public.organizations
  where slug='ki-vitrine' and status='active'
  order by created_at
  limit 1;

  if v_main_org_id is not null and v_main_org_id <> new.id then
    insert into public.configuracoes(organization_id,chave,valor)
    select new.id,c.chave,c.valor
    from public.configuracoes c
    where c.organization_id=v_main_org_id
      and c.chave in ('banner','titulos_secoes')
      and not exists (
        select 1 from public.configuracoes x
        where x.organization_id=new.id and x.chave=c.chave
      );
  end if;

  if not exists (
    select 1 from public.configuracoes
    where organization_id=new.id and chave='titulos_secoes'
  ) then
    insert into public.configuracoes(organization_id,chave,valor)
    values (
      new.id,
      'titulos_secoes',
      '{"destaque":{"modo":"icone","texto":"Produtos em Destaque","texto_cor":"","texto_tamanho":24,"icone_cor":"#f97316","icone_tamanho":24,"icone_imagem_url":""},"vitrine":{"modo":"icone","texto":"Vitrine Completa","texto_cor":"","texto_tamanho":24,"icone_cor":"#f97316","icone_tamanho":24,"icone_imagem_url":""}}'::jsonb
    );
  end if;

  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.produtos_set_slug()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
declare
  base text;
  candidato text;
  i integer := 1;
begin
  if new.slug is null or new.slug = '' then
    base := public.slugify(coalesce(new.titulo, 'produto'));
    if base = '' then base := 'produto'; end if;
    candidato := base;

    while exists (
      select 1
      from public.produtos p
      where p.organization_id is not distinct from new.organization_id
        and p.slug = candidato
        and p.id <> new.id
    ) loop
      i := i + 1;
      candidato := base || '-' || i;
    end loop;

    new.slug := candidato;
  end if;

  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.public_categorias_por_loja(_organization_slug text)
 RETURNS SETOF jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select to_jsonb(c)
  from public.categorias c
  join public.organizations o on o.id = c.organization_id
  where o.slug = trim(_organization_slug)
    and o.status = 'active'
  order by c.ordem, c.nome, c.id;
$function$
;

CREATE OR REPLACE FUNCTION public.public_configuracao_por_loja(_organization_slug text, _chave text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select c.valor
  from public.configuracoes c
  join public.organizations o on o.id = c.organization_id
  where o.slug = trim(_organization_slug)
    and o.status = 'active'
    and c.chave = _chave
    and c.chave in (
      'banner','ajuda','marca','card_textos',
      'compartilhamento','produto_beneficios','categoria_botoes',
      'botao_ver_mais','titulos_secoes','rodape','favicon'
    )
  limit 1;
$function$
;

CREATE OR REPLACE FUNCTION public.public_produto_por_loja(_organization_slug text, _product_slug text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select to_jsonb(p)
  from public.produtos p
  join public.organizations o on o.id = p.organization_id
  where o.slug = trim(_organization_slug)
    and o.status = 'active'
    and p.slug = _product_slug
    and p.ativo = true
  limit 1;
$function$
;

CREATE OR REPLACE FUNCTION public.public_produtos_por_loja(_organization_slug text)
 RETURNS SETOF jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select to_jsonb(p)
  from public.produtos p
  join public.organizations o on o.id = p.organization_id
  where o.slug = trim(_organization_slug)
    and o.status = 'active'
    and p.ativo = true
  order by p.ordem, p.created_at, p.id;
$function$
;

CREATE OR REPLACE FUNCTION public.restaurar_backup_da_loja(_organization_id uuid, _payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_source_org_id uuid;
  v_source_slug text;
  v_org jsonb;
  v_categories integer := 0;
  v_products integer := 0;
  v_configs integer := 0;
  v_leads integer := 0;
BEGIN
  IF _organization_id IS NULL THEN
    RAISE EXCEPTION 'Loja inválida.';
  END IF;

  IF NOT (
    public.has_role(auth.uid(), 'admin'::public.app_role)
    OR public.is_organization_admin(_organization_id)
  ) THEN
    RAISE EXCEPTION 'Apenas administradores desta loja podem restaurar backups.';
  END IF;

  IF _payload IS NULL OR jsonb_typeof(_payload) <> 'object'
     OR jsonb_typeof(_payload->'organization') <> 'object' THEN
    RAISE EXCEPTION 'Arquivo de backup inválido: organização ausente.';
  END IF;

  IF _payload->>'organization_id' IS DISTINCT FROM _organization_id::text THEN
    RAISE EXCEPTION 'Este backup pertence a outra loja e não pode ser restaurado nesta loja.';
  END IF;

  v_source_org_id := NULLIF(_payload->'organization'->>'id', '')::uuid;
  v_source_slug := NULLIF(trim(_payload->'organization'->>'slug'), '');

  IF v_source_org_id IS DISTINCT FROM _organization_id THEN
    RAISE EXCEPTION 'Este backup pertence a outra loja e não pode ser restaurado nesta loja.';
  END IF;

  IF v_source_slug IS NOT NULL AND EXISTS (
    SELECT 1
    FROM public.organizations o
    WHERE o.slug = v_source_slug
      AND o.id <> _organization_id
  ) THEN
    RAISE EXCEPTION 'O slug do backup já pertence a outra loja.';
  END IF;

  IF NULLIF(trim(_payload->'organization'->>'custom_domain'), '') IS NOT NULL
     AND EXISTS (
       SELECT 1
       FROM public.organizations o
       WHERE o.custom_domain = NULLIF(trim(_payload->'organization'->>'custom_domain'), '')
         AND o.id <> _organization_id
     ) THEN
    RAISE EXCEPTION 'O domínio personalizado do backup já pertence a outra loja.';
  END IF;

  IF jsonb_typeof(_payload->'categorias') <> 'array'
     OR jsonb_typeof(_payload->'produtos') <> 'array'
     OR jsonb_typeof(_payload->'configuracoes') <> 'array'
     OR jsonb_typeof(_payload->'leads') <> 'array' THEN
    RAISE EXCEPTION 'Arquivo de backup inválido: seções obrigatórias ausentes.';
  END IF;

  IF EXISTS (
    SELECT 1 FROM jsonb_array_elements(_payload->'categorias') AS x(item)
    WHERE jsonb_typeof(x.item) <> 'object'
       OR x.item->>'organization_id' IS DISTINCT FROM _organization_id::text
  ) OR EXISTS (
    SELECT 1 FROM jsonb_array_elements(_payload->'produtos') AS x(item)
    WHERE jsonb_typeof(x.item) <> 'object'
       OR x.item->>'organization_id' IS DISTINCT FROM _organization_id::text
  ) OR EXISTS (
    SELECT 1 FROM jsonb_array_elements(_payload->'configuracoes') AS x(item)
    WHERE jsonb_typeof(x.item) <> 'object'
       OR x.item->>'organization_id' IS DISTINCT FROM _organization_id::text
  ) OR EXISTS (
    SELECT 1 FROM jsonb_array_elements(_payload->'leads') AS x(item)
    WHERE jsonb_typeof(x.item) <> 'object'
       OR x.item->>'organization_id' IS DISTINCT FROM _organization_id::text
  ) THEN
    RAISE EXCEPTION 'O backup contém registros que não pertencem a esta loja.';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM jsonb_array_elements(_payload->'produtos') AS p(item)
    WHERE NULLIF(p.item->>'categoria_id', '') IS NOT NULL
      AND NOT EXISTS (
        SELECT 1
        FROM jsonb_array_elements(_payload->'categorias') AS c(item)
        WHERE c.item->>'id' = p.item->>'categoria_id'
          AND c.item->>'organization_id' = _organization_id::text
      )
  ) THEN
    RAISE EXCEPTION 'O backup contém produtos vinculados a categorias de outra loja.';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM jsonb_array_elements(_payload->'leads') AS l(item)
    WHERE NULLIF(l.item->>'produto_id', '') IS NOT NULL
      AND NOT EXISTS (
        SELECT 1
        FROM jsonb_array_elements(_payload->'produtos') AS p(item)
        WHERE p.item->>'id' = l.item->>'produto_id'
          AND p.item->>'organization_id' = _organization_id::text
      )
  ) THEN
    RAISE EXCEPTION 'O backup contém contatos vinculados a produtos de outra loja.';
  END IF;

  v_org := _payload->'organization';

  UPDATE public.organizations
  SET name = COALESCE(v_org->>'name', name),
      slug = COALESCE(v_source_slug, slug),
      description = COALESCE(v_org->>'description', description),
      logo_url = CASE WHEN v_org ? 'logo_url' THEN v_org->>'logo_url' ELSE logo_url END,
      primary_color = COALESCE(v_org->>'primary_color', primary_color),
      custom_domain = CASE WHEN v_org ? 'custom_domain' THEN v_org->>'custom_domain' ELSE custom_domain END,
      updated_at = now()
  WHERE id = _organization_id;

  DELETE FROM public.leads WHERE organization_id = _organization_id;
  DELETE FROM public.produtos WHERE organization_id = _organization_id;
  DELETE FROM public.categorias WHERE organization_id = _organization_id;
  DELETE FROM public.configuracoes WHERE organization_id = _organization_id;

  INSERT INTO public.categorias
  SELECT * FROM jsonb_populate_recordset(NULL::public.categorias, _payload->'categorias');
  GET DIAGNOSTICS v_categories = ROW_COUNT;

  INSERT INTO public.produtos
  SELECT * FROM jsonb_populate_recordset(NULL::public.produtos, _payload->'produtos');
  GET DIAGNOSTICS v_products = ROW_COUNT;

  INSERT INTO public.configuracoes
  SELECT * FROM jsonb_populate_recordset(NULL::public.configuracoes, _payload->'configuracoes');
  GET DIAGNOSTICS v_configs = ROW_COUNT;

  INSERT INTO public.leads
  SELECT * FROM jsonb_populate_recordset(NULL::public.leads, _payload->'leads');
  GET DIAGNOSTICS v_leads = ROW_COUNT;

  RETURN jsonb_build_object(
    'restaurado', true,
    'organization_id', _organization_id,
    'categorias', v_categories,
    'produtos', v_products,
    'configuracoes', v_configs,
    'leads', v_leads,
    'restaurado_em', now()
  );
END;
$function$
;

CREATE OR REPLACE FUNCTION public.rotina_backups_60_dias()
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_catalog'
AS $function$
declare
  v_count integer := 0;
  v_org record;
  v_cycle_start timestamptz;
  v_latest_auto timestamptz;
  v_payload jsonb;
  v_checksum text;
begin
  for v_org in
    select id from public.organizations where status='active'
  loop
    select
      min(gerado_em) filter (where origem='automatico'),
      max(gerado_em) filter (where origem='automatico')
    into v_cycle_start,v_latest_auto
    from public.loja_backups
    where organization_id=v_org.id;

    if v_cycle_start is not null
       and now() >= v_cycle_start + interval '60 days' then
      delete from public.loja_backups
      where organization_id=v_org.id;

      v_payload := public.gerar_payload_backup_loja(v_org.id);
      v_checksum := encode(extensions.digest(v_payload::text,'sha256'),'hex');

      insert into public.loja_backups(
        organization_id,gerado_em,expira_em,checksum,origem,criado_por,payload
      )
      values(
        v_org.id,now(),now()+interval '60 days',
        v_checksum,'automatico',null,v_payload
      );

      v_count := v_count + 1;
      continue;
    end if;

    if v_latest_auto is null
       or now() >= v_latest_auto + interval '7 days' then
      v_payload := public.gerar_payload_backup_loja(v_org.id);
      v_checksum := encode(extensions.digest(v_payload::text,'sha256'),'hex');

      insert into public.loja_backups(
        organization_id,gerado_em,expira_em,checksum,origem,criado_por,payload
      )
      values(
        v_org.id,now(),now()+interval '60 days',
        v_checksum,'automatico',null,v_payload
      );

      v_count := v_count + 1;
    end if;
  end loop;

  return v_count;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.saas_usage(_organization_id uuid)
 RETURNS TABLE(products_count bigint, leads_count bigint, members_count bigint, max_products integer, max_leads integer, max_members integer, plan_code text, plan_name text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT
    (SELECT count(*) FROM public.produtos p WHERE p.organization_id = _organization_id),
    (SELECT count(*) FROM public.leads l WHERE l.organization_id = _organization_id),
    (SELECT count(*) FROM public.organization_members m WHERE m.organization_id = _organization_id),
    p.max_products, p.max_leads, p.max_members, p.code, p.name
  FROM public.organization_subscriptions s
  JOIN public.saas_plans p ON p.code = s.plan_code
  WHERE s.organization_id = _organization_id
    AND (
      public.is_organization_member(_organization_id)
      OR public.has_role(auth.uid(), 'admin'::public.app_role)
    );
$function$
;

CREATE OR REPLACE FUNCTION public.set_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
begin
  new.updated_at = now();
  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.slugify(_txt text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'public'
AS $function$
  select trim(
    both '-' from regexp_replace(
      lower(public.unaccent_fallback(_txt)),
      '[^a-z0-9]+',
      '-',
      'g'
    )
  );
$function$
;

CREATE OR REPLACE FUNCTION public.sync_products_from_main_store(_organization_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_source_org_id uuid;
  v_source_product record;
  v_new_category_id uuid;
begin
  if _organization_id is null then return; end if;

  select id into v_source_org_id
  from public.organizations
  where slug = 'ki-vitrine'
    and status = 'active'
  order by created_at asc
  limit 1;

  if v_source_org_id is null or v_source_org_id = _organization_id then
    return;
  end if;

  insert into public.categorias(nome,slug,ordem,organization_id)
  select c.nome,c.slug,c.ordem,_organization_id
  from public.categorias c
  where c.organization_id = v_source_org_id
    and not exists (
      select 1 from public.categorias t
      where t.organization_id = _organization_id and t.slug = c.slug
    );

  for v_source_product in
    select p.* from public.produtos p
    where p.organization_id = v_source_org_id
    order by p.ordem,p.titulo
  loop
    if exists (
      select 1 from public.produtos t
      where t.organization_id = _organization_id
        and (
          (t.slug is not null and v_source_product.slug is not null and t.slug = v_source_product.slug)
          or lower(trim(t.titulo)) = lower(trim(v_source_product.titulo))
        )
    ) then
      continue;
    end if;

    v_new_category_id := null;

    if v_source_product.categoria_id is not null then
      select t.id into v_new_category_id
      from public.categorias t
      where t.organization_id = _organization_id
        and t.slug = (
          select sc.slug from public.categorias sc
          where sc.id = v_source_product.categoria_id
            and sc.organization_id = v_source_org_id
          limit 1
        )
      limit 1;
    end if;

    insert into public.produtos(
      titulo,slug,descricao,imagem_url,preco,preco_antigo,parcelamento,selo,desconto,
      desconto_cor,desconto_ativo,categoria_id,checkout_url,video_url,demo_url,whatsapp_url,
      popup_video_url,popup_video_tipo,popup_imagem_url,secao,tags,comprar_texto,comprar_cor,
      comprar_provedor,comprar_ativo,demo_texto,demo_cor,demo_ativo,destaque,ativo,ordem,
      pix_icone,site_url,site_texto,site_cor,site_ativo,botoes_ordem,
      whatsapp_compartilhar_ativo,whatsapp_compartilhar_cor,whatsapp_compartilhar_texto,
      whatsapp_compartilhar_url,whatsapp_compartilhar_titulo,whatsapp_compartilhar_descricao,
      whatsapp_compartilhar_imagem_url,organization_id,whatsapp_compartilhar_mensagem,
      video_legenda_url,video_legenda_ativa
    )
    select
      titulo,slug,descricao,imagem_url,preco,preco_antigo,parcelamento,selo,desconto,
      desconto_cor,desconto_ativo,v_new_category_id,checkout_url,video_url,demo_url,whatsapp_url,
      popup_video_url,popup_video_tipo,popup_imagem_url,secao,tags,comprar_texto,comprar_cor,
      comprar_provedor,comprar_ativo,demo_texto,demo_cor,demo_ativo,destaque,ativo,ordem,
      pix_icone,site_url,site_texto,site_cor,site_ativo,botoes_ordem,
      whatsapp_compartilhar_ativo,whatsapp_compartilhar_cor,whatsapp_compartilhar_texto,
      whatsapp_compartilhar_url,whatsapp_compartilhar_titulo,whatsapp_compartilhar_descricao,
      whatsapp_compartilhar_imagem_url,_organization_id,whatsapp_compartilhar_mensagem,
      video_legenda_url,video_legenda_ativa
    from jsonb_populate_record(null::public.produtos, to_jsonb(v_source_product));
  end loop;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.unaccent_fallback(_txt text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'public'
AS $function$
  select translate(
    _txt,
    'áàâãäéèêëíìîïóòôõöúùûüçñÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇÑ',
    'aaaaaeeeeiiiiooooouuuucnAAAAAEEEEIIIIOOOOOUUUUCN'
  );
$function$
;

CREATE OR REPLACE FUNCTION public.validar_atividade_crm_mesma_loja()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.leads l
    WHERE l.id = NEW.lead_id
      AND l.organization_id = NEW.organization_id
  ) THEN
    RAISE EXCEPTION 'O contato selecionado não pertence a esta loja.';
  END IF;

  IF NEW.created_by IS NULL THEN
    NEW.created_by := auth.uid();
  END IF;

  RETURN NEW;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.validar_categoria_da_mesma_loja()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
BEGIN
  IF NEW.organization_id IS NULL THEN
    RAISE EXCEPTION 'Todo produto precisa pertencer a uma loja.';
  END IF;

  IF NEW.categoria_id IS NOT NULL
     AND NOT EXISTS (
       SELECT 1
       FROM public.categorias c
       WHERE c.id = NEW.categoria_id
         AND c.organization_id = NEW.organization_id
     ) THEN
    RAISE EXCEPTION 'A categoria selecionada não pertence a esta loja.';
  END IF;

  RETURN NEW;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.validar_produto_do_lead_mesma_loja()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
BEGIN
  IF NEW.organization_id IS NULL THEN
    RAISE EXCEPTION 'Todo contato precisa estar associado a uma loja.';
  END IF;

  IF NEW.produto_id IS NOT NULL
     AND NOT EXISTS (
       SELECT 1
       FROM public.produtos p
       WHERE p.id = NEW.produto_id
         AND p.organization_id = NEW.organization_id
     ) THEN
    RAISE EXCEPTION 'O produto associado ao contato não pertence a esta loja.';
  END IF;

  RETURN NEW;
END;
$function$
;

CREATE TRIGGER categorias_updated_at BEFORE UPDATE ON categorias FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER configuracoes_updated_at BEFORE UPDATE ON configuracoes FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER crm_activities_mesma_loja BEFORE INSERT OR UPDATE OF lead_id, organization_id ON crm_activities FOR EACH ROW EXECUTE FUNCTION validar_atividade_crm_mesma_loja();

CREATE TRIGGER leads_crm_auto_preco BEFORE INSERT OR UPDATE OF produto_id, organization_id, crm_estimated_value ON leads FOR EACH ROW EXECUTE FUNCTION crm_preencher_valores_lead();

CREATE TRIGGER leads_normalizar_campos_crm BEFORE INSERT OR UPDATE OF crm_stage, crm_priority, crm_notes, crm_follow_up_at, crm_estimated_value, crm_final_value ON leads FOR EACH ROW EXECUTE FUNCTION normalizar_campos_crm_lead();

CREATE TRIGGER leads_produto_mesma_loja BEFORE INSERT OR UPDATE OF organization_id, produto_id ON leads FOR EACH ROW EXECUTE FUNCTION validar_produto_do_lead_mesma_loja();

CREATE TRIGGER organization_subscriptions_updated_at BEFORE UPDATE ON organization_subscriptions FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER organizations_after_insert AFTER INSERT ON organizations FOR EACH ROW EXECUTE FUNCTION organizations_after_insert();

CREATE TRIGGER organizations_updated_at BEFORE UPDATE ON organizations FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER produtos_categoria_mesma_loja BEFORE INSERT OR UPDATE OF organization_id, categoria_id ON produtos FOR EACH ROW EXECUTE FUNCTION validar_categoria_da_mesma_loja();

CREATE TRIGGER produtos_slug_trigger BEFORE INSERT OR UPDATE ON produtos FOR EACH ROW EXECUTE FUNCTION produtos_set_slug();

CREATE TRIGGER produtos_updated_at BEFORE UPDATE ON produtos FOR EACH ROW EXECUTE FUNCTION set_updated_at();



-- =====================================================================
-- SECAO 04_POLITICAS_RLS.sql
-- =====================================================================

-- Políticas atuais de RLS do schema public e da tabela storage.objects.
-- As tabelas public são configuradas com RLS no arquivo 01.
-- Execute depois das funções presentes em 03_FUNCOES_E_TRIGGERS.sql.
SET search_path TO public, extensions, pg_catalog;

CREATE POLICY "Authenticated categories scoped to store" ON public.categorias AS PERMISSIVE FOR SELECT TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_member(organization_id))));

CREATE POLICY "Category admins delete" ON public.categorias AS PERMISSIVE FOR DELETE TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "Category admins insert" ON public.categorias AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "Category admins update" ON public.categorias AS PERMISSIVE FOR UPDATE TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id)))) WITH CHECK (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "Authenticated configs scoped to store" ON public.configuracoes AS PERMISSIVE FOR SELECT TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_member(organization_id))));

CREATE POLICY "Config admins delete" ON public.configuracoes AS PERMISSIVE FOR DELETE TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "Config admins insert" ON public.configuracoes AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "Config admins update" ON public.configuracoes AS PERMISSIVE FOR UPDATE TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id)))) WITH CHECK (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "CRM activities admins delete" ON public.crm_activities AS PERMISSIVE FOR DELETE TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "CRM activities admins insert" ON public.crm_activities AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id)) AND ((created_by IS NULL) OR (created_by = auth.uid()))));

CREATE POLICY "CRM activities admins update" ON public.crm_activities AS PERMISSIVE FOR UPDATE TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id)))) WITH CHECK (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "CRM activities admins view" ON public.crm_activities AS PERMISSIVE FOR SELECT TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "Lead admins delete" ON public.leads AS PERMISSIVE FOR DELETE TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "Lead admins insert CRM" ON public.leads AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "Lead admins update CRM" ON public.leads AS PERMISSIVE FOR UPDATE TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id)))) WITH CHECK (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "Lead admins view" ON public.leads AS PERMISSIVE FOR SELECT TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "Backup admins delete" ON public.loja_backups AS PERMISSIVE FOR DELETE TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "Backup admins insert" ON public.loja_backups AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id)) AND ((criado_por IS NULL) OR (criado_por = auth.uid()))));

CREATE POLICY "Backup admins view" ON public.loja_backups AS PERMISSIVE FOR SELECT TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "Organization admins manage member deletes" ON public.organization_members AS PERMISSIVE FOR DELETE TO authenticated USING ((has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id)));

CREATE POLICY "Organization admins manage member inserts" ON public.organization_members AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK ((has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id)));

CREATE POLICY "Organization admins manage member updates" ON public.organization_members AS PERMISSIVE FOR UPDATE TO authenticated USING ((has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))) WITH CHECK ((has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id)));

CREATE POLICY "Organization members can view members" ON public.organization_members AS PERMISSIVE FOR SELECT TO authenticated USING ((has_role(auth.uid(), 'admin'::app_role) OR is_organization_member(organization_id)));

CREATE POLICY "Members can view their subscription" ON public.organization_subscriptions AS PERMISSIVE FOR SELECT TO authenticated USING ((has_role(auth.uid(), 'admin'::app_role) OR is_organization_member(organization_id)));

CREATE POLICY "Active organizations are public" ON public.organizations AS PERMISSIVE FOR SELECT TO anon, authenticated USING ((status = 'active'::text));

CREATE POLICY "Organization owners and admins can update" ON public.organizations AS PERMISSIVE FOR UPDATE TO authenticated USING (((owner_user_id = auth.uid()) OR is_organization_admin(id))) WITH CHECK (((owner_user_id = auth.uid()) OR is_organization_admin(id)));

CREATE POLICY "Organization owners can delete" ON public.organizations AS PERMISSIVE FOR DELETE TO authenticated USING ((owner_user_id = auth.uid()));

CREATE POLICY "Users can create their own organization" ON public.organizations AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK ((owner_user_id = auth.uid()));

CREATE POLICY "Authenticated products scoped to store" ON public.produtos AS PERMISSIVE FOR SELECT TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_member(organization_id))));

CREATE POLICY "Product admins delete" ON public.produtos AS PERMISSIVE FOR DELETE TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "Product admins insert" ON public.produtos AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "Product admins update" ON public.produtos AS PERMISSIVE FOR UPDATE TO authenticated USING (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id)))) WITH CHECK (((organization_id IS NOT NULL) AND (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin(organization_id))));

CREATE POLICY "SaaS plans are public" ON public.saas_plans AS PERMISSIVE FOR SELECT TO anon, authenticated USING ((active = true));

CREATE POLICY "Users can view their own roles" ON public.user_roles AS PERMISSIVE FOR SELECT TO authenticated USING ((auth.uid() = user_id));

CREATE POLICY "Admins gerenciam arquivos da loja" ON storage.objects AS PERMISSIVE FOR ALL TO authenticated USING (((bucket_id = 'loja'::text) AND
CASE
    WHEN (split_part(name, '/'::text, 1) ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::text) THEN (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin((split_part(name, '/'::text, 1))::uuid))
    ELSE false
END)) WITH CHECK (((bucket_id = 'loja'::text) AND
CASE
    WHEN (split_part(name, '/'::text, 1) ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::text) THEN (has_role(auth.uid(), 'admin'::app_role) OR is_organization_admin((split_part(name, '/'::text, 1))::uuid))
    ELSE false
END));



-- =====================================================================
-- SECAO 05_EXTENSOES_E_STORAGE.sql
-- =====================================================================

-- Extensões registradas como instaladas no banco de origem.
-- Se uma extensão gerenciada não puder ser ativada por SQL, habilite-a no painel
-- Supabase > Database > Extensions e então prossiga.

CREATE EXTENSION IF NOT EXISTS pg_cron WITH SCHEMA pg_catalog;
CREATE EXTENSION IF NOT EXISTS pg_net WITH SCHEMA public;
CREATE EXTENSION IF NOT EXISTS pg_stat_statements WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS supabase_vault WITH SCHEMA vault;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA extensions;

-- O bucket 'loja' existe na origem e é privado.
INSERT INTO storage.buckets
  (id, name, public, file_size_limit, allowed_mime_types)
VALUES
  ('loja', 'loja', false, NULL, NULL)
ON CONFLICT (id) DO UPDATE
SET
  name = EXCLUDED.name,
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

-- Os objetos binários do Storage NÃO estão neste arquivo.
-- Os arquivos precisam ser transferidos separadamente, preservando os caminhos.



-- =====================================================================
-- SECAO 07_GRANTS_E_PERMISSOES.sql
-- =====================================================================

GRANT USAGE ON SCHEMA public TO PUBLIC;
GRANT USAGE ON SCHEMA public TO anon;
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT USAGE ON SCHEMA public TO service_role;
GRANT USAGE ON SCHEMA storage TO anon;
GRANT USAGE ON SCHEMA storage TO authenticated;
GRANT USAGE ON SCHEMA storage TO service_role;
GRANT DELETE ON TABLE public.categorias TO anon;
GRANT INSERT ON TABLE public.categorias TO anon;
GRANT MAINTAIN ON TABLE public.categorias TO anon;
GRANT REFERENCES ON TABLE public.categorias TO anon;
GRANT SELECT ON TABLE public.categorias TO anon;
GRANT TRIGGER ON TABLE public.categorias TO anon;
GRANT TRUNCATE ON TABLE public.categorias TO anon;
GRANT UPDATE ON TABLE public.categorias TO anon;
GRANT DELETE ON TABLE public.categorias TO authenticated;
GRANT INSERT ON TABLE public.categorias TO authenticated;
GRANT MAINTAIN ON TABLE public.categorias TO authenticated;
GRANT REFERENCES ON TABLE public.categorias TO authenticated;
GRANT SELECT ON TABLE public.categorias TO authenticated;
GRANT TRIGGER ON TABLE public.categorias TO authenticated;
GRANT TRUNCATE ON TABLE public.categorias TO authenticated;
GRANT UPDATE ON TABLE public.categorias TO authenticated;
GRANT DELETE ON TABLE public.categorias TO service_role;
GRANT INSERT ON TABLE public.categorias TO service_role;
GRANT MAINTAIN ON TABLE public.categorias TO service_role;
GRANT REFERENCES ON TABLE public.categorias TO service_role;
GRANT SELECT ON TABLE public.categorias TO service_role;
GRANT TRIGGER ON TABLE public.categorias TO service_role;
GRANT TRUNCATE ON TABLE public.categorias TO service_role;
GRANT UPDATE ON TABLE public.categorias TO service_role;
GRANT DELETE ON TABLE public.configuracoes TO anon;
GRANT INSERT ON TABLE public.configuracoes TO anon;
GRANT MAINTAIN ON TABLE public.configuracoes TO anon;
GRANT REFERENCES ON TABLE public.configuracoes TO anon;
GRANT SELECT ON TABLE public.configuracoes TO anon;
GRANT TRIGGER ON TABLE public.configuracoes TO anon;
GRANT TRUNCATE ON TABLE public.configuracoes TO anon;
GRANT UPDATE ON TABLE public.configuracoes TO anon;
GRANT DELETE ON TABLE public.configuracoes TO authenticated;
GRANT INSERT ON TABLE public.configuracoes TO authenticated;
GRANT MAINTAIN ON TABLE public.configuracoes TO authenticated;
GRANT REFERENCES ON TABLE public.configuracoes TO authenticated;
GRANT SELECT ON TABLE public.configuracoes TO authenticated;
GRANT TRIGGER ON TABLE public.configuracoes TO authenticated;
GRANT TRUNCATE ON TABLE public.configuracoes TO authenticated;
GRANT UPDATE ON TABLE public.configuracoes TO authenticated;
GRANT DELETE ON TABLE public.configuracoes TO service_role;
GRANT INSERT ON TABLE public.configuracoes TO service_role;
GRANT MAINTAIN ON TABLE public.configuracoes TO service_role;
GRANT REFERENCES ON TABLE public.configuracoes TO service_role;
GRANT SELECT ON TABLE public.configuracoes TO service_role;
GRANT TRIGGER ON TABLE public.configuracoes TO service_role;
GRANT TRUNCATE ON TABLE public.configuracoes TO service_role;
GRANT UPDATE ON TABLE public.configuracoes TO service_role;
GRANT DELETE ON TABLE public.crm_activities TO anon;
GRANT INSERT ON TABLE public.crm_activities TO anon;
GRANT MAINTAIN ON TABLE public.crm_activities TO anon;
GRANT REFERENCES ON TABLE public.crm_activities TO anon;
GRANT SELECT ON TABLE public.crm_activities TO anon;
GRANT TRIGGER ON TABLE public.crm_activities TO anon;
GRANT TRUNCATE ON TABLE public.crm_activities TO anon;
GRANT UPDATE ON TABLE public.crm_activities TO anon;
GRANT DELETE ON TABLE public.crm_activities TO authenticated;
GRANT INSERT ON TABLE public.crm_activities TO authenticated;
GRANT MAINTAIN ON TABLE public.crm_activities TO authenticated;
GRANT REFERENCES ON TABLE public.crm_activities TO authenticated;
GRANT SELECT ON TABLE public.crm_activities TO authenticated;
GRANT TRIGGER ON TABLE public.crm_activities TO authenticated;
GRANT TRUNCATE ON TABLE public.crm_activities TO authenticated;
GRANT UPDATE ON TABLE public.crm_activities TO authenticated;
GRANT DELETE ON TABLE public.crm_activities TO service_role;
GRANT INSERT ON TABLE public.crm_activities TO service_role;
GRANT MAINTAIN ON TABLE public.crm_activities TO service_role;
GRANT REFERENCES ON TABLE public.crm_activities TO service_role;
GRANT SELECT ON TABLE public.crm_activities TO service_role;
GRANT TRIGGER ON TABLE public.crm_activities TO service_role;
GRANT TRUNCATE ON TABLE public.crm_activities TO service_role;
GRANT UPDATE ON TABLE public.crm_activities TO service_role;
GRANT DELETE ON TABLE public.leads TO anon;
GRANT INSERT ON TABLE public.leads TO anon;
GRANT MAINTAIN ON TABLE public.leads TO anon;
GRANT REFERENCES ON TABLE public.leads TO anon;
GRANT SELECT ON TABLE public.leads TO anon;
GRANT TRIGGER ON TABLE public.leads TO anon;
GRANT TRUNCATE ON TABLE public.leads TO anon;
GRANT UPDATE ON TABLE public.leads TO anon;
GRANT DELETE ON TABLE public.leads TO authenticated;
GRANT INSERT ON TABLE public.leads TO authenticated;
GRANT MAINTAIN ON TABLE public.leads TO authenticated;
GRANT REFERENCES ON TABLE public.leads TO authenticated;
GRANT SELECT ON TABLE public.leads TO authenticated;
GRANT TRIGGER ON TABLE public.leads TO authenticated;
GRANT TRUNCATE ON TABLE public.leads TO authenticated;
GRANT UPDATE ON TABLE public.leads TO authenticated;
GRANT DELETE ON TABLE public.leads TO service_role;
GRANT INSERT ON TABLE public.leads TO service_role;
GRANT MAINTAIN ON TABLE public.leads TO service_role;
GRANT REFERENCES ON TABLE public.leads TO service_role;
GRANT SELECT ON TABLE public.leads TO service_role;
GRANT TRIGGER ON TABLE public.leads TO service_role;
GRANT TRUNCATE ON TABLE public.leads TO service_role;
GRANT UPDATE ON TABLE public.leads TO service_role;
GRANT DELETE ON TABLE public.loja_backups TO anon;
GRANT INSERT ON TABLE public.loja_backups TO anon;
GRANT MAINTAIN ON TABLE public.loja_backups TO anon;
GRANT REFERENCES ON TABLE public.loja_backups TO anon;
GRANT SELECT ON TABLE public.loja_backups TO anon;
GRANT TRIGGER ON TABLE public.loja_backups TO anon;
GRANT TRUNCATE ON TABLE public.loja_backups TO anon;
GRANT UPDATE ON TABLE public.loja_backups TO anon;
GRANT DELETE ON TABLE public.loja_backups TO authenticated;
GRANT INSERT ON TABLE public.loja_backups TO authenticated;
GRANT MAINTAIN ON TABLE public.loja_backups TO authenticated;
GRANT REFERENCES ON TABLE public.loja_backups TO authenticated;
GRANT SELECT ON TABLE public.loja_backups TO authenticated;
GRANT TRIGGER ON TABLE public.loja_backups TO authenticated;
GRANT TRUNCATE ON TABLE public.loja_backups TO authenticated;
GRANT UPDATE ON TABLE public.loja_backups TO authenticated;
GRANT DELETE ON TABLE public.loja_backups TO service_role;
GRANT INSERT ON TABLE public.loja_backups TO service_role;
GRANT MAINTAIN ON TABLE public.loja_backups TO service_role;
GRANT REFERENCES ON TABLE public.loja_backups TO service_role;
GRANT SELECT ON TABLE public.loja_backups TO service_role;
GRANT TRIGGER ON TABLE public.loja_backups TO service_role;
GRANT TRUNCATE ON TABLE public.loja_backups TO service_role;
GRANT UPDATE ON TABLE public.loja_backups TO service_role;
GRANT DELETE ON TABLE public.organization_members TO anon;
GRANT INSERT ON TABLE public.organization_members TO anon;
GRANT MAINTAIN ON TABLE public.organization_members TO anon;
GRANT REFERENCES ON TABLE public.organization_members TO anon;
GRANT SELECT ON TABLE public.organization_members TO anon;
GRANT TRIGGER ON TABLE public.organization_members TO anon;
GRANT TRUNCATE ON TABLE public.organization_members TO anon;
GRANT UPDATE ON TABLE public.organization_members TO anon;
GRANT DELETE ON TABLE public.organization_members TO authenticated;
GRANT INSERT ON TABLE public.organization_members TO authenticated;
GRANT MAINTAIN ON TABLE public.organization_members TO authenticated;
GRANT REFERENCES ON TABLE public.organization_members TO authenticated;
GRANT SELECT ON TABLE public.organization_members TO authenticated;
GRANT TRIGGER ON TABLE public.organization_members TO authenticated;
GRANT TRUNCATE ON TABLE public.organization_members TO authenticated;
GRANT UPDATE ON TABLE public.organization_members TO authenticated;
GRANT DELETE ON TABLE public.organization_members TO service_role;
GRANT INSERT ON TABLE public.organization_members TO service_role;
GRANT MAINTAIN ON TABLE public.organization_members TO service_role;
GRANT REFERENCES ON TABLE public.organization_members TO service_role;
GRANT SELECT ON TABLE public.organization_members TO service_role;
GRANT TRIGGER ON TABLE public.organization_members TO service_role;
GRANT TRUNCATE ON TABLE public.organization_members TO service_role;
GRANT UPDATE ON TABLE public.organization_members TO service_role;
GRANT DELETE ON TABLE public.organization_subscriptions TO anon;
GRANT INSERT ON TABLE public.organization_subscriptions TO anon;
GRANT MAINTAIN ON TABLE public.organization_subscriptions TO anon;
GRANT REFERENCES ON TABLE public.organization_subscriptions TO anon;
GRANT SELECT ON TABLE public.organization_subscriptions TO anon;
GRANT TRIGGER ON TABLE public.organization_subscriptions TO anon;
GRANT TRUNCATE ON TABLE public.organization_subscriptions TO anon;
GRANT UPDATE ON TABLE public.organization_subscriptions TO anon;
GRANT DELETE ON TABLE public.organization_subscriptions TO authenticated;
GRANT INSERT ON TABLE public.organization_subscriptions TO authenticated;
GRANT MAINTAIN ON TABLE public.organization_subscriptions TO authenticated;
GRANT REFERENCES ON TABLE public.organization_subscriptions TO authenticated;
GRANT SELECT ON TABLE public.organization_subscriptions TO authenticated;
GRANT TRIGGER ON TABLE public.organization_subscriptions TO authenticated;
GRANT TRUNCATE ON TABLE public.organization_subscriptions TO authenticated;
GRANT UPDATE ON TABLE public.organization_subscriptions TO authenticated;
GRANT DELETE ON TABLE public.organization_subscriptions TO service_role;
GRANT INSERT ON TABLE public.organization_subscriptions TO service_role;
GRANT MAINTAIN ON TABLE public.organization_subscriptions TO service_role;
GRANT REFERENCES ON TABLE public.organization_subscriptions TO service_role;
GRANT SELECT ON TABLE public.organization_subscriptions TO service_role;
GRANT TRIGGER ON TABLE public.organization_subscriptions TO service_role;
GRANT TRUNCATE ON TABLE public.organization_subscriptions TO service_role;
GRANT UPDATE ON TABLE public.organization_subscriptions TO service_role;
GRANT DELETE ON TABLE public.organizations TO anon;
GRANT INSERT ON TABLE public.organizations TO anon;
GRANT MAINTAIN ON TABLE public.organizations TO anon;
GRANT REFERENCES ON TABLE public.organizations TO anon;
GRANT SELECT ON TABLE public.organizations TO anon;
GRANT TRIGGER ON TABLE public.organizations TO anon;
GRANT TRUNCATE ON TABLE public.organizations TO anon;
GRANT UPDATE ON TABLE public.organizations TO anon;
GRANT DELETE ON TABLE public.organizations TO authenticated;
GRANT INSERT ON TABLE public.organizations TO authenticated;
GRANT MAINTAIN ON TABLE public.organizations TO authenticated;
GRANT REFERENCES ON TABLE public.organizations TO authenticated;
GRANT SELECT ON TABLE public.organizations TO authenticated;
GRANT TRIGGER ON TABLE public.organizations TO authenticated;
GRANT TRUNCATE ON TABLE public.organizations TO authenticated;
GRANT UPDATE ON TABLE public.organizations TO authenticated;
GRANT DELETE ON TABLE public.organizations TO service_role;
GRANT INSERT ON TABLE public.organizations TO service_role;
GRANT MAINTAIN ON TABLE public.organizations TO service_role;
GRANT REFERENCES ON TABLE public.organizations TO service_role;
GRANT SELECT ON TABLE public.organizations TO service_role;
GRANT TRIGGER ON TABLE public.organizations TO service_role;
GRANT TRUNCATE ON TABLE public.organizations TO service_role;
GRANT UPDATE ON TABLE public.organizations TO service_role;
GRANT DELETE ON TABLE public.produtos TO anon;
GRANT INSERT ON TABLE public.produtos TO anon;
GRANT MAINTAIN ON TABLE public.produtos TO anon;
GRANT REFERENCES ON TABLE public.produtos TO anon;
GRANT SELECT ON TABLE public.produtos TO anon;
GRANT TRIGGER ON TABLE public.produtos TO anon;
GRANT TRUNCATE ON TABLE public.produtos TO anon;
GRANT UPDATE ON TABLE public.produtos TO anon;
GRANT DELETE ON TABLE public.produtos TO authenticated;
GRANT INSERT ON TABLE public.produtos TO authenticated;
GRANT MAINTAIN ON TABLE public.produtos TO authenticated;
GRANT REFERENCES ON TABLE public.produtos TO authenticated;
GRANT SELECT ON TABLE public.produtos TO authenticated;
GRANT TRIGGER ON TABLE public.produtos TO authenticated;
GRANT TRUNCATE ON TABLE public.produtos TO authenticated;
GRANT UPDATE ON TABLE public.produtos TO authenticated;
GRANT DELETE ON TABLE public.produtos TO service_role;
GRANT INSERT ON TABLE public.produtos TO service_role;
GRANT MAINTAIN ON TABLE public.produtos TO service_role;
GRANT REFERENCES ON TABLE public.produtos TO service_role;
GRANT SELECT ON TABLE public.produtos TO service_role;
GRANT TRIGGER ON TABLE public.produtos TO service_role;
GRANT TRUNCATE ON TABLE public.produtos TO service_role;
GRANT UPDATE ON TABLE public.produtos TO service_role;
GRANT DELETE ON TABLE public.saas_plans TO anon;
GRANT INSERT ON TABLE public.saas_plans TO anon;
GRANT MAINTAIN ON TABLE public.saas_plans TO anon;
GRANT REFERENCES ON TABLE public.saas_plans TO anon;
GRANT SELECT ON TABLE public.saas_plans TO anon;
GRANT TRIGGER ON TABLE public.saas_plans TO anon;
GRANT TRUNCATE ON TABLE public.saas_plans TO anon;
GRANT UPDATE ON TABLE public.saas_plans TO anon;
GRANT DELETE ON TABLE public.saas_plans TO authenticated;
GRANT INSERT ON TABLE public.saas_plans TO authenticated;
GRANT MAINTAIN ON TABLE public.saas_plans TO authenticated;
GRANT REFERENCES ON TABLE public.saas_plans TO authenticated;
GRANT SELECT ON TABLE public.saas_plans TO authenticated;
GRANT TRIGGER ON TABLE public.saas_plans TO authenticated;
GRANT TRUNCATE ON TABLE public.saas_plans TO authenticated;
GRANT UPDATE ON TABLE public.saas_plans TO authenticated;
GRANT DELETE ON TABLE public.saas_plans TO service_role;
GRANT INSERT ON TABLE public.saas_plans TO service_role;
GRANT MAINTAIN ON TABLE public.saas_plans TO service_role;
GRANT REFERENCES ON TABLE public.saas_plans TO service_role;
GRANT SELECT ON TABLE public.saas_plans TO service_role;
GRANT TRIGGER ON TABLE public.saas_plans TO service_role;
GRANT TRUNCATE ON TABLE public.saas_plans TO service_role;
GRANT UPDATE ON TABLE public.saas_plans TO service_role;
GRANT DELETE ON TABLE public.user_roles TO anon;
GRANT INSERT ON TABLE public.user_roles TO anon;
GRANT MAINTAIN ON TABLE public.user_roles TO anon;
GRANT REFERENCES ON TABLE public.user_roles TO anon;
GRANT SELECT ON TABLE public.user_roles TO anon;
GRANT TRIGGER ON TABLE public.user_roles TO anon;
GRANT TRUNCATE ON TABLE public.user_roles TO anon;
GRANT UPDATE ON TABLE public.user_roles TO anon;
GRANT DELETE ON TABLE public.user_roles TO authenticated;
GRANT INSERT ON TABLE public.user_roles TO authenticated;
GRANT MAINTAIN ON TABLE public.user_roles TO authenticated;
GRANT REFERENCES ON TABLE public.user_roles TO authenticated;
GRANT SELECT ON TABLE public.user_roles TO authenticated;
GRANT TRIGGER ON TABLE public.user_roles TO authenticated;
GRANT TRUNCATE ON TABLE public.user_roles TO authenticated;
GRANT UPDATE ON TABLE public.user_roles TO authenticated;
GRANT DELETE ON TABLE public.user_roles TO service_role;
GRANT INSERT ON TABLE public.user_roles TO service_role;
GRANT MAINTAIN ON TABLE public.user_roles TO service_role;
GRANT REFERENCES ON TABLE public.user_roles TO service_role;
GRANT SELECT ON TABLE public.user_roles TO service_role;
GRANT TRIGGER ON TABLE public.user_roles TO service_role;
GRANT TRUNCATE ON TABLE public.user_roles TO service_role;
GRANT UPDATE ON TABLE public.user_roles TO service_role;

GRANT EXECUTE ON FUNCTION public._criar_backup_da_loja_com_origem(_organization_id uuid, _origem text) TO service_role;
GRANT EXECUTE ON FUNCTION public.criar_backup_da_loja(_organization_id uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.criar_backup_da_loja(_organization_id uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.criar_backup_pre_restauracao_da_loja(_organization_id uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.criar_backup_pre_restauracao_da_loja(_organization_id uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.criar_lead_publico(_organization_slug text, _nome text, _email text, _telefone text, _mensagem text, _produto_id uuid) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.criar_lead_publico(_organization_slug text, _nome text, _email text, _telefone text, _mensagem text, _produto_id uuid) TO anon;
GRANT EXECUTE ON FUNCTION public.criar_lead_publico(_organization_slug text, _nome text, _email text, _telefone text, _mensagem text, _produto_id uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.criar_lead_publico(_organization_slug text, _nome text, _email text, _telefone text, _mensagem text, _produto_id uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.crm_preencher_valores_lead() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.crm_preencher_valores_lead() TO anon;
GRANT EXECUTE ON FUNCTION public.crm_preencher_valores_lead() TO authenticated;
GRANT EXECUTE ON FUNCTION public.crm_preencher_valores_lead() TO service_role;
GRANT EXECUTE ON FUNCTION public.excluir_backup_da_loja(_organization_id uuid, _backup_id uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.excluir_backup_da_loja(_organization_id uuid, _backup_id uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.gerar_payload_backup_loja(_organization_id uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.has_role(_user_id uuid, _role app_role) TO authenticated;
GRANT EXECUTE ON FUNCTION public.has_role(_user_id uuid, _role app_role) TO service_role;
GRANT EXECUTE ON FUNCTION public.initialize_organization_from_legacy(_organization_id uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.is_organization_active(_organization_id uuid) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_organization_active(_organization_id uuid) TO anon;
GRANT EXECUTE ON FUNCTION public.is_organization_active(_organization_id uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_organization_active(_organization_id uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.is_organization_admin(_organization_id uuid) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_organization_admin(_organization_id uuid) TO anon;
GRANT EXECUTE ON FUNCTION public.is_organization_admin(_organization_id uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_organization_admin(_organization_id uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.is_organization_member(_organization_id uuid) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_organization_member(_organization_id uuid) TO anon;
GRANT EXECUTE ON FUNCTION public.is_organization_member(_organization_id uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_organization_member(_organization_id uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.normalizar_campos_crm_lead() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.normalizar_campos_crm_lead() TO anon;
GRANT EXECUTE ON FUNCTION public.normalizar_campos_crm_lead() TO authenticated;
GRANT EXECUTE ON FUNCTION public.normalizar_campos_crm_lead() TO service_role;
GRANT EXECUTE ON FUNCTION public.organizations_after_insert() TO service_role;
GRANT EXECUTE ON FUNCTION public.produtos_set_slug() TO service_role;
GRANT EXECUTE ON FUNCTION public.public_categorias_por_loja(_organization_slug text) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.public_categorias_por_loja(_organization_slug text) TO anon;
GRANT EXECUTE ON FUNCTION public.public_categorias_por_loja(_organization_slug text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.public_categorias_por_loja(_organization_slug text) TO service_role;
GRANT EXECUTE ON FUNCTION public.public_configuracao_por_loja(_organization_slug text, _chave text) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.public_configuracao_por_loja(_organization_slug text, _chave text) TO anon;
GRANT EXECUTE ON FUNCTION public.public_configuracao_por_loja(_organization_slug text, _chave text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.public_configuracao_por_loja(_organization_slug text, _chave text) TO service_role;
GRANT EXECUTE ON FUNCTION public.public_produto_por_loja(_organization_slug text, _product_slug text) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.public_produto_por_loja(_organization_slug text, _product_slug text) TO anon;
GRANT EXECUTE ON FUNCTION public.public_produto_por_loja(_organization_slug text, _product_slug text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.public_produto_por_loja(_organization_slug text, _product_slug text) TO service_role;
GRANT EXECUTE ON FUNCTION public.public_produtos_por_loja(_organization_slug text) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.public_produtos_por_loja(_organization_slug text) TO anon;
GRANT EXECUTE ON FUNCTION public.public_produtos_por_loja(_organization_slug text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.public_produtos_por_loja(_organization_slug text) TO service_role;
GRANT EXECUTE ON FUNCTION public.restaurar_backup_da_loja(_organization_id uuid, _payload jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.restaurar_backup_da_loja(_organization_id uuid, _payload jsonb) TO service_role;
GRANT EXECUTE ON FUNCTION public.rotina_backups_60_dias() TO service_role;
GRANT EXECUTE ON FUNCTION public.saas_usage(_organization_id uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.saas_usage(_organization_id uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.set_updated_at() TO service_role;
GRANT EXECUTE ON FUNCTION public.slugify(_txt text) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.slugify(_txt text) TO anon;
GRANT EXECUTE ON FUNCTION public.slugify(_txt text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.slugify(_txt text) TO service_role;
GRANT EXECUTE ON FUNCTION public.sync_products_from_main_store(_organization_id uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.unaccent_fallback(_txt text) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.unaccent_fallback(_txt text) TO anon;
GRANT EXECUTE ON FUNCTION public.unaccent_fallback(_txt text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.unaccent_fallback(_txt text) TO service_role;
GRANT EXECUTE ON FUNCTION public.validar_atividade_crm_mesma_loja() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.validar_atividade_crm_mesma_loja() TO anon;
GRANT EXECUTE ON FUNCTION public.validar_atividade_crm_mesma_loja() TO authenticated;
GRANT EXECUTE ON FUNCTION public.validar_atividade_crm_mesma_loja() TO service_role;
GRANT EXECUTE ON FUNCTION public.validar_categoria_da_mesma_loja() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.validar_categoria_da_mesma_loja() TO anon;
GRANT EXECUTE ON FUNCTION public.validar_categoria_da_mesma_loja() TO authenticated;
GRANT EXECUTE ON FUNCTION public.validar_categoria_da_mesma_loja() TO service_role;
GRANT EXECUTE ON FUNCTION public.validar_produto_do_lead_mesma_loja() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.validar_produto_do_lead_mesma_loja() TO anon;
GRANT EXECUTE ON FUNCTION public.validar_produto_do_lead_mesma_loja() TO authenticated;
GRANT EXECUTE ON FUNCTION public.validar_produto_do_lead_mesma_loja() TO service_role;



-- =====================================================================
-- SECAO 06_BACKUPS_PGCRON.sql
-- =====================================================================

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


-- =====================================================================
-- REALTIME: public.configuracoes
-- =====================================================================

-- Realtime: a origem tem public.configuracoes na publicacao supabase_realtime.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime')
     AND NOT EXISTS (
       SELECT 1
       FROM pg_publication_tables
       WHERE pubname = 'supabase_realtime'
         AND schemaname = 'public'
         AND tablename = 'configuracoes'
     ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.configuracoes;
  END IF;
END
$$;



-- =====================================================================
-- DEFAULT PRIVILEGES
-- =====================================================================

-- Privilégios padrão observados para objetos criados pelo role postgres no schema public.
-- Os grants padrão para o role interno supabase_admin foram omitidos porque ele é gerenciado pelo Supabase.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT ALL PRIVILEGES ON TABLES TO anon, authenticated, service_role;

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT SELECT, UPDATE, USAGE ON SEQUENCES TO anon, authenticated, service_role;

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT EXECUTE ON FUNCTIONS TO anon, authenticated, service_role;



-- =====================================================================
-- VALIDACAO FINAL
-- =====================================================================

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

