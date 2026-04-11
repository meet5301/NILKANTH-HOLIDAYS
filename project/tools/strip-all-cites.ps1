$pages = Join-Path (Split-Path -Parent $PSScriptRoot) "pages"
Get-ChildItem -Path $pages -Filter "*.html" -File | ForEach-Object {
  $c = [IO.File]::ReadAllText($_.FullName)
  $n = [regex]::Replace($c, "\[cite_start\]", "")
  $n = [regex]::Replace($n, "\[cite:[^\]]*\]", "")
  if ($n -ne $c) {
    [IO.File]::WriteAllText($_.FullName, $n)
    Write-Host "cite-clean" $_.Name
  }
}
