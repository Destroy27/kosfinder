$ErrorActionPreference = 'Stop'

$envFile = Join-Path $PSScriptRoot '..\.env'
if (-not (Test-Path $envFile)) {
  Write-Error 'File .env belum ada. Salin .env.example ke .env lalu isi nilai asli.'
  exit 1
}

$values = @{}
foreach ($line in (Get-Content $envFile)) {
  $trimmed = $line.Trim()
  if ($trimmed -and -not $trimmed.StartsWith('#') -and $trimmed.Contains('=')) {
    $parts = $trimmed.Split('=', 2)
    $values[$parts[0].Trim()] = $parts[1].Trim()
  }
}

foreach ($key in @('SUPABASE_URL', 'SUPABASE_ANON_KEY')) {
  if (-not $values.ContainsKey($key) -or -not $values[$key]) {
    Write-Error "Kunci $key belum diisi di .env"
    exit 1
  }
}

$defines = @(
  ('--dart-define=SUPABASE_URL=' + $values['SUPABASE_URL']),
  ('--dart-define=SUPABASE_ANON_KEY=' + $values['SUPABASE_ANON_KEY'])
)

& flutter build apk --release @defines
