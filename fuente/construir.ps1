# Construye ..\index.html a partir de plantilla.html: un solo archivo con las fotos,
# las ilustraciones y la fuente Outfit incrustadas, para que funcione sin internet.
# Uso (en PowerShell, dentro de la carpeta del proyecto):  .\fuente\construir.ps1
$ErrorActionPreference = 'Stop'
$aqui = $PSScriptRoot
$raiz = Split-Path $aqui -Parent
$rec = Join-Path $aqui 'recursos'
$fot = Join-Path $aqui 'fotos'

# Fuente Outfit: busca primero en fuente\fuentes y luego en las fuentes instaladas en Windows
$fd = $null
foreach ($c in (Join-Path $aqui 'fuentes'), "$env:LOCALAPPDATA\Microsoft\Windows\Fonts", "$env:WINDIR\Fonts") {
  if (Test-Path (Join-Path $c 'Outfit-Regular.ttf')) { $fd = $c; break }
}
if (-not $fd) { throw 'Falta la fuente Outfit. Instala Outfit (Regular, SemiBold y ExtraBold) desde Google Fonts o copia los .ttf en fuente\fuentes.' }

function Get-Uri($p, $m) {
  if (-not (Test-Path $p)) { throw "Falta el archivo $p" }
  "data:$m;base64," + [Convert]::ToBase64String([IO.File]::ReadAllBytes($p))
}

$t = [IO.File]::ReadAllText((Join-Path $aqui 'plantilla.html'), [Text.Encoding]::UTF8)

# Cada marca {{...}} de la plantilla se reemplaza por su archivo
$map = [ordered]@{
  '{{F400}}' = (Get-Uri "$fd\Outfit-Regular.ttf"   'font/ttf')
  '{{F600}}' = (Get-Uri "$fd\Outfit-SemiBold.ttf"  'font/ttf')
  '{{F800}}' = (Get-Uri "$fd\Outfit-ExtraBold.ttf" 'font/ttf')
  '{{LOGO}}' = (Get-Uri "$rec\logo-jpl.png"        'image/png')
  '{{BROC}}' = (Get-Uri "$rec\brocoli-senala.png"  'image/png')
  '{{WAVE}}' = (Get-Uri "$rec\brocoli-saluda.png"  'image/png')
  # Historia 1: Cocinas en Vivo
  '{{I3}}'   = (Get-Uri "$rec\tarjeta-cocinas.webp" 'image/webp')
  '{{I5}}'   = (Get-Uri "$fot\cocinas-1.jpg"       'image/jpeg')
  '{{I4}}'   = (Get-Uri "$fot\cocinas-2.jpg"       'image/jpeg')
  '{{I6}}'   = (Get-Uri "$fot\cocinas-3.jpg"       'image/jpeg')
  # Historia 2: Brigadas de Salud
  '{{H2C}}'  = (Get-Uri "$rec\tarjeta-brigadas.jpg" 'image/jpeg')
  '{{J1}}'   = (Get-Uri "$fot\brigadas-1.jpg"      'image/jpeg')
  '{{J2}}'   = (Get-Uri "$fot\brigadas-2.jpg"      'image/jpeg')
  '{{J3}}'   = (Get-Uri "$fot\brigadas-3.jpg"      'image/jpeg')
  # Historia 3: Talleres y aprendizajes
  '{{H3C}}'  = (Get-Uri "$rec\tarjeta-talleres.jpg" 'image/jpeg')
  '{{K1}}'   = (Get-Uri "$fot\talleres-1.jpg"      'image/jpeg')
  '{{K2}}'   = (Get-Uri "$fot\talleres-2.jpg"      'image/jpeg')
  '{{K3}}'   = (Get-Uri "$fot\talleres-3.jpg"      'image/jpeg')
}
foreach ($k in $map.Keys) { $t = $t.Replace($k, $map[$k]) }
if ($t -match '\{\{[A-Z0-9]+\}\}') { throw "La plantilla usa $($Matches[0]) y no tiene archivo asignado en construir.ps1" }

$out = Join-Path $raiz 'index.html'
[IO.File]::WriteAllText($out, $t, (New-Object Text.UTF8Encoding $false))
"Listo: index.html ({0:N1} MB)" -f ((Get-Item $out).Length / 1MB)
