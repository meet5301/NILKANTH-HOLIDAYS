$root = Split-Path -Parent $PSScriptRoot
Get-ChildItem -Path $root -Filter "*.html" -File | ForEach-Object {
  $c = [IO.File]::ReadAllText($_.FullName)
  $n = [regex]::Replace($c, "(?s)<script>\s*\}\);\s*", "<script>`r`n", 1)
  if ($n -ne $c) {
    [IO.File]::WriteAllText($_.FullName, $n)
    Write-Host "fixed" $_.Name
  }
}
