$root = Split-Path -Parent $PSScriptRoot
$skip = @("admin-login.html", "adminhome.html")
$files = Get-ChildItem -Path $root -Filter "*.html" -File | Where-Object { $skip -notcontains $_.Name }

$rxCss = '<link\s+rel="stylesheet"\s+href="css/[^"]+\.css"\s*/?>'
$rxHeaderStd = '(?s)<header[^>]*>\s*<div class="navbar">.*?</nav>\s*</div>\s*</header>'
$rxHeaderHi = '(?s)<header>\s*<div class="navbar">.*?</nav>\s*</div>\s*</header>'

$rxToggle1 = '(?s)//\s*Navbar[^\n]*\n\s*document\.getElementById\("menu-toggle"\)[^;]+;'
$rxToggle2 = '(?s)document\.getElementById\("menu-toggle"\)\.addEventListener\("click"[^;]+\);'

foreach ($f in $files) {
  $c = [IO.File]::ReadAllText($f.FullName)
  $orig = $c

  if ($f.Name -eq "navbar.html") {
    $c = [regex]::Replace($c, $rxCss, '<link rel="stylesheet" href="css/main.css" />', 1)
    if ($c -notmatch 'css/main\.css') {
      $c = $c -replace '</head>', "  <link rel=`"stylesheet`" href=`"css/main.css`" />`r`n</head>"
    }
    [IO.File]::WriteAllText($f.FullName, $c)
    Write-Host "css navbar" $f.Name
    continue
  }

  $c = [regex]::Replace($c, $rxCss, '')
  if ($c -notmatch 'css/main\.css') {
    $c = $c -replace '(</title>)', "`$1`r`n  <link rel=`"stylesheet`" href=`"css/main.css`" />"
  }

  if ($c -match $rxHeaderStd) {
    $c = [regex]::Replace($c, $rxHeaderStd, '<div data-nh-header></div>', 1)
  }
  elseif ($c -match $rxHeaderHi) {
    $c = [regex]::Replace($c, $rxHeaderHi, '<div data-nh-header></div>', 1)
  }

  if ($c -notmatch 'nh-layout\.js') {
    $c = $c -replace '</body>', "  <script src=`"js/nh-layout.js`" defer></script>`r`n</body>"
  }

  $c = [regex]::Replace($c, $rxToggle1, '')
  $c = [regex]::Replace($c, $rxToggle2, '')

  if ($c -ne $orig) {
    [IO.File]::WriteAllText($f.FullName, $c)
    Write-Host "ok" $f.Name
  }
}
