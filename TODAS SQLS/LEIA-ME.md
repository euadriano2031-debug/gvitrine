# GVITRINE — TODAS SQLS

Esta pasta contém os SQLs do **estado estrutural atual** extraídos diretamente do catálogo PostgreSQL do projeto Supabase `jxyhzpvgihfkeduvomlu`.

- Banco: PostgreSQL 17.11
- Captura do catálogo: 10/12/2026 (horário UTC do banco)
- Projeto Supabase de origem: `jxyhzpvgihfkeduvomlu`
- Repositório: público. Dumps com dados privados não são publicados aqui.

## SQLs extraídos do banco ativo

| Arquivo | Conteúdo |
|---|---|
| `00_INVENTARIO_ATUAL.sql` | Inventário e contagem por tabela/loja |
| `01_TIPOS_E_TABELAS.sql` | Enum, colunas, tipos, defaults, tabelas e ativação de RLS |
| `02_CONSTRAINTS_E_INDICES.sql` | PK, FK, UNIQUE, CHECK e índices |
| `03_FUNCOES_E_TRIGGERS.sql` | 29 funções e 12 triggers |
| `04_POLITICAS_RLS.sql` | 34 políticas do schema public e 1 política de Storage |
| `05_EXTENSOES_E_STORAGE.sql` | Extensões instaladas e bucket privado loja |
| `06_BACKUPS_PGCRON.sql` | Rotina pg_cron loja-backups-7d-60d |
| `07_GRANTS_E_PERMISSOES.sql` | Privilégios atuais de schemas, tabelas e funções |
| `08_REALTIME_PUBLICATION.sql` | Publicação Realtime para public.configuracoes |
| `09_DEFAULT_PRIVILEGES.sql` | Privilégios padrão do role postgres no schema public |
| `10_VALIDACAO_SCHEMA.sql` | Contagem de objetos para validar a instalação |
| `11_INSTALACAO_COMPLETA_SCHEMA_ATUAL.sql` | Instalador SQL consolidado, extraído do estado final do banco |

## Estado estrutural capturado

- 11 tabelas no schema public, todas com RLS habilitado.
- 1 tipo ENUM público.
- 39 constraints.
- 31 índices no catálogo (inclui índices gerados por PK/UNIQUE; o arquivo de índices cria os índices não vinculados a constraints).
- 29 funções.
- 12 triggers.
- 34 políticas em public e 1 política em storage.
- 1 bucket privado `loja`.
- Realtime ativo para `public.configuracoes`.
- 1 tarefa pg_cron `loja-backups-7d-60d`.

## Instalação do esquema atual em um projeto novo

Use um projeto Supabase novo e vazio. O projeto Supabase já provisiona schemas gerenciados como `auth` e `storage`; não tente recriá-los manualmente.

**Arquivo recomendado:** `11_INSTALACAO_COMPLETA_SCHEMA_ATUAL.sql`.

Ele consolida as definições extraídas do banco ativo na ordem:
1. Extensões e tipo ENUM.
2. Tabelas e RLS.
3. Constraints e índices.
4. Funções e triggers.
5. Políticas RLS.
6. Extensões e bucket privado.
7. Grants e privilégios.
8. Realtime.
9. Privilégios padrão.
10. Rotina de backup pg_cron.
11. Consulta de validação.

Os arquivos individuais permanecem disponíveis para auditoria e execução por etapas. **Não execute o instalador consolidado e depois os arquivos individuais**, pois o instalador já inclui as definições. A pasta `+'`'+`12_MIGRACOES_APLICADAS`+'`'+` guarda as migrações originais aplicadas, para histórico/auditoria; não as reexecute por cima do instalador final.

## Dados e backup integral

Este snapshot é de estrutura SQL, não contém linhas reais de clientes, usuários Auth, leads, atividades CRM ou payloads de backup.

O script `08_GERAR_BACKUP_INTEGRAL.ps1` gera os dados reais em uma pasta `BACKUP_PRIVADO_*` no computador local. Esses dados podem incluir dados pessoais, hashes de senha, sessões e refresh tokens; mantenha-os fora do GitHub público.

O bucket privado `loja` também contém arquivos binários, que precisam ser copiados separadamente.

## Histórico de migrations

O banco remoto registra 7 versões aplicadas. O histórico remoto desta instância também conserva o conteúdo original no campo `+'`'+`statements`+'`'+`. Os 7 SQLs aplicados foram recuperados e publicados em `+'`'+`12_MIGRACOES_APLICADAS/`+'`'+`. As definições finais atualmente instaladas continuam no instalador consolidado. Não execute migrations antigas por cima desse snapshot.

## Aviso de data

A leitura do banco vivo ocorreu em 10/12/2026. O resultado não pode ser rotulado como snapshot histórico exato de 09/12/2026. Para obter exatamente o estado do dia 09, é necessário um backup/PITR daquela data.

## Importante

- O instalador é para **Supabase novo e vazio**, não para o banco de produção.
- Algumas extensões gerenciadas precisam ser habilitadas no Dashboard antes da execução.
- O SQL reproduz o estado de schema capturado, mas não substitui o backup de dados, Auth, Storage e configurações do projeto.
- A execução em outro projeto deve ser validada pelo `10_VALIDACAO_SCHEMA.sql` e por testes funcionais da aplicação.
