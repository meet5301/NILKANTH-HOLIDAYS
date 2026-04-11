$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$pages = Join-Path $root "pages"

function Patch-Footers([string]$text) {
  $t = [regex]::Replace($text, "(?s)\s*<footer class=""site-footer"">.*?</footer>", "`r`n  <div data-nh-footer></div>")
  $t = [regex]::Replace($t, "(?s)\s*<footer>\s*<div class=""footer-grid"">.*?</footer>", "`r`n  <div data-nh-footer></div>")
  $t = [regex]::Replace($t, "(?s)\s*<!-- Footer -->\s*<footer>\s*<p>.*?</p>\s*</footer>", "`r`n  <div data-nh-footer></div>")
  $t = [regex]::Replace($t, "(?s)\s*<footer>\s*<p>.*?2025 Nilkanth Holidays.*?</p>\s*</footer>", "`r`n  <div data-nh-footer></div>")
  $t
}

function Patch-Paths([string]$c) {
  $c = $c.Replace('href="css/', 'href="../css/')
  $c = $c.Replace("href='css/", "href='../css/")
  $c = $c.Replace('src="js/', 'src="../js/')
  $c = $c.Replace("src='js/", "src='../js/")
  $c = $c.Replace('href="assets/', 'href="../assets/')
  $c = $c.Replace('src="assets/', 'src="../assets/')
  $c = $c.Replace('"assets/images/', '"../assets/images/')
  $c = $c.Replace("'assets/images/", "'../assets/images/")
  $c
}

# 1) Footers + move
Get-ChildItem -Path $root -Filter "*.html" -File | ForEach-Object {
  $raw = [IO.File]::ReadAllText($_.FullName)
  $patched = Patch-Footers $raw
  [IO.File]::WriteAllText($_.FullName, $patched)
}

New-Item -ItemType Directory -Force -Path $pages | Out-Null
Get-ChildItem -Path $root -Filter "*.html" -File | ForEach-Object {
  Move-Item -LiteralPath $_.FullName -Destination (Join-Path $pages $_.Name) -Force
}

# 2) Root entry redirect
$redirect = @"
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <meta http-equiv="refresh" content="0;url=pages/index.html">
  <link rel="canonical" href="https://nilkanthholidays.in/pages/index.html">
  <title>Nilkanth Holidays</title>
</head>
<body>
  <p style="font-family:system-ui,sans-serif;padding:2rem">Opening site… <a href="pages/index.html">Continue</a></p>
</body>
</html>
"@
[IO.File]::WriteAllText((Join-Path $root "index.html"), $redirect.TrimStart())

# 3) Fix paths inside pages
Get-ChildItem -Path $pages -Filter "*.html" -File | ForEach-Object {
  $c = [IO.File]::ReadAllText($_.FullName)
  $n = Patch-Paths $c
  if ($n -ne $c) {
    [IO.File]::WriteAllText($_.FullName, $n)
  }
}

Write-Host "Done. HTML is under pages/; root index.html redirects to pages/index.html"
