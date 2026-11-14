Add-Type -AssemblyName System.Drawing

$width = 2400
$height = 1350
$bmp = New-Object System.Drawing.Bitmap $width, $height
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.Clear([System.Drawing.Color]::White)

# Fonts
$fontHeader = [System.Drawing.Font]::new("Arial", [Single]20, [System.Drawing.FontStyle]::Bold)
$fontSection = [System.Drawing.Font]::new("Arial", [Single]15, [System.Drawing.FontStyle]::Bold)
$fontBlockMain = [System.Drawing.Font]::new("Arial", [Single]13, [System.Drawing.FontStyle]::Bold)
$fontBlockSub = [System.Drawing.Font]::new("Arial", [Single]10.5, [System.Drawing.FontStyle]::Regular)
$fontBadge = [System.Drawing.Font]::new("Arial", [Single]9.5, [System.Drawing.FontStyle]::Bold)

# Pastel Color Palette (Department Guidelines: Light pastel, no dark gray, no purple)
$cBlueBg = [System.Drawing.Color]::FromArgb(235, 248, 255)      # Pastel Blue
$cBlueBorder = [System.Drawing.Color]::FromArgb(49, 130, 206)
$cGreenBg = [System.Drawing.Color]::FromArgb(240, 255, 244)     # Pastel Green
$cGreenBorder = [System.Drawing.Color]::FromArgb(56, 161, 105)
$cAmberBg = [System.Drawing.Color]::FromArgb(254, 252, 191)     # Pastel Amber
$cAmberBorder = [System.Drawing.Color]::FromArgb(214, 158, 46)
$cOrangeBg = [System.Drawing.Color]::FromArgb(255, 245, 240)    # Pastel Orange
$cOrangeBorder = [System.Drawing.Color]::FromArgb(221, 107, 32)
$cTealBg = [System.Drawing.Color]::FromArgb(230, 255, 250)      # Pastel Teal
$cTealBorder = [System.Drawing.Color]::FromArgb(49, 151, 149)

$cTextDark = [System.Drawing.Color]::FromArgb(45, 55, 72)
$cTextMuted = [System.Drawing.Color]::FromArgb(113, 128, 150)
$brushDark = New-Object System.Drawing.SolidBrush $cTextDark
$brushMuted = New-Object System.Drawing.SolidBrush $cTextMuted
$penBorderLine = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(226, 232, 240)), 1

# Header
$sfCenter = New-Object System.Drawing.StringFormat
$sfCenter.Alignment = [System.Drawing.StringAlignment]::Center
$sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center

$g.DrawString("SmartWaste System Architecture & Operational Workflow", $fontHeader, $brushDark, [Single]($width/2), [Single]40, $sfCenter)
$g.DrawString("End-to-End IoT Telemetry, Deterministic Rule Evaluation, and Role-Based Campus Dispatch", $fontBlockSub, $brushMuted, [Single]($width/2), [Single]75, $sfCenter)

# Helper function to draw rounded box with primary text and subtitle
function DrawBox($g, $rect, $bgCol, $borderCol, $mainText, $subText, $badgeText) {
    $brush = New-Object System.Drawing.SolidBrush $bgCol
    $pen = New-Object System.Drawing.Pen $borderCol, 2
    
    # Rounded rect
    $r = 12
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddArc($rect.X, $rect.Y, $r, $r, 180, 90)
    $path.AddArc($rect.Right - $r, $rect.Y, $r, $r, 270, 90)
    $path.AddArc($rect.Right - $r, $rect.Bottom - $r, $r, $r, 0, 90)
    $path.AddArc($rect.X, $rect.Bottom - $r, $r, $r, 90, 90)
    $path.CloseFigure()
    
    $g.FillPath($brush, $path)
    $g.DrawPath($pen, $path)
    
    # Texts
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    
    if (-not [string]::IsNullOrEmpty($badgeText)) {
        # Badge on top
        $badgeBrush = New-Object System.Drawing.SolidBrush $borderCol
        $g.DrawString($badgeText, $fontBadge, $badgeBrush, [Single]($rect.X + $rect.Width/2), [Single]($rect.Y + 16), $sf)
        $g.DrawString($mainText, $fontBlockMain, $brushDark, [Single]($rect.X + $rect.Width/2), [Single]($rect.Y + 40), $sf)
        $g.DrawString($subText, $fontBlockSub, $brushMuted, [Single]($rect.X + $rect.Width/2), [Single]($rect.Y + 65), $sf)
    } else {
        $g.DrawString($mainText, $fontBlockMain, $brushDark, [Single]($rect.X + $rect.Width/2), [Single]($rect.Y + $rect.Height/2 - 12), $sf)
        $g.DrawString($subText, $fontBlockSub, $brushMuted, [Single]($rect.X + $rect.Width/2), [Single]($rect.Y + $rect.Height/2 + 15), $sf)
    }
}

# Helper to draw connecting arrow flush to edges
function DrawArrow($g, $p1, $p2, $color, $label) {
    $pen = New-Object System.Drawing.Pen $color, 2.5
    $pen.CustomEndCap = New-Object System.Drawing.Drawing2D.AdjustableArrowCap 6, 6
    $g.DrawLine($pen, [Single]$p1.X, [Single]$p1.Y, [Single]$p2.X, [Single]$p2.Y)
    
    if (-not [string]::IsNullOrEmpty($label)) {
        $midX = ($p1.X + $p2.X) / 2
        $midY = ($p1.Y + $p2.Y) / 2
        $bg = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(250, 255, 255, 255))
        $g.FillRectangle($bg, [Single]($midX - 70), [Single]($midY - 12), [Single]140, [Single]24)
        $penBox = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(210, 215, 220)), 1
        $g.DrawRectangle($penBox, [Single]($midX - 70), [Single]($midY - 12), [Single]140, [Single]24)
        $sf = New-Object System.Drawing.StringFormat
        $sf.Alignment = [System.Drawing.StringAlignment]::Center
        $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
        $bText = New-Object System.Drawing.SolidBrush $color
        $g.DrawString($label, $fontBadge, $bText, [Single]$midX, [Single]$midY, $sf)
    }
}

# -------------------------------------------------------------
# COLUMN 1: MULTI-CHANNEL INPUT LAYER (X: 80 to 520, W: 440)
# -------------------------------------------------------------
$col1X = 80
$colW = 440

$g.DrawString("1. Multi-Channel Data Ingestion", $fontSection, $brushDark, [Single]($col1X + $colW/2), [Single]130, $sfCenter)

# Box 1A: Primary IoT Sensing Node
$r1A = New-Object System.Drawing.Rectangle $col1X, 170, $colW, 280
$brushOuter = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(247, 250, 252))
$penOuter = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(203, 213, 225)), 1.5
$g.FillRectangle($brushOuter, $r1A)
$g.DrawRectangle($penOuter, $r1A)
$g.DrawString("PRIMARY FIELD SENSING NODE (BIN-001)", $fontBadge, (New-Object System.Drawing.SolidBrush $cBlueBorder), [Single]($col1X + $colW/2), [Single]195, $sfCenter)

DrawBox $g (New-Object System.Drawing.Rectangle ($col1X + 20), 220, ($colW - 40), 90) $cBlueBg $cBlueBorder "HC-SR04 Ultrasonic Sensor" "Lid-Mounted, 2.0-15.0 cm Sensing Range" "SENSING HARDWARE"
DrawBox $g (New-Object System.Drawing.Rectangle ($col1X + 20), 335, ($colW - 40), 90) $cBlueBg $cBlueBorder "ESP32 NodeMCU Controller" "3.3V Logic Divider, Wi-Fi 802.11 b/g/n" "EDGE MICROCONTROLLER"

# Box 1B: Citizen Incident Portal
$r1B = New-Object System.Drawing.Rectangle $col1X, 510, $colW, 140
DrawBox $g $r1B $cGreenBg $cGreenBorder "Citizen Incident Portal" "Mobile Web Form with Photo Attachment" "CHANNEL 2: CROWDSOURCING"

# Box 1C: Supervisor Field Inspections
$r1C = New-Object System.Drawing.Rectangle $col1X, 705, $colW, 140
DrawBox $g $r1C $cAmberBg $cAmberBorder "Supervisor Field Audit" "On-Site Physical Measurement (Audit Form)" "CHANNEL 3: PHYSICAL AUDIT"

# Box 1D: Secondary Sensor Telemetry (Virtual Consistency Check)
$r1D = New-Object System.Drawing.Rectangle $col1X, 900, $colW, 140
DrawBox $g $r1D $cTealBg $cTealBorder "Secondary Optical Telemetry" "Dual-Sensor Consistency Monitoring" "CHANNEL 4: DUAL SENSING"

# -------------------------------------------------------------
# COLUMN 2: BACKEND APPLICATION PLATFORM (X: 680 to 1180, W: 500)
# -------------------------------------------------------------
$col2X = 680
$col2W = 500

$g.DrawString("2. Java Servlet Backend Platform", $fontSection, $brushDark, [Single]($col2X + $col2W/2), [Single]130, $sfCenter)

# Box 2A: Network Ingestion & Security Filter
$r2A = New-Object System.Drawing.Rectangle $col2X, 170, $col2W, 150
DrawBox $g $r2A $cBlueBg $cBlueBorder "SensorServlet & AuthFilter" "HTTP REST Ingestion, PBKDF2 RBAC Guard" "APACHE TOMCAT 9.0 (PORT 8080)"

# Box 2B: Deterministic Rule Engine
$r2B = New-Object System.Drawing.Rectangle $col2X, 390, $col2W, 370
$g.FillRectangle($brushOuter, $r2B)
$g.DrawRectangle($penOuter, $r2B)
$g.DrawString("DETERMINISTIC DECISION ENGINE", $fontBadge, (New-Object System.Drawing.SolidBrush $cOrangeBorder), [Single]($col2X + $col2W/2), [Single]415, $sfCenter)

DrawBox $g (New-Object System.Drawing.Rectangle ($col2X + 20), 440, ($col2W - 40), 80) $cOrangeBg $cOrangeBorder "High-Fill Rule: Fill ≥ 80%" "Triggers High_Fill Alert in tblAlerts" ""
DrawBox $g (New-Object System.Drawing.Rectangle ($col2X + 20), 540, ($col2W - 40), 80) $cOrangeBg $cOrangeBorder "Auto-Dispatch Rule: Fill ≥ 90%" "Creates Emergency Task & Auto-Assigns Area Staff" ""
DrawBox $g (New-Object System.Drawing.Rectangle ($col2X + 20), 640, ($col2W - 40), 90) $cGreenBg $cGreenBorder "Reset & Discrepancy Rules" "Fill < 80%: Auto-Resolves Alerts`nDiscrepancy ≥ 20%: Dispatches Maintenance Task" ""

# Box 2C: Relational Database Storage
$r2C = New-Object System.Drawing.Rectangle $col2X, 830, $col2W, 230
$g.FillRectangle($brushOuter, $r2C)
$g.DrawRectangle($penOuter, $r2C)
$g.DrawString("RELATIONAL DATA PERSISTENCE (SmartWasteDB)", $fontBadge, (New-Object System.Drawing.SolidBrush $cBlueBorder), [Single]($col2X + $col2W/2), [Single]855, $sfCenter)

DrawBox $g (New-Object System.Drawing.Rectangle ($col2X + 20), 880, ($col2W - 40), 75) $cBlueBg $cBlueBorder "Microsoft SQL Server 2022" "PreparedStatement Architecture (Anti-SQLi)" ""
DrawBox $g (New-Object System.Drawing.Rectangle ($col2X + 20), 965, ($col2W - 40), 75) $cBlueBg $cBlueBorder "tblBins, tblBinReadings, tblAlerts" "tblCollectionRequests, tblUsers, tblAuditLogs" ""

# -------------------------------------------------------------
# COLUMN 3: PRESENTATION & OPERATIONAL OUTPUTS (X: 1340 to 1840, W: 500)
# -------------------------------------------------------------
$col3X = 1340
$col3W = 500

$g.DrawString("3. Presentation & User Interfaces", $fontSection, $brushDark, [Single]($col3X + $col3W/2), [Single]130, $sfCenter)

# Box 3A: Web Dashboard
$r3A = New-Object System.Drawing.Rectangle $col3X, 170, $col3W, 180
DrawBox $g $r3A $cBlueBg $cBlueBorder "Centralized Web Dashboard" "Periodic AJAX Polling (/api/bin/status)`nReal-Time Gauge & Zero-Reload Sync" "SUPERVISOR & MANAGER UI"

# Box 3B: Campus Map View
$r3B = New-Object System.Drawing.Rectangle $col3X, 420, $col3W, 180
DrawBox $g $r3B $cGreenBg $cGreenBorder "Digital Campus Map View" "Interactive Building Layout (Floors G - 4)`nGeoJSON Coordinates & Color-Coded Markers" "CAMPUS SPATIAL MONITORING"

# Box 3C: Collection Management
$r3C = New-Object System.Drawing.Rectangle $col3X, 670, $col3W, 180
DrawBox $g $r3C $cAmberBg $cAmberBorder "Collection Task Management" "Area-Filtered Mobile View for STF Staff`nTask Status: Pending → In_Progress → Completed" "FIELD SANITATION STAFF (STF)"

# Box 3D: Audit & Maintenance Management
$r3D = New-Object System.Drawing.Rectangle $col3X, 920, $col3W, 160
DrawBox $g $r3D $cTealBg $cTealBorder "Governance & Quality Audits" "Discrepancy Case Resolution (/discrepancy)`nHardware Maintenance Work Orders (/maintenance)" "AUDITOR & TECHNICIAN (AUD/TEC)"

# -------------------------------------------------------------
# COLUMN 4: ACTORS & ROLE ROSTER (X: 2000 to 2320, W: 320)
# -------------------------------------------------------------
$col4X = 2000
$col4W = 320

$g.DrawString("Role Actors", $fontSection, $brushDark, [Single]($col4X + $col4W/2), [Single]130, $sfCenter)

DrawBox $g (New-Object System.Drawing.Rectangle $col4X, 190, $col4W, 140) $cBlueBg $cBlueBorder "Operations Manager (MGR)" "Campus-Wide Oversight`nThresholds & Escalations" "ROLE: MGR"
DrawBox $g (New-Object System.Drawing.Rectangle $col4X, 390, $col4W, 140) $cGreenBg $cGreenBorder "Area Supervisor (SUP)" "Floor G/1/2 Zone Leader`nReport & Audit Verification" "ROLE: SUP"
DrawBox $g (New-Object System.Drawing.Rectangle $col4X, 590, $col4W, 140) $cAmberBg $cAmberBorder "Collection Staff (STF)" "Floor G Staff (staff1)`nPhysical Pickup & Reset" "ROLE: STF"
DrawBox $g (New-Object System.Drawing.Rectangle $col4X, 790, $col4W, 140) $cTealBg $cTealBorder "IoT Technician (TEC)" "Sensor Calibration & Repair`nField Hardware Upkeep" "ROLE: TEC"
DrawBox $g (New-Object System.Drawing.Rectangle $col4X, 990, $col4W, 110) $cOrangeBg $cOrangeBorder "Campus Citizens (USR)" "Students & University Staff" "ROLE: USR"

# -------------------------------------------------------------
# ARROWS (Touching Block Edges Exactly)
# -------------------------------------------------------------
# Arrow 1: ESP32 to SensorServlet
DrawArrow $g (New-Object System.Drawing.Point ($col1X + $colW), 380) (New-Object System.Drawing.Point $col2X, 245) $cBlueBorder "Wi-Fi HTTP POST"

# Arrow 2: Citizen to Servlet
DrawArrow $g (New-Object System.Drawing.Point ($col1X + $colW), 580) (New-Object System.Drawing.Point $col2X, 280) $cGreenBorder "Form Upload"

# Arrow 3: Inspection to Rule Engine
DrawArrow $g (New-Object System.Drawing.Point ($col1X + $colW), 775) (New-Object System.Drawing.Point $col2X, 685) $cAmberBorder "Audit Log"

# Arrow 4: Secondary sensor to Rule Engine
DrawArrow $g (New-Object System.Drawing.Point ($col1X + $colW), 970) (New-Object System.Drawing.Point $col2X, 715) $cTealBorder "Dual Stream"

# Arrow 5: Servlet to Rule Engine
DrawArrow $g (New-Object System.Drawing.Point ($col2X + $col2W/2), 320) (New-Object System.Drawing.Point ($col2X + $col2W/2), 390) $cBlueBorder "Validate Payload"

# Arrow 6: Rule Engine to DB
DrawArrow $g (New-Object System.Drawing.Point ($col2X + $col2W/2), 760) (New-Object System.Drawing.Point ($col2X + $col2W/2), 830) $cOrangeBorder "Persist State & Alerts"

# Arrow 7: DB/Servlet to Dashboard
DrawArrow $g (New-Object System.Drawing.Point ($col2X + $col2W), 245) (New-Object System.Drawing.Point $col3X, 245) $cBlueBorder "HTTP Polling JSON"

# Arrow 8: DB to Map
DrawArrow $g (New-Object System.Drawing.Point ($col2X + $col2W), 510) (New-Object System.Drawing.Point $col3X, 510) $cGreenBorder "GeoJSON Bins"

# Arrow 9: Rule Engine to Collection
DrawArrow $g (New-Object System.Drawing.Point ($col2X + $col2W), 580) (New-Object System.Drawing.Point $col3X, 760) $cAmberBorder "Auto-Dispatch"

# Arrow 10: Rule Engine to Maintenance
DrawArrow $g (New-Object System.Drawing.Point ($col2X + $col2W), 685) (New-Object System.Drawing.Point $col3X, 1000) $cTealBorder "Discrepancy Task"

# Arrow 11: Dashboard to Manager
DrawArrow $g (New-Object System.Drawing.Point ($col3X + $col3W), 260) (New-Object System.Drawing.Point $col4X, 260) $cBlueBorder ""

# Arrow 12: Map to Supervisor
DrawArrow $g (New-Object System.Drawing.Point ($col3X + $col3W), 460) (New-Object System.Drawing.Point $col4X, 460) $cGreenBorder ""

# Arrow 13: Collection to Staff
DrawArrow $g (New-Object System.Drawing.Point ($col3X + $col3W), 760) (New-Object System.Drawing.Point $col4X, 660) $cAmberBorder "Assigned Task"

# Arrow 14: Maintenance to Tech
DrawArrow $g (New-Object System.Drawing.Point ($col3X + $col3W), 1000) (New-Object System.Drawing.Point $col4X, 860) $cTealBorder "Work Order"

# Save
$outPath = "docs/images/fig1_unified_architecture.png"
$bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$bmp.Dispose()
Write-Host "Successfully generated $outPath"
