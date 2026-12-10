[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('SnapEase', 'QuickShots', 'ScreenCrafty', 'SnapFlows')]
    [string]$ProductName
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$repositoryRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$sourceRoot = Join-Path $repositoryRoot '.checks/previews'
$outputRoot = Join-Path $repositoryRoot 'StoreScreenshots'
New-Item -ItemType Directory -Path $outputRoot -Force | Out-Null
Get-ChildItem -LiteralPath $outputRoot -Filter '*.png' -File -ErrorAction SilentlyContinue | Remove-Item -Force

$configurations = @{
    SnapEase = @{
        Accent = '#7C5CFA'
        Tagline = 'Paste. Capture. Make it clear.'
        Scenes = @(
            @{ Source='home-light'; File='01-home-and-capture.png'; Headline='Capture or paste. Start with the image.'; PanelTitle='A QUICK START'; Points=@('Capture an area, a window, or your full screen.','Paste an image copied from another Windows app.','Reopen recent screenshots without hunting through folders.') },
            @{ Source='editor-text-light'; File='02-editable-annotations.png'; Headline='Make the important detail easy to see.'; PanelTitle='EDIT WITH INTENTION'; Points=@('Add arrows and boxes to guide attention.','Keep text editable: move it, resize it, recolor it, or rewrite it.','Blur or crop an area while refining the image.') },
            @{ Source='editor-crop-light'; File='03-refine-the-image.png'; Headline='Keep the part that matters.'; PanelTitle='REFINE YOUR SHOT'; Points=@('Crop away everything outside the useful area.','Use visual annotations to explain what changed.','Undo and redo edits as you work.') },
            @{ Source='settings-light'; File='04-your-workflow.png'; Headline='A desktop workflow that stays yours.'; PanelTitle='YOUR PREFERENCES'; Points=@('Choose a capture shortcut that fits your workflow.','Set the folder where PNG captures are saved.','Choose the appearance and recent-screenshot options.') }
        )
    }
    QuickShots = @{
        Accent = '#168BE2'
        Tagline = 'Capture now. Even later.'
        Scenes = @(
            @{ Source='home-light'; File='01-ready-to-capture.png'; Headline='Catch the moment before it disappears.'; PanelTitle='READY IN A CLICK'; Points=@('Start an area, window, or full-screen capture.','Keep recent captures close at hand.','Move from capture to a useful image with minimal steps.') },
            @{ Source='settings-light'; File='02-configurable-delay.png'; Headline='Choose when the capture begins.'; PanelTitle='SET YOUR TIMING'; Points=@('Set the delay to Off, 3, 5, or 10 seconds.','Press Esc to cancel the countdown.','Useful for menus, tooltips, and interface states that are hard to hold.') },
            @{ Source='capture-menu-light'; File='03-capture-modes.png'; Headline='Pick the capture mode that fits.'; PanelTitle='THREE WAYS TO CAPTURE'; Points=@('Select a specific area of the desktop.','Capture a window without selecting the whole screen.','Grab the full main screen when context matters.') },
            @{ Source='editor-arrow-light'; File='04-quick-markup.png'; Headline='Add a cue, save, and move on.'; PanelTitle='QUICK FINISH'; Points=@('Use arrows and boxes to point out a detail.','Copy the image or save it as a PNG.','Keep the workflow on your Windows PC.') }
        )
    }
    ScreenCrafty = @{
        Accent = '#F07862'
        Tagline = 'Turn screenshots into clear instructions.'
        Scenes = @(
            @{ Source='home-light'; File='01-instruction-workspace.png'; Headline='Start with a screenshot. Finish with a guide.'; PanelTitle='A CLEAR WORKSPACE'; Points=@('Capture an area, a window, or the full screen.','Keep recent screenshots available from the home screen.','Open an image and annotate it in one focused workspace.') },
            @{ Source='editor-steps-light'; File='02-numbered-step-markers.png'; Headline='Put each step directly on the image.'; PanelTitle='NUMBER THE ACTIONS'; Points=@('Choose Step and click to place a numbered marker.','Each new marker increments automatically.','Undo a marker like any other image edit.') },
            @{ Source='editor-text-light'; File='03-visual-explanations.png'; Headline='Add context exactly where it helps.'; PanelTitle='GUIDE THE READER'; Points=@('Combine text, arrows, and boxes to explain a screen.','Use blur or crop to focus the image.','Create clearer material for support, QA, and how-to guides.') },
            @{ Source='settings-light'; File='04-preferences-for-your-workflow.png'; Headline='Keep your capture setup comfortable.'; PanelTitle='SET UP YOUR WORKSPACE'; Points=@('Choose your capture shortcut and save folder.','Keep recent screenshots visible on the home screen.','Select the appearance that suits your Windows desktop.') }
        )
    }
    SnapFlows = @{
        Accent = '#16A394'
        Tagline = 'Capture. Sort. Find it later.'
        Scenes = @(
            @{ Source='home-light'; File='01-recent-screenshots.png'; Headline='Every capture has a place.'; PanelTitle='RECENT, NOT LOST'; Points=@('Capture an area, a window, or your full screen.','See recent screenshots together in one view.','Open an earlier image without browsing every folder.') },
            @{ Source='settings-light'; File='02-date-based-archive.png'; Headline='Your archive, arranged by date.'; PanelTitle='AUTOMATIC ORGANISATION'; Points=@('New captures go into YYYY / MM / DD folders.','Recent screenshots are found across those date folders.','Choose the root folder for your local screenshot archive.') },
            @{ Source='editor-arrow-light'; File='03-reopen-and-annotate.png'; Headline='Find a capture. Pick up where you left off.'; PanelTitle='CONTINUE THE WORK'; Points=@('Open a recent screenshot in the editor.','Add arrows, boxes, or text where an explanation helps.','Changes are saved locally as you continue your workflow.') },
            @{ Source='editor-crop-light'; File='04-keep-the-useful-detail.png'; Headline='Refine an image without losing your flow.'; PanelTitle='A SIMPLE FINISH'; Points=@('Crop the image to its useful content.','Blur a visual area when less detail is needed.','Save PNG captures in your chosen local archive.') }
        )
    }
}

$config = $configurations[$ProductName]
if (-not (Test-Path -LiteralPath $sourceRoot -PathType Container)) {
    throw "Visual test previews were not found: $sourceRoot. Run check.ps1 first."
}

function New-RoundedPath {
    param([float]$X, [float]$Y, [float]$Width, [float]$Height, [float]$Radius)
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $diameter = $Radius * 2
    $path.AddArc($X, $Y, $diameter, $diameter, 180, 90)
    $path.AddArc($X + $Width - $diameter, $Y, $diameter, $diameter, 270, 90)
    $path.AddArc($X + $Width - $diameter, $Y + $Height - $diameter, $diameter, $diameter, 0, 90)
    $path.AddArc($X, $Y + $Height - $diameter, $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    return $path
}

function Draw-ContainedImage {
    param(
        [System.Drawing.Graphics]$Graphics,
        [string]$Path,
        [float]$X,
        [float]$Y,
        [float]$MaxWidth,
        [float]$MaxHeight
    )
    $source = [System.Drawing.Image]::FromFile($Path)
    try {
        $scale = [Math]::Min($MaxWidth / [double]$source.Width, $MaxHeight / [double]$source.Height)
        $width = [single]($source.Width * $scale)
        $height = [single]($source.Height * $scale)
        $drawX = [single]($X + ($MaxWidth - $width) / 2)
        $drawY = [single]($Y + ($MaxHeight - $height) / 2)
        $Graphics.DrawImage($source, [System.Drawing.RectangleF]::new($drawX, $drawY, $width, $height))
    }
    finally { $source.Dispose() }
}

$canvasWidth = 1920
$canvasHeight = 1080
$accent = [System.Drawing.ColorTranslator]::FromHtml($config.Accent)
$dark = [System.Drawing.Color]::FromArgb(14, 22, 38)
$dark2 = [System.Drawing.Color]::FromArgb(28, 39, 60)
$ink = [System.Drawing.Color]::FromArgb(25, 34, 50)
$muted = [System.Drawing.Color]::FromArgb(103, 116, 135)
$line = [System.Drawing.Color]::FromArgb(226, 232, 240)
$white = [System.Drawing.Color]::White

$eyebrowFont = [System.Drawing.Font]::new('Segoe UI', 19, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$headlineFont = [System.Drawing.Font]::new('Segoe UI', 48, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$barFont = [System.Drawing.Font]::new('Segoe UI', 22, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$panelFont = [System.Drawing.Font]::new('Segoe UI', 27, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$bulletFont = [System.Drawing.Font]::new('Segoe UI', 22, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$footerFont = [System.Drawing.Font]::new('Segoe UI', 17, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$smallFont = [System.Drawing.Font]::new('Segoe UI', 15, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)

$created = 0
try {
    for ($index = 0; $index -lt $config.Scenes.Count; $index++) {
        $scene = $config.Scenes[$index]
        $sourcePath = Join-Path $sourceRoot ($scene.Source + '.png')
        if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
            throw "Required app-rendered scene is missing: $sourcePath"
        }

        $canvas = [System.Drawing.Bitmap]::new($canvasWidth, $canvasHeight, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $graphics = [System.Drawing.Graphics]::FromImage($canvas)
        try {
            $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
            $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit

            $background = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
                [System.Drawing.Rectangle]::new(0, 0, $canvasWidth, $canvasHeight), $dark, $dark2, 25
            )
            $graphics.FillRectangle($background, 0, 0, $canvasWidth, $canvasHeight)
            $background.Dispose()

            $glow = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(22, $accent.R, $accent.G, $accent.B))
            $graphics.FillEllipse($glow, 1490, -320, 780, 780)
            $glow.Dispose()

            $accentBrush = [System.Drawing.SolidBrush]::new($accent)
            $whiteBrush = [System.Drawing.SolidBrush]::new($white)
            $mutedBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(190, 204, 220))
            $inkBrush = [System.Drawing.SolidBrush]::new($ink)
            $panelMutedBrush = [System.Drawing.SolidBrush]::new($muted)

            $graphics.DrawString($ProductName.ToUpperInvariant(), $eyebrowFont, $accentBrush, 82, 44)
            $graphics.DrawString([string]$scene.Headline, $headlineFont, $whiteBrush, 82, 82)
            $graphics.DrawString([string]$config.Tagline, $footerFont, $mutedBrush, 86, 145)

            $shadowPath = New-RoundedPath 82 224 1756 795 30
            $shadowBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(95, 0, 0, 0))
            $graphics.FillPath($shadowBrush, $shadowPath)
            $shadowBrush.Dispose()
            $shadowPath.Dispose()

            $cardPath = New-RoundedPath 72 212 1756 795 30
            $cardBrush = [System.Drawing.SolidBrush]::new($white)
            $graphics.FillPath($cardBrush, $cardPath)
            $cardBrush.Dispose()
            $cardPath.Dispose()

            $barBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(248, 250, 252))
            $graphics.FillRectangle($barBrush, 72, 212, 1756, 58)
            $barBrush.Dispose()
            $headerPen = [System.Drawing.Pen]::new($line, 1)
            $graphics.DrawLine($headerPen, 72, 270, 1828, 270)
            $headerPen.Dispose()

            $graphics.FillEllipse($accentBrush, 104, 232, 16, 16)
            $graphics.DrawString($ProductName, $barFont, $inkBrush, 134, 226)
            $controlBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(170, 182, 198))
            $controlPen = [System.Drawing.Pen]::new($controlBrush, 2)
            foreach ($x in @(1745, 1775, 1805)) { $graphics.DrawEllipse($controlPen, $x, 232, 13, 13) }
            $controlPen.Dispose()
            $controlBrush.Dispose()

            $screenBack = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(247, 249, 252))
            $graphics.FillRectangle($screenBack, 96, 292, 1272, 672)
            $screenBack.Dispose()
            $screenPen = [System.Drawing.Pen]::new($line, 1)
            $graphics.DrawRectangle($screenPen, 96, 292, 1272, 672)
            $screenPen.Dispose()
            Draw-ContainedImage -Graphics $graphics -Path $sourcePath -X 108 -Y 302 -MaxWidth 1248 -MaxHeight 652

            $dividerPen = [System.Drawing.Pen]::new($line, 1)
            $graphics.DrawLine($dividerPen, 1394, 296, 1394, 958)
            $dividerPen.Dispose()
            $graphics.DrawString([string]$scene.PanelTitle, $panelFont, $inkBrush, 1432, 318)

            $bulletY = 410
            foreach ($point in $scene.Points) {
                $graphics.FillEllipse($accentBrush, 1434, ($bulletY + 9), 13, 13)
                $wrap = [System.Drawing.StringFormat]::new()
                $wrap.Trimming = [System.Drawing.StringTrimming]::Word
                $graphics.DrawString([string]$point, $bulletFont, $panelMutedBrush, [System.Drawing.RectangleF]::new(1465, $bulletY, 325, 112), $wrap)
                $wrap.Dispose()
                $bulletY += 142
            }

            $footerPen = [System.Drawing.Pen]::new($line, 1)
            $graphics.DrawLine($footerPen, 1432, 875, 1786, 875)
            $footerPen.Dispose()
            $graphics.DrawString('WINDOWS DESKTOP', $smallFont, $accentBrush, 1432, 895)
            $graphics.DrawString('Local-first screenshot workflow', $footerFont, $panelMutedBrush, 1432, 925)

            $pageBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(160, 177, 197))
            $graphics.DrawString(('{0:00} / 04' -f ($index + 1)), $footerFont, $pageBrush, 1740, 1024)
            $pageBrush.Dispose()

            $outputPath = Join-Path $outputRoot $scene.File
            $canvas.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)
            $created++
            Write-Output ("Created {0} ({1}x{2}) from {3}" -f $outputPath, $canvasWidth, $canvasHeight, $scene.Source)
        }
        finally {
            $graphics.Dispose()
            $canvas.Dispose()
        }
    }
}
finally {
    $eyebrowFont.Dispose()
    $headlineFont.Dispose()
    $barFont.Dispose()
    $panelFont.Dispose()
    $bulletFont.Dispose()
    $footerFont.Dispose()
    $smallFont.Dispose()
}

if ($created -ne 4) { throw "Expected four Store screenshots, created $created." }
