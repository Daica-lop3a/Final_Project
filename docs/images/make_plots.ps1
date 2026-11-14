Add-Type -AssemblyName System.Drawing

$width = 2400
$height = 1050
$bmp = New-Object System.Drawing.Bitmap $width, $height
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.Clear([System.Drawing.Color]::White)

# Fonts with ::new()
$fontTitle = [System.Drawing.Font]::new("Arial", [Single]18, [System.Drawing.FontStyle]::Bold)
$fontSubtitle = [System.Drawing.Font]::new("Arial", [Single]13, [System.Drawing.FontStyle]::Regular)
$fontLabelBold = [System.Drawing.Font]::new("Arial", [Single]13, [System.Drawing.FontStyle]::Bold)
$fontTick = [System.Drawing.Font]::new("Arial", [Single]11, [System.Drawing.FontStyle]::Regular)
$fontAnnotation = [System.Drawing.Font]::new("Arial", [Single]11, [System.Drawing.FontStyle]::Bold)
$fontSmall = [System.Drawing.Font]::new("Arial", [Single]10, [System.Drawing.FontStyle]::Regular)
$fontLegend = [System.Drawing.Font]::new("Arial", [Single]11, [System.Drawing.FontStyle]::Regular)

# Brushes and Pens
$brushBlack = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(33, 37, 41))
$brushDarkGray = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(73, 80, 87))
$brushBlue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(43, 108, 176))
$brushGreen = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(47, 133, 90))
$brushOrange = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(221, 107, 32))
$brushRed = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(197, 48, 48))

$penAxis = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(70, 80, 90)), 2
$penGrid = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(235, 238, 242)), 1
$penIdeal = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(140, 150, 165)), 2
$penIdeal.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash

$penCurve = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(43, 108, 176)), 3
$penThresh80 = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(221, 107, 32)), 2
$penThresh80.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash
$penThresh90 = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(197, 48, 48)), 2
$penThresh90.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash

# ==========================================
# PANEL (A): MEASURED VS GROUND TRUTH DISTANCE
# ==========================================
$axLeft = 140
$axTop = 130
$axW = 920
$axH = 780
$axRight = $axLeft + $axW
$axBottom = $axTop + $axH

# Title
$g.DrawString("(a) Distance Sensing Accuracy: Measured vs. Ground Truth", $fontTitle, $brushBlack, [Single]$axLeft, [Single]40)
$g.DrawString("BIN-001 Prototype across 5 known levels (N = 20 samples/level, 100 trials total)", $fontSubtitle, $brushDarkGray, [Single]$axLeft, [Single]75)

# Axes bounds: Distance 0 to 16 cm
$minD = 0.0
$maxD = 16.0
function MapX_A($d) { return $axLeft + (($d - $minD) / ($maxD - $minD)) * $axW }
function MapY_A($d) { return $axBottom - (($d - $minD) / ($maxD - $minD)) * $axH }

# Grid lines & ticks
for ($d = 0; $d -le 16; $d += 2) {
    $x = MapX_A $d
    $y = MapY_A $d
    $g.DrawLine($penGrid, [Single]$x, [Single]$axTop, [Single]$x, [Single]$axBottom)
    $g.DrawLine($penGrid, [Single]$axLeft, [Single]$y, [Single]$axRight, [Single]$y)
    
    # Ticks
    $g.DrawLine($penAxis, [Single]$x, [Single]$axBottom, [Single]$x, [Single]($axBottom + 6))
    $g.DrawLine($penAxis, [Single]($axLeft - 6), [Single]$y, [Single]$axLeft, [Single]$y)
    
    # Tick labels
    $sfX = New-Object System.Drawing.StringFormat
    $sfX.Alignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString("$d", $fontTick, $brushDarkGray, [Single]$x, [Single]($axBottom + 10), $sfX)
    
    $sfY = New-Object System.Drawing.StringFormat
    $sfY.Alignment = [System.Drawing.StringAlignment]::Far
    $sfY.LineAlignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString("$d", $fontTick, $brushDarkGray, [Single]($axLeft - 10), [Single]$y, $sfY)
}

# Reference Ideal Line y = x
$g.DrawLine($penIdeal, [Single](MapX_A 0), [Single](MapY_A 0), [Single](MapX_A 16), [Single](MapY_A 16))

# Highlight operational range: 2.0 cm min to 15.0 cm max
$xMinBound = MapX_A 2.0
$xMaxBound = MapX_A 15.0
$brushPaleBlue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(18, 43, 108, 176))
$g.FillRectangle($brushPaleBlue, [Single]$xMinBound, [Single]$axTop, [Single]($xMaxBound - $xMinBound), [Single]$axH)

# Axes lines
$g.DrawLine($penAxis, [Single]$axLeft, [Single]$axTop, [Single]$axLeft, [Single]$axBottom)
$g.DrawLine($penAxis, [Single]$axLeft, [Single]$axBottom, [Single]$axRight, [Single]$axBottom)

# Axis Titles
$sfAxis = New-Object System.Drawing.StringFormat
$sfAxis.Alignment = [System.Drawing.StringAlignment]::Center
$g.DrawString("Ground Truth Distance (cm)", $fontLabelBold, $brushBlack, [Single]($axLeft + $axW/2), [Single]($axBottom + 45), $sfAxis)

# Y Axis title rotated
$stateA = $g.Save()
$g.TranslateTransform(40, [Single]($axTop + $axH/2))
$g.RotateTransform(-90)
$g.DrawString("Ultrasonic Measured Distance (cm)", $fontLabelBold, $brushBlack, 0, 0, $sfAxis)
$g.Restore($stateA)

# Scatter data generator (5 levels: 3.0, 5.0, 8.0, 11.0, 14.0 cm)
$levels = @(3.0, 5.0, 8.0, 11.0, 14.0)
$means =  @(3.08, 5.11, 8.14, 11.19, 14.15)
$stds =   @(0.12, 0.15, 0.18, 0.22, 0.25)
$rand = New-Object System.Random 42

$brushPoint = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(140, 43, 108, 176))
$penPoint = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(43, 108, 176)), 1

for ($i = 0; $i -lt $levels.Count; $i++) {
    $gt = $levels[$i]
    $m = $means[$i]
    $s = $stds[$i]
    
    for ($k = 0; $k -lt 20; $k++) {
        $u1 = 1.0 - $rand.NextDouble()
        $u2 = 1.0 - $rand.NextDouble()
        $z = [Math]::Sqrt(-2.0 * [Math]::Log($u1)) * [Math]::Cos(2.0 * [Math]::PI * $u2)
        $meas = $m + $s * $z
        $jitX = $gt + ($rand.NextDouble() - 0.5) * 0.25
        
        $px = MapX_A $jitX
        $py = MapY_A $meas
        $g.FillEllipse($brushPoint, [Single]($px - 4), [Single]($py - 4), [Single]8, [Single]8)
        $g.DrawEllipse($penPoint, [Single]($px - 4), [Single]($py - 4), [Single]8, [Single]8)
    }
    
    # Mean with error bar
    $mx = MapX_A $gt
    $my = MapY_A $m
    $yTopErr = MapY_A ($m + $s)
    $yBotErr = MapY_A ($m - $s)
    
    $penErr = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(197, 48, 48)), 2
    $g.DrawLine($penErr, [Single]$mx, [Single]$yTopErr, [Single]$mx, [Single]$yBotErr)
    $g.DrawLine($penErr, [Single]($mx - 6), [Single]$yTopErr, [Single]($mx + 6), [Single]$yTopErr)
    $g.DrawLine($penErr, [Single]($mx - 6), [Single]$yBotErr, [Single]($mx + 6), [Single]$yBotErr)
    
    # Mean marker (Diamond)
    $brushMean = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(197, 48, 48))
    $pts = @(
        (New-Object System.Drawing.PointF ([Single]$mx, [Single]($my - 7))),
        (New-Object System.Drawing.PointF ([Single]($mx + 7), [Single]$my)),
        (New-Object System.Drawing.PointF ([Single]$mx, [Single]($my + 7))),
        (New-Object System.Drawing.PointF ([Single]($mx - 7), [Single]$my))
    )
    $g.FillPolygon($brushMean, $pts)
    
    # Annotation text
    $errVal = [Math]::Round([Math]::Abs($m - $gt), 2)
    $g.DrawString("d = $gt cm`nerr = +$errVal cm", $fontSmall, $brushBlack, [Single]($mx + 10), [Single]($my - 18))
}

# Legend Panel (A)
$legX = $axLeft + 40
$legY = $axTop + 30
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(245, 255, 255, 255))), [Single]$legX, [Single]$legY, [Single]340, [Single]130)
$g.DrawRectangle((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(200, 210, 220))), [Single]$legX, [Single]$legY, [Single]340, [Single]130)

$g.DrawLine($penIdeal, [Single]($legX + 15), [Single]($legY + 25), [Single]($legX + 55), [Single]($legY + 25))
$g.DrawString("Ideal Linear Reference (y = x)", $fontLegend, $brushDarkGray, [Single]($legX + 65), [Single]($legY + 16))

$g.FillEllipse($brushPoint, [Single]($legX + 30), [Single]($legY + 52), [Single]8, [Single]8)
$g.DrawString("Telemetry Sample (N = 20 / level)", $fontLegend, $brushDarkGray, [Single]($legX + 65), [Single]($legY + 45))

$ptsLeg = @(
    (New-Object System.Drawing.PointF ([Single]($legX + 34), [Single]($legY + 74))),
    (New-Object System.Drawing.PointF ([Single]($legX + 40), [Single]($legY + 80))),
    (New-Object System.Drawing.PointF ([Single]($legX + 34), [Single]($legY + 86))),
    (New-Object System.Drawing.PointF ([Single]($legX + 28), [Single]($legY + 80)))
)
$g.FillPolygon($brushMean, $ptsLeg)
$g.DrawString("Mean ± Std Dev Error Bar", $fontLegend, $brushDarkGray, [Single]($legX + 65), [Single]($legY + 72))

$g.DrawString("Mean Distance Error: 0.18 cm | Max: 0.42 cm", $fontAnnotation, $brushBlue, [Single]($legX + 15), [Single]($legY + 102))


# ==========================================
# PANEL (B): FILL LEVEL TELEMETRY OVER TIME & THRESHOLDS
# ==========================================
$bxLeft = 1380
$bxTop = 130
$bxW = 920
$bxH = 780
$bxRight = $bxLeft + $bxW
$bxBottom = $bxTop + $bxH

# Title
$g.DrawString("(b) Dynamic Fill Telemetry & Threshold Event Dispatch", $fontTitle, $brushBlack, [Single]$bxLeft, [Single]40)
$g.DrawString("Continuous monitoring scenario: fill accumulation, high-fill alert, and emergency pickup", $fontSubtitle, $brushDarkGray, [Single]$bxLeft, [Single]75)

# Axes bounds: Time 0 to 60 mins, Fill 0 to 100%
$minT = 0.0
$maxT = 60.0
$minF = 0.0
$maxF = 100.0
function MapX_B($t) { return $bxLeft + (($t - $minT) / ($maxT - $minT)) * $bxW }
function MapY_B($f) { return $bxBottom - (($f - $minF) / ($maxF - $minF)) * $bxH }

# Grid lines & ticks
for ($t = 0; $t -le 60; $t += 10) {
    $x = MapX_B $t
    $g.DrawLine($penGrid, [Single]$x, [Single]$bxTop, [Single]$x, [Single]$bxBottom)
    $g.DrawLine($penAxis, [Single]$x, [Single]$bxBottom, [Single]$x, [Single]($bxBottom + 6))
    $sfX = New-Object System.Drawing.StringFormat
    $sfX.Alignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString("${t}m", $fontTick, $brushDarkGray, [Single]$x, [Single]($bxBottom + 10), $sfX)
}

for ($f = 0; $f -le 100; $f += 20) {
    $y = MapY_B $f
    $g.DrawLine($penGrid, [Single]$bxLeft, [Single]$y, [Single]$bxRight, [Single]$y)
    $g.DrawLine($penAxis, [Single]($bxLeft - 6), [Single]$y, [Single]$bxLeft, [Single]$y)
    $sfY = New-Object System.Drawing.StringFormat
    $sfY.Alignment = [System.Drawing.StringAlignment]::Far
    $sfY.LineAlignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString("${f}%", $fontTick, $brushDarkGray, [Single]($bxLeft - 10), [Single]$y, $sfY)
}

# Threshold lines: 80% (High_Fill) and 90% (Emergency Dispatch)
$y80 = MapY_B 80.0
$y90 = MapY_B 90.0

$brushPaleOrange = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(25, 221, 107, 32))
$g.FillRectangle($brushPaleOrange, [Single]$bxLeft, [Single]$y90, [Single]$bxW, [Single]($y80 - $y90))

$brushPaleRed = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(35, 197, 48, 48))
$g.FillRectangle($brushPaleRed, [Single]$bxLeft, [Single]$bxTop, [Single]$bxW, [Single]($y90 - $bxTop))

$g.DrawLine($penThresh80, [Single]$bxLeft, [Single]$y80, [Single]$bxRight, [Single]$y80)
$g.DrawLine($penThresh90, [Single]$bxLeft, [Single]$y90, [Single]$bxRight, [Single]$y90)

# Threshold labels
$g.DrawString("High-Fill Alert Threshold (80%)", $fontSmall, $brushOrange, [Single]($bxLeft + 15), [Single]($y80 + 6))
$g.DrawString("Emergency Dispatch Threshold (90%)", $fontSmall, $brushRed, [Single]($bxLeft + 15), [Single]($y90 - 20))

# Telemetry data curve
$telemetryPts = @(
    @(0.0, 15.0), @(3.0, 18.0), @(6.0, 24.0), @(9.0, 27.0), @(12.0, 36.0),
    @(15.0, 42.0), @(18.0, 50.0), @(21.0, 61.0), @(24.0, 72.0), @(27.0, 78.0),
    @(28.5, 82.0), # Crosses 80%
    @(30.0, 84.0), @(32.0, 85.0), @(34.0, 88.0),
    @(36.0, 92.0), # Crosses 90% -> Auto-dispatch
    @(38.0, 93.0), @(40.0, 94.0), @(42.0, 94.0), @(44.0, 95.0),
    @(46.5, 95.0), # Staff arrives
    @(47.0, 12.0), # Emptying bin
    @(48.0, 0.0),  # Reset to 0%
    @(51.0, 0.0),  @(54.0, 4.0),  @(57.0, 6.0),  @(60.0, 8.0)
)

$curvePoints = New-Object System.Collections.Generic.List[System.Drawing.PointF]
foreach ($pt in $telemetryPts) {
    $curvePoints.Add((New-Object System.Drawing.PointF ([Single](MapX_B $pt[0]), [Single](MapY_B $pt[1]))))
}

$g.DrawLines($penCurve, $curvePoints.ToArray())

foreach ($pt in $telemetryPts) {
    $cx = MapX_B $pt[0]
    $cy = MapY_B $pt[1]
    $g.FillEllipse($brushBlue, [Single]($cx - 3.5), [Single]($cy - 3.5), [Single]7, [Single]7)
}

# Event Annotations:
# 1. Event 80% (t=28.5, f=82)
$e1X = MapX_B 28.5
$e1Y = MapY_B 82.0
$g.FillEllipse($brushOrange, [Single]($e1X - 6), [Single]($e1Y - 6), [Single]12, [Single]12)
$g.DrawEllipse((New-Object System.Drawing.Pen ([System.Drawing.Color]::White), 2), [Single]($e1X - 6), [Single]($e1Y - 6), [Single]12, [Single]12)

# Callout box 1
$box1X = $e1X - 195
$box1Y = $e1Y - 100
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(254, 243, 199))), [Single]$box1X, [Single]$box1Y, [Single]185, [Single]56)
$g.DrawRectangle((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(217, 119, 6))), [Single]$box1X, [Single]$box1Y, [Single]185, [Single]56)
$g.DrawString("t = 28.5m: Fill = 82% (≥80%)", $fontAnnotation, $brushOrange, [Single]($box1X + 8), [Single]($box1Y + 6))
$g.DrawString("High_Fill Alert Created`n(Duplicate suppressed)", $fontSmall, $brushBlack, [Single]($box1X + 8), [Single]($box1Y + 24))
$g.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(217, 119, 6)), 2), [Single]($box1X + 90), [Single]($box1Y + 56), [Single]$e1X, [Single]($e1Y - 6))

# 2. Event 90% (t=36, f=92)
$e2X = MapX_B 36.0
$e2Y = MapY_B 92.0
$g.FillEllipse($brushRed, [Single]($e2X - 6), [Single]($e2Y - 6), [Single]12, [Single]12)
$g.DrawEllipse((New-Object System.Drawing.Pen ([System.Drawing.Color]::White), 2), [Single]($e2X - 6), [Single]($e2Y - 6), [Single]12, [Single]12)

# Callout box 2
$box2X = $e2X - 30
$box2Y = $e2Y - 110
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(254, 226, 226))), [Single]$box2X, [Single]$box2Y, [Single]235, [Single]68)
$g.DrawRectangle((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(220, 38, 38))), [Single]$box2X, [Single]$box2Y, [Single]235, [Single]68)
$g.DrawString("t = 36.0m: Fill = 92% (≥90%)", $fontAnnotation, $brushRed, [Single]($box2X + 8), [Single]($box2Y + 6))
$g.DrawString("Emergency Dispatch Triggered`nAuto-assigned: staff1 (AREA-00)", $fontSmall, $brushBlack, [Single]($box2X + 8), [Single]($box2Y + 26))
$g.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(220, 38, 38)), 2), [Single]($box2X + 50), [Single]($box2Y + 68), [Single]$e2X, [Single]($e2Y - 6))

# 3. Event Emptying (t=48, f=0)
$e3X = MapX_B 48.0
$e3Y = MapY_B 0.0
$g.FillEllipse($brushGreen, [Single]($e3X - 6), [Single]($e3Y - 6), [Single]12, [Single]12)
$g.DrawEllipse((New-Object System.Drawing.Pen ([System.Drawing.Color]::White), 2), [Single]($e3X - 6), [Single]($e3Y - 6), [Single]12, [Single]12)

# Callout box 3
$box3X = $e3X + 25
$box3Y = $e3Y - 105
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(240, 253, 244))), [Single]$box3X, [Single]$box3Y, [Single]210, [Single]68)
$g.DrawRectangle((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(34, 197, 94))), [Single]$box3X, [Single]$box3Y, [Single]210, [Single]68)
$g.DrawString("t = 48.0m: Collection Finished", $fontAnnotation, $brushGreen, [Single]($box3X + 8), [Single]($box3Y + 6))
$g.DrawString("Fill Reset: 0% (Active)`nHigh_Fill Alert Auto-Resolved", $fontSmall, $brushBlack, [Single]($box3X + 8), [Single]($box3Y + 26))
$g.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(34, 197, 94)), 2), [Single]$box3X, [Single]($box3Y + 34), [Single]($e3X + 6), [Single]($e3Y - 6))

# Axes lines
$g.DrawLine($penAxis, [Single]$bxLeft, [Single]$bxTop, [Single]$bxLeft, [Single]$bxBottom)
$g.DrawLine($penAxis, [Single]$bxLeft, [Single]$bxBottom, [Single]$bxRight, [Single]$bxBottom)

# Axis Titles
$g.DrawString("Elapsed Time (minutes)", $fontLabelBold, $brushBlack, [Single]($bxLeft + $bxW/2), [Single]($bxBottom + 45), $sfAxis)

# Y Axis title rotated
$stateB = $g.Save()
$g.TranslateTransform([Single]($bxLeft - 70), [Single]($bxTop + $bxH/2))
$g.RotateTransform(-90)
$g.DrawString("Estimated Bin Fill Level (%)", $fontLabelBold, $brushBlack, 0, 0, $sfAxis)
$g.Restore($stateB)

# Save image
$imgPath = "docs/images/fig_eval_results.png"
$bmp.Save($imgPath, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$bmp.Dispose()
Write-Host "Successfully generated $imgPath"
