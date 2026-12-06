param([string]$Destination = (Join-Path $env:LOCALAPPDATA 'EnergyBank\Backups'))
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
New-Item -ItemType Directory -Force -Path $Destination | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$temp = Join-Path $Destination "energy-bank-$stamp.partial"
$final = Join-Path $Destination "energy-bank-$stamp.sql"
try {
  & npx.cmd wrangler d1 export energy-bank-db --remote --output $temp
  if ($LASTEXITCODE -ne 0 -or !(Test-Path $temp) -or (Get-Item $temp).Length -eq 0) { throw 'D1 export failed' }
  Move-Item -LiteralPath $temp -Destination $final
  Get-FileHash -Algorithm SHA256 -LiteralPath $final | Select-Object -ExpandProperty Hash | Set-Content "$final.sha256"
  Write-Output "Backup saved: $final"
} finally {
  if (Test-Path $temp) { Remove-Item -LiteralPath $temp -Force }
}
