# Erzeugt die PWA-Icons der HP-Lernkartei (Ginkgoblatt, Variante "Blatt auf Gruen")
# Ausfuehren:  powershell -NoProfile -ExecutionPolicy Bypass -File make-icons.ps1
Add-Type -AssemblyName System.Drawing

$green  = [System.Drawing.ColorTranslator]::FromHtml("#4E8D68")
$cream  = [System.Drawing.ColorTranslator]::FromHtml("#F5FAF2")
$cream2 = [System.Drawing.ColorTranslator]::FromHtml("#D8ECD8")

function LeafPath {
  # Breiter Faecher mit schmaler Mittelkerbe (Ginkgo), keilfoermig zum Stiel
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $p.AddBezier(50,72,45,65,26,50,12,38)
  $p.AddBezier(12,38,7,33,9,25,17,22)
  $p.AddBezier(17,22,28,17.5,40,17,47.5,21.5)
  $p.AddBezier(47.5,21.5,48.8,22.5,49.6,24.5,50,30)
  $p.AddBezier(50,30,50.4,24.5,51.2,22.5,52.5,21.5)
  $p.AddBezier(52.5,21.5,60,17,72,17.5,83,22)
  $p.AddBezier(83,22,91,25,93,33,88,38)
  $p.AddBezier(88,38,74,50,55,65,50,72)
  $p.CloseFigure()
  return $p
}
function HalfPath {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $p.AddLine(50,72,50,30)
  $p.AddBezier(50,30,50.4,24.5,51.2,22.5,52.5,21.5)
  $p.AddBezier(52.5,21.5,60,17,72,17.5,83,22)
  $p.AddBezier(83,22,91,25,93,33,88,38)
  $p.AddBezier(88,38,74,50,55,65,50,72)
  $p.CloseFigure()
  return $p
}
function StemPath {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $p.AddBezier(50,71,50,80,48.5,87,44,94)
  return $p
}
function RoundRectPath([float]$x,[float]$y,[float]$w,[float]$h,[float]$r){
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = 2*$r
  $p.AddArc($x,$y,$d,$d,180,90)
  $p.AddArc($x+$w-$d,$y,$d,$d,270,90)
  $p.AddArc($x+$w-$d,$y+$h-$d,$d,$d,0,90)
  $p.AddArc($x,$y+$h-$d,$d,$d,90,90)
  $p.CloseFigure()
  return $p
}

function New-Icon([int]$size,[bool]$rounded,[double]$leafScale,[string]$file){
  $bmp = New-Object System.Drawing.Bitmap($size,$size,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.Clear([System.Drawing.Color]::Transparent)
  $s = $size/100.0
  $g.ScaleTransform($s,$s)
  $bgBrush = New-Object System.Drawing.SolidBrush($green)
  if($rounded){
    # Abgerundete Kachel, Ecken transparent (purpose "any")
    $rr = RoundRectPath 0 0 100 100 24
    $g.FillPath($bgBrush,$rr)
    $rr.Dispose()
  } else {
    # Vollflaechig (maskable / apple-touch) - leicht ueberzeichnen gegen AA-Raender
    $g.FillRectangle($bgBrush,-1,-1,102,102)
  }
  # Blatt um das Zentrum (50,54) skalieren
  $g.TranslateTransform(50,54)
  $g.ScaleTransform($leafScale,$leafScale)
  $g.TranslateTransform(-50,-54)
  $b1 = New-Object System.Drawing.SolidBrush($cream)
  $b2 = New-Object System.Drawing.SolidBrush($cream2)
  $leaf = LeafPath
  $half = HalfPath
  $stem = StemPath
  $g.FillPath($b1,$leaf)
  $g.FillPath($b2,$half)
  $pen = New-Object System.Drawing.Pen($cream,4.5)
  $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $pen.EndCap   = [System.Drawing.Drawing2D.LineCap]::Round
  $g.DrawPath($pen,$stem)
  $out = Join-Path $PSScriptRoot $file
  $bmp.Save($out,[System.Drawing.Imaging.ImageFormat]::Png)
  $pen.Dispose(); $b1.Dispose(); $b2.Dispose(); $bgBrush.Dispose()
  $leaf.Dispose(); $half.Dispose(); $stem.Dispose(); $g.Dispose(); $bmp.Dispose()
  Write-Host "OK  $file ($size x $size)"
}

New-Icon 192 $true  0.78 "icon-192.png"
New-Icon 512 $true  0.78 "icon-512.png"
New-Icon 192 $false 0.60 "icon-maskable-192.png"
New-Icon 512 $false 0.60 "icon-maskable-512.png"
New-Icon 180 $false 0.74 "apple-touch-icon.png"
Write-Host "Fertig."
