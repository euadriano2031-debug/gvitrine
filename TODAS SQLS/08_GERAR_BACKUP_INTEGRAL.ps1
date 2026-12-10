#requires -Version 5.1
<#
GVITRINE - BACKUP INTEGRAL LOCAL (NAO PUBLICAR NO GITHUB)
Origem: jxyhzpvgihfkeduvomlu
Gera roles, schema, dados de tabelas da aplicacao, dados do Auth,
historico de migrations, arquivos binarios do Storage, inventario e checksums.
Os arquivos sao gravados em BACKUP_PRIVADO_YYYYMMDD_HHMMSS, ignorado pelo Git.
NAO copie essa pasta para um repositorio publico.
#>

$ErrorActionPreference = "Stop"
$ProjectRef = "jxyhzpvgihfkeduvomlu"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$BackupDir = Join-Path $ScriptDir "BACKUP_PRIVADO_$Stamp"
$StorageDir = Join-Path $BackupDir "STORAGE"
$StructureDir = Join-Path $BackupDir "ESTRUTURA_SQL"

function Assert-Command([string]$Name) {
  if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
    throw "Comando '$Name' nao encontrado. Instale-o e adicione-o ao PATH."
  }
}
function Invoke-Checked([string]$Exe, [string[]]$Args, [string]$Step) {
  Write-Host ""
  Write-Host "[$Step]" -ForegroundColor Cyan
  & $Exe @Args
  if ($LASTEXITCODE -ne 0) {
    throw "Falha em '$Step' (codigo $LASTEXITCODE). Os arquivos ja gerados foram mantidos em: $BackupDir"
  }
}

Assert-Command "supabase"
Assert-Command "pg_dump"
Assert-Command "psql"
New-Item -ItemType Directory -Force -Path $BackupDir,$StorageDir,$StructureDir | Out-Null

Write-Host "Projeto de origem: $ProjectRef" -ForegroundColor Yellow
Write-Host "Destino local e privado: $BackupDir" -ForegroundColor Yellow

# Pede a connection string sem exibir a senha digitada.
$SecureUrl = Read-Host "Cole a connection string do banco antigo (entrada oculta)" -AsSecureString
$Bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureUrl)
try {
  $env:OLD_DB_URL = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($Bstr)
}
finally {
  [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($Bstr)
}
if ([string]::IsNullOrWhiteSpace($env:OLD_DB_URL) -or
    -not $env:OLD_DB_URL.StartsWith("postgres")) {
  throw "Connection string invalida."
}

try {
  Invoke-Checked "supabase" @(
    "db","dump","--remote=$($env:OLD_DB_URL)",
    "-f",(Join-Path $BackupDir "01_ROLES.sql"),
    "--role-only"
  ) "Exportar roles"

  Invoke-Checked "supabase" @(
    "db","dump","--remote=$($env:OLD_DB_URL)",
    "-f",(Join-Path $BackupDir "02_SCHEMA.sql")
  ) "Exportar estrutura do banco"

  Invoke-Checked "supabase" @(
    "db","dump","--remote=$($env:OLD_DB_URL)",
    "-f",(Join-Path $BackupDir "03_DADOS_PUBLICOS.sql"),
    "--use-copy","--data-only",
    "-x","storage.buckets_vectors",
    "-x","storage.vector_indexes"
  ) "Exportar dados da aplicacao"

  # Auth: inclui hashes de senha, sessoes, refresh tokens e outros dados sensiveis.
  Invoke-Checked "pg_dump" @(
    "--dbname=$($env:OLD_DB_URL)",
    "--data-only","--schema=auth",
    "--no-owner","--no-acl",
    "--file",(Join-Path $BackupDir "04_AUTH_PRIVADO.sql")
  ) "Exportar usuarios e dados Auth"

  Invoke-Checked "supabase" @(
    "db","dump","--remote=$($env:OLD_DB_URL)",
    "-f",(Join-Path $BackupDir "05_HISTORICO_SCHEMA.sql"),
    "--schema","supabase_migrations"
  ) "Exportar estrutura do historico"

  Invoke-Checked "supabase" @(
    "db","dump","--remote=$($env:OLD_DB_URL)",
    "-f",(Join-Path $BackupDir "06_HISTORICO_DADOS.sql"),
    "--use-copy","--data-only",
    "--schema","supabase_migrations"
  ) "Exportar dados do historico"

  # Guardar o snapshot estrutural junto do backup local.
  $SqlNames = @(
    "00_INVENTARIO_ATUAL.sql",
    "01_TIPOS_E_TABELAS.sql",
    "02_CONSTRAINTS_E_INDICES.sql",
    "03_FUNCOES_E_TRIGGERS.sql",
    "04_POLITICAS_RLS.sql",
    "05_EXTENSOES_E_STORAGE.sql",
    "06_BACKUPS_PGCRON.sql",
    "07_GRANTS_E_PERMISSOES.sql"
  )
  foreach ($Name in $SqlNames) {
    $Source = Join-Path $ScriptDir $Name
    if (Test-Path $Source) {
      Copy-Item -LiteralPath $Source -Destination (Join-Path $StructureDir $Name) -Force
    }
  }

  # Download recursivo dos objetos binarios do bucket privado loja.
  # Supabase CLI deve estar autenticada com "supabase login".
  Invoke-Checked "supabase" @(
    "storage","cp","ss:///loja",$StorageDir,
    "--recursive","--experimental",
    "--remote=$ProjectRef"
  ) "Baixar arquivos do bucket loja"

  $InventorySql = @'
SELECT jsonb_build_object(
  'captured_at', now(),
  'project_ref', 'jxyhzpvgihfkeduvomlu',
  'postgres_version', current_setting('server_version'),
  'counts', jsonb_build_object(
    'organizations',(SELECT count(*) FROM public.organizations),
    'user_roles',(SELECT count(*) FROM public.user_roles),
    'saas_plans',(SELECT count(*) FROM public.saas_plans),
    'organization_members',(SELECT count(*) FROM public.organization_members),
    'organization_subscriptions',(SELECT count(*) FROM public.organization_subscriptions),
    'categorias',(SELECT count(*) FROM public.categorias),
    'produtos',(SELECT count(*) FROM public.produtos),
    'configuracoes',(SELECT count(*) FROM public.configuracoes),
    'leads',(SELECT count(*) FROM public.leads),
    'crm_activities',(SELECT count(*) FROM public.crm_activities),
    'loja_backups',(SELECT count(*) FROM public.loja_backups),
    'auth_users',(SELECT count(*) FROM auth.users),
    'auth_identities',(SELECT count(*) FROM auth.identities),
    'storage_buckets',(SELECT count(*) FROM storage.buckets),
    'storage_objects',(SELECT count(*) FROM storage.objects),
    'migrations',(SELECT count(*) FROM supabase_migrations.schema_migrations)
  )
);
'@
  $Inventory = & psql $env:OLD_DB_URL -X -v ON_ERROR_STOP=1 -A -t -c $InventorySql
  if ($LASTEXITCODE -ne 0) { throw "Falha ao consultar o inventario do banco." }
  $Inventory | Set-Content -LiteralPath (Join-Path $BackupDir "inventario.json") -Encoding UTF8

  $HashLines = Get-ChildItem -LiteralPath $BackupDir -File -Recurse |
    Where-Object { $_.Name -ne "checksums.sha256" } |
    ForEach-Object {
      $Hash = Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256
      $Relative = $_.FullName.Substring($BackupDir.Length + 1)
      "$($Hash.Hash)  $Relative"
    }
  $HashLines | Set-Content -LiteralPath (Join-Path $BackupDir "checksums.sha256") -Encoding UTF8

  Write-Host ""
  Write-Host "BACKUP GERADO." -ForegroundColor Green
  Write-Host "Pasta privada: $BackupDir" -ForegroundColor Green
  Write-Host "Mantenha essa pasta fora do GitHub publico." -ForegroundColor Yellow
}
finally {
  Remove-Item Env:OLD_DB_URL -ErrorAction SilentlyContinue
  $env:OLD_DB_URL = $null
}
