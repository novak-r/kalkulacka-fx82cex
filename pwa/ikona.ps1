# Vykreslí ikonu aplikace (kalkulačka s displejem) v potřebných velikostech.
# Spuštění: powershell -File pwa\ikona.ps1
Add-Type -AssemblyName System.Drawing
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path

function RoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $p.AddArc($x, $y, 2*$r, 2*$r, 180, 90); $p.AddArc($x+$w-2*$r, $y, 2*$r, 2*$r, 270, 90)
  $p.AddArc($x+$w-2*$r, $y+$h-2*$r, 2*$r, 2*$r, 0, 90); $p.AddArc($x, $y+$h-2*$r, 2*$r, 2*$r, 90, 90)
  $p.CloseFigure(); return $p
}

function Draw([int]$size, [string]$file, [bool]$rounded) {
  $b = New-Object System.Drawing.Bitmap $size, $size
  $g = [System.Drawing.Graphics]::FromImage($b)
  $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
  $s = $size / 512.0
  $g.Clear([System.Drawing.Color]::Transparent)
  $bg = [System.Drawing.ColorTranslator]::FromHtml('#2b2d31')
  if ($rounded) { $g.FillPath((New-Object System.Drawing.SolidBrush $bg), (RoundRect 0 0 $size $size (96*$s))) }
  else { $g.Clear($bg) }   # „maskable“: plné pozadí, systém si ho ořízne sám
  # displej (obsah drží v bezpečné zóně 80 %)
  $g.FillPath((New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml('#161616'))), (RoundRect (98*$s) (92*$s) (316*$s) (150*$s) (18*$s)))
  $g.FillPath((New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml('#d3dbcf'))), (RoundRect (112*$s) (106*$s) (288*$s) (122*$s) (8*$s)))
  $ink = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml('#1b1d1f'))
  $f = New-Object System.Drawing.Font 'Cambria', (58*$s), ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
  $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Far'; $sf.LineAlignment = 'Center'
  $g.DrawString([string][char]0x221A + '2', $f, $ink, (New-Object System.Drawing.RectangleF (112*$s), (110*$s), (272*$s), (118*$s)), $sf)
  # klávesy: 3 řady × 4, v horní řadě DEL a AC žluté
  $dark = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml('#46484e'))
  $yel  = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml('#f0b429'))
  for ($r = 0; $r -lt 3; $r++) { for ($c = 0; $c -lt 4; $c++) {
    $x = (98 + $c*82) * $s; $y = (272 + $r*52) * $s
    $br = if ($r -eq 0 -and $c -ge 2) { $yel } else { $dark }
    $g.FillPath($br, (RoundRect $x $y (70*$s) (40*$s) (10*$s)))
  } }
  $b.Save((Join-Path $dir $file), [System.Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $b.Dispose()
}
Draw 512 'icon-512.png' $false
Draw 192 'icon-192.png' $false
Draw 180 'apple-touch-icon.png' $false
Draw 64 'favicon.png' $true
'hotovo'
