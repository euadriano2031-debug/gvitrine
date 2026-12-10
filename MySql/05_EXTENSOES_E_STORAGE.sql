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
