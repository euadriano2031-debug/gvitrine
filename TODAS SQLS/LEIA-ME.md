# GVITRINE — TODAS SQLS

Pasta consolidada com o snapshot estrutural SQL capturado diretamente do banco ativo Supabase.

- Projeto: jxyhzpvgihfkeduvomlu
- PostgreSQL: 17.11
- Captura estrutural: 10/12/2026 (horário do banco)
- Repositório atual: público. Não coloque dados privados nesta pasta do Git.

## Conteúdo

| Ordem | Arquivo | Finalidade |
|---:|---|---|
| 00 | 00_INVENTARIO_ATUAL.sql | Consultas de conferência |
| 01 | 01_TIPOS_E_TABELAS.sql | Tipos, colunas e tabelas |
| 02 | 02_CONSTRAINTS_E_INDICES.sql | Chaves, constraints e índices |
| 03 | 03_FUNCOES_E_TRIGGERS.sql | Funções e triggers |
| 04 | 04_POLITICAS_RLS.sql | Políticas de Row Level Security |
| 05 | 05_EXTENSOES_E_STORAGE.sql | Extensões e bucket privado |
| 06 | 06_BACKUPS_PGCRON.sql | Rotina de backup via pg_cron |
| 07 | 07_GRANTS_E_PERMISSOES.sql | Privilégios de tabelas, schemas e funções |
| 08 | 08_GERAR_BACKUP_INTEGRAL.ps1 | Exporta dados reais para uma pasta local privada |

## Como gerar o backup integral local

O repositório contém apenas SQL estrutural. Um dump integral pode conter:
- dados pessoais de leads/clientes;
- hashes de senhas, sessões e refresh tokens do Supabase Auth;
- payloads privados da tabela loja_backups;
- arquivos binários do bucket privado loja.

Como o repositório é público, os arquivos reais não são versionados aqui. O script PowerShell gera a pasta BACKUP_PRIVADO_YYYYMMDD_HHMMSS, excluída pelo .gitignore.

### Pré-requisitos no Windows

1. Instale Supabase CLI, Docker Desktop e PostgreSQL 17 (incluindo pg_dump e psql).
2. Abra PowerShell e execute: supabase login
3. Confirme: supabase --version, pg_dump --version e psql --version
4. Na pasta TODAS SQLS, execute:

    Set-ExecutionPolicy -Scope Process Bypass
    .\08_GERAR_BACKUP_INTEGRAL.ps1

O script solicita a connection string do banco antigo com entrada oculta. Não compartilhe essa string. Os dumps do Auth e da aplicação ficam somente no computador local.

A CLI também baixa os objetos binários do Storage do bucket loja. O backup inclui o schema/dados da aplicação, os dados Auth e o histórico de migrations. Os objetos do Storage são arquivos, não SQL.

## Ordem para instalação estrutural em projeto novo

Em um Supabase novo e vazio, revise e execute nesta ordem:

1. 01_TIPOS_E_TABELAS.sql
2. 02_CONSTRAINTS_E_INDICES.sql
3. 03_FUNCOES_E_TRIGGERS.sql
4. 04_POLITICAS_RLS.sql
5. 05_EXTENSOES_E_STORAGE.sql (habilite as extensões gerenciadas necessárias no Dashboard antes, quando exigido)
6. 07_GRANTS_E_PERMISSOES.sql
7. 06_BACKUPS_PGCRON.sql

O arquivo 00 é somente diagnóstico. Não execute os SQLs de estrutura no banco de produção existente.

## Limitações e aviso de data

A consulta ao vivo anterior foi realizada em 10/12/2026. O material não é um snapshot histórico exato de 09/12/2026. Para reconstruir exatamente o dia 09, é necessário um backup/PITR daquela data.

A exportação padrão da Supabase CLI exclui schemas gerenciados como auth, storage e schemas de extensões; por isso o script exporta auth separadamente e copia os arquivos Storage. O arquivo 04_AUTH_PRIVADO.sql é extremamente sensível e nunca deve ser publicado.

## Documentação oficial

- https://supabase.com/docs/guides/platform/migrating-within-supabase/backup-restore
- https://supabase.com/docs/reference/cli/supabase-config
- https://supabase.com/kb/troubleshooting/migrating-auth-users-between-projects
