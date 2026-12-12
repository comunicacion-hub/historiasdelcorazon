param([string]$Src, [string]$Out)
# Recorta una ilustración sobre fondo blanco a un rectángulo 4:3 que contiene todo el dibujo,
# con un margen arriba (para el número de la tarjeta) y a los lados, apoyado en el borde de abajo.
Add-Type -AssemblyName PresentationCore, WindowsBase, System.Drawing

function Read-Image($path) {
  $fs = [IO.File]::OpenRead($path)
  try {
    $dec = [Windows.Media.Imaging.BitmapDecoder]::Create($fs, [Windows.Media.Imaging.BitmapCreateOptions]::None, [Windows.Media.Imaging.BitmapCacheOption]::OnLoad)
    $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add($dec.Frames[0])
    $ms = New-Object IO.MemoryStream
    $enc.Save($ms); $ms.Position = 0
    return [System.Drawing.Bitmap]::new($ms)
  } finally { $fs.Dispose() }
}

$b = Read-Image $Src
$iw = $b.Width; $ih = $b.Height
$x0 = $iw; $y0 = $ih; $x1 = 0; $y1 = 0
for ($y = 0; $y -lt $ih; $y += 3) {
  for ($x = 0; $x -lt $iw; $x += 3) {
    $c = $b.GetPixel($x, $y)
    if ([Math]::Min($c.R, [Math]::Min($c.G, $c.B)) -lt 225) {
      if ($x -lt $x0) { $x0 = $x }; if ($x -gt $x1) { $x1 = $x }
      if ($y -lt $y0) { $y0 = $y }; if ($y -gt $y1) { $y1 = $y }
    }
  }
}
"$([IO.Path]::GetFileName($Src)) ${iw}x$ih  dibujo x $x0-$x1  y $y0-$y1"

$cw = $x1 - $x0; $ch = ($ih - $y0)          # el dibujo llega hasta abajo
$ms = [int]($cw * 0.03)                      # margen a los lados
$H = [Math]::Max([int]($ch / 0.92), [int](($cw + 2 * $ms) * 3 / 4))   # ~8% de margen arriba
$W = [int]($H * 4 / 3)
$left = [int](($x0 + $x1) / 2 - $W / 2)
$top = $ih - $H

$r = New-Object System.Drawing.Bitmap $W, $H
$g = [System.Drawing.Graphics]::FromImage($r)
$g.Clear([System.Drawing.Color]::White)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
# solo la parte que cae dentro de la imagen; lo que sobra queda en blanco
$sx = [Math]::Max(0, $left); $sy = [Math]::Max(0, $top)
$ex = [Math]::Min($iw, $left + $W); $ey = [Math]::Min($ih, $top + $H)
$srcR = New-Object System.Drawing.Rectangle $sx, $sy, ($ex - $sx), ($ey - $sy)
$dstR = New-Object System.Drawing.Rectangle ($sx - $left), ($sy - $top), ($ex - $sx), ($ey - $sy)
$g.DrawImage($b, $dstR, $srcR, [System.Drawing.GraphicsUnit]::Pixel)
$g.Dispose()

$jpg = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$p = New-Object System.Drawing.Imaging.EncoderParameters 1
$p.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), 88L
$r.Save($Out, $jpg, $p)
"$([IO.Path]::GetFileName($Out)) ${W}x$H (desde x=$left y=$top)  $([math]::Round((Get-Item $Out).Length/1KB))KB"
