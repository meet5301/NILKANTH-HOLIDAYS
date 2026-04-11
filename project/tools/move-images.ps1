$root = Split-Path -Parent $PSScriptRoot
$dest = Join-Path $root "assets\images"
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Get-ChildItem -LiteralPath $root -File | Where-Object {
  $_.Extension -match '^\.(jpg|jpeg|png|gif|webp)$'
} | ForEach-Object {
  Move-Item -LiteralPath $_.FullName -Destination $dest -Force -ErrorAction SilentlyContinue
}
Write-Host "Done. Count:" (Get-ChildItem $dest -File -ErrorAction SilentlyContinue | Measure-Object).Count
