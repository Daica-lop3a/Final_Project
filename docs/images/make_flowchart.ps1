Add-Type -AssemblyName System.Drawing

$width = 1600
$height = 2100
$bmp = New-Object System.Drawing.Bitmap $width, $height
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.Clear([System.Drawing.Color]::White)

# Fonts
$fontHeader = [System.Drawing.Font]::new("Arial", [Single]18, [System.Drawing.FontStyle]::Bold)
$fontSubtitle = [System.Drawing.Font]::new("Arial", [Single]12, [System.Drawing.FontStyle]::Regular)
$fontMain = [System.Drawing.Font]::new("Arial", [Single]12, [System.Drawing.FontStyle]::Bold)
$fontSub = [System.Drawing.Font]::new("Arial", [Single]10, [System.Drawing.FontStyle]::Regular)
$fontDecision = [System.Drawing.Font]::new("Arial", [Single]11, [System.Drawing.FontStyle]::Bold)
$fontLabel = [System.Drawing.Font]::new("Arial", [Single]10, [System.Drawing.FontStyle]::Bold)

# Colors
$cBlueBg = [System.Drawing.Color]::FromArgb(235, 248, 255)
$cBlueBorder = [System.Drawing.Color]::FromArgb(49, 130, 206)
$cTealBg = [System.Drawing.Color]::FromArgb(230, 255, 250)
$cTealBorder = [System.Drawing.Color]::FromArgb(49, 151, 149)
$cAmberBg = [System.Drawing.Color]::FromArgb(254, 252, 191)
$cAmberBorder = [System.Drawing.Color]::FromArgb(214, 158, 46)
$cOrangeBg = [System.Drawing.Color]::FromArgb(255, 245, 240)
$cOrangeBorder = [System.Drawing.Color]::FromArgb(221, 107, 32)
$cGreenBg = [System.Drawing.Color]::FromArgb(240, 255, 244)
$cGreenBorder = [System.Drawing.Color]::FromArgb(56, 161, 105)

$cDark = [System.Drawing.Color]::FromArgb(45, 55, 72)
$cMuted = [System.Drawing.Color]::FromArgb(113, 128, 150)
$brushDark = New-Object System.Drawing.SolidBrush $cDark
$brushMuted = New-Object System.Drawing.SolidBrush $cMuted

$sfCenter = New-Object System.Drawing.StringFormat
$sfCenter.Alignment = [System.Drawing.StringAlignment]::Center
$sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center

# Header
$g.DrawString("End-to-End Firmware, Ingestion, & Threshold Evaluation Flow", $fontHeader, $brushDark, [Single]($width/2), [Single]40, $sfCenter)
$g.DrawString("Operational logic mapping sensor measurement, duplicate suppression, and emergency dispatch (Table 2)", $fontSubtitle, $brushMuted, [Single]($width/2), [Single]75, $sfCenter)

function DrawRectBlock($g, $rect, $bgCol, $borderCol, $main, $sub) {
    $brush = New-Object System.Drawing.SolidBrush $bgCol
    $pen = New-Object System.Drawing.Pen $borderCol, 2
    $r = 10
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddArc($rect.X, $rect.Y, $r, $r, 180, 90)
    $path.AddArc($rect.Right - $r, $rect.Y, $r, $r, 270, 90)
    $path.AddArc($rect.Right - $r, $rect.Bottom - $r, $r, $r, 0, 90)
    $path.AddArc($rect.X, $rect.Bottom - $r, $r, $r, 90, 90)
    $path.CloseFigure()
    
    $g.FillPath($brush, $path)
    $g.DrawPath($pen, $path)
    
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString($main, $fontMain, $brushDark, [Single]($rect.X + $rect.Width/2), [Single]($rect.Y + $rect.Height/2 - 10), $sf)
    $g.DrawString($sub, $fontSub, $brushMuted, [Single]($rect.X + $rect.Width/2), [Single]($rect.Y + $rect.Height/2 + 12), $sf)
}

function DrawPillBlock($g, $rect, $bgCol, $borderCol, $main) {
    $brush = New-Object System.Drawing.SolidBrush $bgCol
    $pen = New-Object System.Drawing.Pen $borderCol, 2
    $r = $rect.Height
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddArc($rect.X, $rect.Y, $r, $r, 90, 180)
    $path.AddArc($rect.Right - $r, $rect.Y, $r, $r, 270, 180)
    $path.CloseFigure()
    $g.FillPath($brush, $path)
    $g.DrawPath($pen, $path)
    
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString($main, $fontMain, $brushDark, [Single]($rect.X + $rect.Width/2), [Single]($rect.Y + $rect.Height/2), $sf)
}

function DrawDiamondBlock($g, $cx, $cy, $w, $h, $bgCol, $borderCol, $text) {
    $pts = @(
        (New-Object System.Drawing.PointF ([Single]$cx, [Single]($cy - $h/2))),
        (New-Object System.Drawing.PointF ([Single]($cx + $w/2), [Single]$cy)),
        (New-Object System.Drawing.PointF ([Single]$cx, [Single]($cy + $h/2))),
        (New-Object System.Drawing.PointF ([Single]($cx - $w/2), [Single]$cy))
    )
    $brush = New-Object System.Drawing.SolidBrush $bgCol
    $pen = New-Object System.Drawing.Pen $borderCol, 2
    $g.FillPolygon($brush, $pts)
    $g.DrawPolygon($pen, $pts)
    
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString($text, $fontDecision, $brushDark, [Single]$cx, [Single]$cy, $sf)
}

function DrawLineArrow($g, $x1, $y1, $x2, $y2, $color, $label) {
    $pen = New-Object System.Drawing.Pen $color, 2
    $pen.CustomEndCap = New-Object System.Drawing.Drawing2D.AdjustableArrowCap 5, 5
    $g.DrawLine($pen, [Single]$x1, [Single]$y1, [Single]$x2, [Single]$y2)
    
    if (-not [string]::IsNullOrEmpty($label)) {
        $midX = ($x1 + $x2) / 2
        $midY = ($y1 + $y2) / 2
        $bg = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(250, 255, 255, 255))
        $g.FillRectangle($bg, [Single]($midX - 25), [Single]($midY - 10), [Single]50, [Single]20)
        $sf = New-Object System.Drawing.StringFormat
        $sf.Alignment = [System.Drawing.StringAlignment]::Center
        $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
        $bText = New-Object System.Drawing.SolidBrush $color
        $g.DrawString($label, $fontLabel, $bText, [Single]$midX, [Single]$midY, $sf)
    }
}

$midX = 800
$bW = 600

# 1. Start Pill
DrawPillBlock $g (New-Object System.Drawing.Rectangle ($midX - 160), 120, 320, 50) $cBlueBg $cBlueBorder "START MONITORING CYCLE"

# 2. Trigger HC-SR04
DrawRectBlock $g (New-Object System.Drawing.Rectangle ($midX - $bW/2), 205, $bW, 65) $cBlueBg $cBlueBorder "1. Trigger Ultrasonic HC-SR04 Pulse" "10µs TRIG pulse, measure ECHO duration t (µs)"
DrawLineArrow $g $midX 170 $midX 205 $cBlueBorder ""

# 3. Read 3 samples & average
DrawRectBlock $g (New-Object System.Drawing.Rectangle ($midX - $bW/2), 300, $bW, 65) $cBlueBg $cBlueBorder "2. Filter & Average Valid Samples" "Collect up to 3 valid readings (0 < d ≤ 400 cm)"
DrawLineArrow $g $midX 270 $midX 300 $cBlueBorder ""

# 4. Compute Fill Percentage
DrawRectBlock $g (New-Object System.Drawing.Rectangle ($midX - $bW/2), 395, $bW, 65) $cBlueBg $cBlueBorder "3. Calculate Estimated Filling Percentage" "Formula: F = ((15.0 - d) / 13.0) × 100%, rounded to integer"
DrawLineArrow $g $midX 365 $midX 395 $cBlueBorder ""

# 5. Boundary Clamping
DrawRectBlock $g (New-Object System.Drawing.Rectangle ($midX - $bW/2), 490, $bW, 65) $cBlueBg $cBlueBorder "4. Apply Physical Boundary Clamping" "If d ≤ 2.0 cm → F = 100%; If d ≥ 15.0 cm → F = 0%; Filter ≤ 3% to 0%"
DrawLineArrow $g $midX 460 $midX 490 $cBlueBorder ""

# 6. HTTP POST
DrawRectBlock $g (New-Object System.Drawing.Rectangle ($midX - $bW/2), 585, $bW, 65) $cTealBg $cTealBorder "5. Transmit Telemetry over Wi-Fi" "HTTP POST to /SmartWaste/api/bin/update-fill (binID, fillPercent)"
DrawLineArrow $g $midX 555 $midX 585 $cBlueBorder ""

# 7. Servlet Validation & Persist tblBinReadings
DrawRectBlock $g (New-Object System.Drawing.Rectangle ($midX - $bW/2), 680, $bW, 65) $cTealBg $cTealBorder "6. Server Validation & Historical Logging" "Validate parameters (0 ≤ F ≤ 100), insert row into tblBinReadings"
DrawLineArrow $g $midX 650 $midX 680 $cTealBorder ""

# 8. Update tblWasteBins
DrawRectBlock $g (New-Object System.Drawing.Rectangle ($midX - $bW/2), 775, $bW, 65) $cTealBg $cTealBorder "7. Update Current Bin State in Database" "Update currentFill in tblWasteBins for BIN-001"
DrawLineArrow $g $midX 745 $midX 775 $cTealBorder ""

# 9. Decision 1: Fill >= 80%?
$d1Y = 920
DrawDiamondBlock $g $midX $d1Y 380 120 $cAmberBg $cAmberBorder "Is Fill Level`nF ≥ 80%?"
DrawLineArrow $g $midX 840 $midX ($d1Y - 60) $cTealBorder ""

# Left Branch: F < 80% (Auto-Resolve alerts)
$leftX = 260
DrawRectBlock $g (New-Object System.Drawing.Rectangle ($leftX - 180), 980, 360, 90) $cGreenBg $cGreenBorder "Auto-Resolve High_Fill Alerts" "Mark unresolved alerts in tblAlerts`nas Resolved (isResolved = 1)"
DrawLineArrow $g ($midX - 190) $d1Y $leftX $d1Y $cGreenBorder "NO (<80%)"
DrawLineArrow $g $leftX $d1Y $leftX 980 $cGreenBorder ""

# Right Branch: F >= 80% (Evaluate Alert creation)
$rightX = 1200
DrawDiamondBlock $g $rightX 1030 360 110 $cAmberBg $cAmberBorder "Unresolved Alert`nAlready Exists?"
DrawLineArrow $g ($midX + 190) $d1Y $rightX $d1Y $cAmberBorder "YES (≥80%)"
DrawLineArrow $g $rightX $d1Y $rightX (1030 - 55) $cAmberBorder ""

# If NO unresolved alert: Create High_Fill
$act1X = 1420
DrawRectBlock $g (New-Object System.Drawing.Rectangle ($act1X - 150), 1140, 300, 75) $cAmberBg $cAmberBorder "Create High_Fill Alert" "Insert High_Fill row in tblAlerts"
DrawLineArrow $g ($rightX + 180) 1030 $act1X 1030 $cAmberBorder "NO"
DrawLineArrow $g $act1X 1030 $act1X 1140 $cAmberBorder ""

# If YES: Suppress duplicate
$act2X = 1000
DrawRectBlock $g (New-Object System.Drawing.Rectangle ($act2X - 150), 1140, 300, 75) $cAmberBg $cAmberBorder "Suppress Duplicate Alert" "Skip insertion, retain existing alert"
DrawLineArrow $g ($rightX - 180) 1030 $act2X 1030 $cAmberBorder "YES"
DrawLineArrow $g $act2X 1030 $act2X 1140 $cAmberBorder ""

# Join after 80% alert to 90% decision
$d2Y = 1320
DrawDiamondBlock $g $midX $d2Y 380 120 $cOrangeBg $cOrangeBorder "Is Fill Level`nF ≥ 90%?"
DrawLineArrow $g $act1X 1215 $act1X 1250 $cAmberBorder ""
DrawLineArrow $g $act2X 1215 $act2X 1250 $cAmberBorder ""
DrawLineArrow $g $act1X 1250 ($midX + 150) 1250 $cAmberBorder ""
DrawLineArrow $g $act2X 1250 ($midX + 150) 1250 $cAmberBorder ""
DrawLineArrow $g ($midX + 150) 1250 ($midX + 150) ($d2Y - 45) $cAmberBorder ""

# Decision 3: Active Collection Request Exists?
$d3Y = 1510
DrawDiamondBlock $g $midX $d3Y 380 110 $cOrangeBg $cOrangeBorder "Active Collection`nRequest Exists?"
DrawLineArrow $g $midX ($d2Y + 60) $midX ($d3Y - 55) $cOrangeBorder "YES (≥90%)"

# If NO active request: Auto-Dispatch Emergency Request
$dispX = 1260
DrawRectBlock $g (New-Object System.Drawing.Rectangle ($dispX - 190), 1470, 380, 85) $cOrangeBg $cOrangeBorder "Auto-Dispatch Emergency Request" "Create Emergency task in tblCollectionRequests`nAuto-assign staff in AREA-00 (staff1)"
DrawLineArrow $g ($midX + 190) $d3Y ($dispX - 190) $d3Y $cOrangeBorder "NO"

# If YES: Retain pending
$skipX = 340
DrawRectBlock $g (New-Object System.Drawing.Rectangle ($skipX - 160), 1470, 320, 85) $cOrangeBg $cOrangeBorder "Retain Active Task" "Maintain existing pending/assigned task"
DrawLineArrow $g ($midX - 190) $d3Y ($skipX + 160) $d3Y $cOrangeBorder "YES"

# Reconverge to Dashboard Polling
$dashY = 1710
DrawRectBlock $g (New-Object System.Drawing.Rectangle ($midX - $bW/2), $dashY, $bW, 75) $cGreenBg $cGreenBorder "8. Web Dashboard Polling & Live Interface Sync" "AJAX GET /api/bin/status, refresh UI gauge without page reload"

# Connect paths to Dashboard
# From F < 80% (Left)
DrawLineArrow $g $leftX 1070 $leftX 1670 $cGreenBorder ""
DrawLineArrow $g $leftX 1670 ($midX - 200) 1670 $cGreenBorder ""
DrawLineArrow $g ($midX - 200) 1670 ($midX - 200) $dashY $cGreenBorder ""

# From 90% NO
DrawLineArrow $g ($midX - 190) $d2Y ($midX - 220) $d2Y $cMuted "NO (<90%)"
DrawLineArrow $g ($midX - 220) $d2Y ($midX - 220) 1660 $cMuted ""

# From Auto-dispatch
DrawLineArrow $g $dispX 1555 $dispX 1670 $cOrangeBorder ""
DrawLineArrow $g $dispX 1670 ($midX + 200) 1670 $cOrangeBorder ""
DrawLineArrow $g ($midX + 200) 1670 ($midX + 200) $dashY $cOrangeBorder ""

# From Retain task
DrawLineArrow $g $skipX 1555 $skipX 1660 $cOrangeBorder ""
DrawLineArrow $g $skipX 1660 ($midX - 100) 1660 $cOrangeBorder ""
DrawLineArrow $g ($midX - 100) 1660 ($midX - 100) $dashY $cOrangeBorder ""

# 12. End Pill
DrawPillBlock $g (New-Object System.Drawing.Rectangle ($midX - 180), 1840, 360, 50) $cBlueBg $cBlueBorder "WAIT FOR NEXT CYCLE (10s)"
DrawLineArrow $g $midX ($dashY + 75) $midX 1840 $cGreenBorder ""

# Save
$outPath = "docs/images/fig6_redrawn_flowchart.png"
$bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$bmp.Dispose()
Write-Host "Successfully generated $outPath"
