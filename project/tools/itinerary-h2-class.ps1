$pages = Join-Path (Split-Path -Parent $PSScriptRoot) "pages"
Get-ChildItem -Path $pages -Filter "*.html" -File | ForEach-Object {
  $c = [IO.File]::ReadAllText($_.FullName)
  $n = $c.Replace('<h2 style="text-align:center;margin:30px 0;">', '<h2 class="nh-itinerary-pick-title">')
  if ($n -ne $c) {
    [IO.File]::WriteAllText($_.FullName, $n)
    Write-Host $_.Name
  }
}
