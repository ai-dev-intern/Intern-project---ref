$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$templatePath = Join-Path $repoRoot '.env.example'
$envPath = Join-Path $repoRoot '.env'
$uploadsPath = (Join-Path $repoRoot 'uploads').Replace('\', '/')

if (Test-Path $envPath) {
  throw 'A .env file already exists. It was left unchanged; back it up before replacing it.'
}

$content = [System.IO.File]::ReadAllText($templatePath)

function Set-EnvValue {
  param(
    [string]$Content,
    [string]$Name,
    [string]$Value
  )

  $pattern = "(?m)^#?$([regex]::Escape($Name))=.*$"
  $line = "$Name=`"$Value`""

  if ([regex]::IsMatch($Content, $pattern)) {
    return [regex]::Replace($Content, $pattern, $line)
  }

  if (-not $Content.EndsWith("`n")) {
    $Content += "`r`n"
  }

  return "$Content$line`r`n"
}

function New-LocalSecret {
  $bytes = New-Object byte[] 48
  $generator = [System.Security.Cryptography.RandomNumberGenerator]::Create()
  try {
    $generator.GetBytes($bytes)
  }
  finally {
    $generator.Dispose()
  }

  return [Convert]::ToBase64String($bytes)
}

$values = [ordered]@{
  DATABASE_URL = 'postgresql://postiz-local:postiz-local-pwd@localhost:5432/postiz-db-local'
  REDIS_URL = 'redis://localhost:6379'
  JWT_SECRET = New-LocalSecret
  MAIN_URL = 'http://localhost:4200'
  FRONTEND_URL = 'http://localhost:4200'
  NEXT_PUBLIC_BACKEND_URL = 'http://localhost:3000'
  BACKEND_INTERNAL_URL = 'http://localhost:3000'
  TEMPORAL_ADDRESS = 'localhost:7233'
  STORAGE_PROVIDER = 'local'
  UPLOAD_DIRECTORY = $uploadsPath
  NEXT_PUBLIC_UPLOAD_STATIC_DIRECTORY = 'uploads'
  ENCRYPTION_PROVIDER = 'local'
  ENCRYPTION_KEY = New-LocalSecret
  DISABLE_REGISTRATION = 'false'
  IS_GENERAL = 'true'
  NODE_ENV = 'development'
}

foreach ($entry in $values.GetEnumerator()) {
  $content = Set-EnvValue -Content $content -Name $entry.Key -Value $entry.Value
}

$encoding = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($envPath, $content, $encoding)
New-Item -ItemType Directory -Path $uploadsPath -Force | Out-Null

Write-Output 'Created ignored .env from .env.example with local-only settings and generated secrets.'
Write-Output 'Created the local uploads directory.'