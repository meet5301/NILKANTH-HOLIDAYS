$root = Split-Path -Parent $PSScriptRoot
$htmlFiles = Get-ChildItem -Path $root -Filter "*.html" -File | Where-Object { $_.FullName -notmatch "\\vendor\\" }
$rxSrc = 'src="(?!https?://|//|assets/|data:)([^"]+\.(?:jpg|jpeg|png|gif|webp|JPG|JPEG|PNG|GIF|WEBP))"'
$rxHref = 'href="(?!https?://|//|assets/|#|mailto:|tel:)([^"]+\.(?:jpg|jpeg|png|gif|webp|JPG|JPEG|PNG|GIF|WEBP|ico))"'
$rxImgProp = 'img:\s*"(?!https?://|assets/)([^"]+\.(?:jpg|jpeg|png|gif|webp))"'
foreach ($f in $htmlFiles) {
  $c = [IO.File]::ReadAllText($f.FullName)
  $orig = $c
  $c = [regex]::Replace($c, $rxSrc, 'src="assets/images/$1"', [Text.RegularExpressions.RegexOptions]::IgnoreCase)
  $c = [regex]::Replace($c, $rxHref, 'href="assets/images/$1"', [Text.RegularExpressions.RegexOptions]::IgnoreCase)
  $c = [regex]::Replace($c, $rxImgProp, 'img: "assets/images/$1"', [Text.RegularExpressions.RegexOptions]::IgnoreCase)
  if ($c -ne $orig) {
    [IO.File]::WriteAllText($f.FullName, $c)
    Write-Host "patched" $f.Name
  }
}
