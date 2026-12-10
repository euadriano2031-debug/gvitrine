# GVITRINE — TODAS SQLS

Esta pasta reúne os SQLs atuais do banco Supabase em execução, extraídos do catálogo PostgreSQL e do histórico remoto de migrações.

- Projeto Supabase: jxyhzpvgihfkeduvomlu
- PostgreSQL: 17.11
- Captura ao vivo do catálogo: 10/12/2026 (UTC do banco)
- O repositório é público; dumps com dados privados não são armazenados aqui.

## SQL estrutural atual

| Arquivo | Conteúdo |
|---|---|
| 00_INVENTARIO_ATUAL.sql | Inventário e conferência das quantidades |
| 01_TIPOS_E_TABELAS.sql | Enum, colunas, defaults, tabelas e RLS |
| 02_CONSTRAINTS_E_INDICES.sql | 39 constraints e índices |
| 03_FUNCOES_E_TRIGGERS.sql | 29 funções e 12 triggers extraídos do banco vivo |
| 04_POLITICAS_RLS.sql | 34 políticas públicas e 1 política de Storage |
| 05_EXTENSOES_E_STORAGE.sql | Extensões instaladas e bucket privado loja |
| 06_BACKUPS_PGCRON.sql | Rotina pg_cron loja-backups-7d-60d |
| 07_GRANTS_E_PERMISSOES.sql | Privilégios dos schemas, tabelas e funções |
| 08_REALTIME_PUBLICATION.sql | Realtime para public.configuracoes |
| 09_DEFAULT_PRIVILEGES.sql | Privilégios padrão do role postgres no schema public |
| 10_VALIDACAO_SCHEMA.sql | Conferência estrutural após instalação |
| 11_INSTALACAO_COMPLETA_SCHEMA_ATUAL.sql | Instalador único consolidado do estado final atual |

## Migrações SQL realmente aplicadas

A pasta 12_MIGRACOES_APLICADAS contém os 7 textos SQL originais recuperados do campo statements da tabela supabase_migrations.schema_migrations do projeto remoto. São os scripts que o Supabase registra como aplicados:

1. 20261012073507 — tenant_admin_isolation
2. 20261012074129 — tenant_reference_integrity
3. 20261012074232 — isolate_public_storefront_reads
4. 20261012080602 — restore_neutral_admin_active_tab_color
5. 20261012085125 — crm_kanban_leads
6. 20261012085201 — crm_manual_lead_insert
7. 20261012092658 — crm_commercial_values

## Estado observado no banco

- 11 tabelas no schema public, todas com RLS habilitado.
- 1 tipo ENUM público.
- 39 constraints.
- 31 índices no catálogo (incluindo índices criados por PK/UNIQUE).
- 29 funções.
- 12 triggers ativos.
- 34 políticas em public e 1 política em storage.
- 1 bucket privado chamado loja.
- Realtime habilitado para public.configuracoes.
- 1 rotina pg_cron chamada loja-backups-7d-60d.

## Como instalar o estado estrutural atual

Para reproduzir o estado final do banco num Supabase novo e vazio, use o arquivo 11_INSTALACAO_COMPLETA_SCHEMA_ATUAL.sql. Ele reúne extensões, enum, tabelas, constraints, índices, funções, triggers, RLS, Storage, grants, Realtime, privilégios padrão, cron e conferência final.

Não execute o instalador consolidado e depois todos os arquivos individuais, pois ele já contém as definições desses arquivos. Os arquivos individuais existem para consulta/auditoria e execução por etapas.

Os arquivos em 12_MIGRACOES_APLICADAS são histórico original. Não os execute depois do instalador final, pois isso tentaria reaplicar alterações já refletidas no estado atual. O banco remoto registra as 7 versões aplicadas; os textos SQL foram recuperados e arquivados nesta pasta.

## O que não é SQL estrutural

A estrutura do banco não contém as linhas reais de clientes, usuários Auth, leads, atividades CRM nem payloads de backup. A exportação integral de dados é feita separadamente pelo script 08_GERAR_BACKUP_INTEGRAL.ps1, que grava os dumps em uma pasta local privada. Os arquivos de Auth podem incluir hashes de senha, sessões e refresh tokens; por isso não são enviados ao repositório público.

O bucket privado loja contém objetos binários, que precisam ser baixados separadamente. O SQL cria o bucket e sua política, mas não carrega os binários.

## Aviso sobre a data

A captura ao vivo do banco ocorreu em 10/12/2026. Portanto, estes arquivos representam o estado visto nessa data, não um snapshot histórico exato de 09/12/2026. Para reconstruir exatamente 09/12, é necessário um backup/PITR daquela data.

## Observações importantes

- O instalador destina-se a um projeto Supabase novo e vazio, nunca ao banco de produção.
- O Supabase já provisiona schemas gerenciados como auth e storage; não tente recriá-los manualmente.
- Algumas extensões gerenciadas precisam ser habilitadas em Dashboard → Database → Extensions antes de executar o instalador.
- A estrutura SQL foi extraída e conferida contra o catálogo atual, mas não foi executada num projeto de destino nesta sessão. Valide com 10_VALIDACAO_SCHEMA.sql e faça testes funcionais da aplicação antes de colocar o novo projeto em produção.
- O backup integral de dados, usuários e arquivos é separado e permanece local/privado.

## Documentação

- https://supabase.com/docs/guides/platform/migrating-within-supabase/backup-restore
- https://supabase.com/docs/reference/cli/supabase-config