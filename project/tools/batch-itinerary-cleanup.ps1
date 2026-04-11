$ErrorActionPreference = "Stop"
$pages = Join-Path (Split-Path -Parent $PSScriptRoot) "pages"

$itineraryFiles = @(
  "Andaman.html", "ArunachalPradesh.html", "Bali.html", "Bhutan.html", "Dubai.html",
  "Goa.html", "Gujarat.html", "himachal.html", "Karnataka.html", "kasmir.html",
  "Kerala.html", "LehLadakh.html", "Maldives.html", "Meghalaya.html", "Nepal.html",
  "Rajasthan.html", "Sikkim.html", "Singapore.html", "SriLanka.html", "TamilNadu.html",
  "Uttarakhand.html", "UttarPradesh.html", "Vietnam.html"
)

$standardHero = @"
  <!-- Hero -->
  <section class="hero nh-hero-standard">
    <div data-nh-header></div>
    <div class="hero-3d-stage">
    <div id="slideshow">
      <img src="../assets/images/dubai.jpg" class="slide active" alt="" />
      <img src="../assets/images/sii.jpg" class="slide" alt="" />
      <img src="../assets/images/nepal.jpg" class="slide" alt="" />
      <img src="../assets/images/h1.jpg" class="slide" alt="" />
      <img src="../assets/images/simla.jpg" class="slide" alt="" />
      <img src="../assets/images/Kerala.jpg" class="slide" alt="" />
    </div>
    </div>
    <div class="hero-text">
      <h1>Choose Your Destination </h1>
      <span id="changingText">Dubai</span>
    </div>
  </section>
"@

foreach ($name in Get-ChildItem -Path $pages -Filter "*.html" -File | ForEach-Object { $_.Name }) {
  $path = Join-Path $pages $name
  $c = [IO.File]::ReadAllText($path)
  $orig = $c

  $c = [regex]::Replace($c, "\[cite_start\]", "")
  $c = [regex]::Replace($c, "\[cite:\s*\d+\]", "")

  if ($itineraryFiles -contains $name) {
    $c = [regex]::Replace($c, "(?s)<!--\s*Hero\s*-->.*?</section>", $standardHero, 1)
  }

  $c = $c.Replace('<div style="font-family:Arial;text-align:center;margin:0 auto;padding:20px 0;">', '<div class="itinerary-facilities-inline">')
  $c = $c.Replace('<h2 style="font-size:26px;margin-bottom:15px;">Facilities</h2>', '<h2 class="itinerary-facilities-inline__title">Facilities</h2>')
  $c = $c.Replace('<div style="display:flex;justify-content:center;flex-wrap:wrap;gap:40px; font-size:22px;">', '<div class="itinerary-facilities-inline__row">')
  $c = $c.Replace('<div style="display:flex; align-items:center; gap:8px;">', '<div class="itinerary-facilities-inline__item">')

  if ($c -ne $orig) {
    [IO.File]::WriteAllText($path, $c)
    Write-Host "updated" $name
  }
}
