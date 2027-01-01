Add-Type -AssemblyName System.Drawing

$srcPath = "F:\Pashu_Dev\pashuarogya_mobile_app\assets\images\pashuarogya_logo.png"
$bmp = [System.Drawing.Bitmap]::FromFile($srcPath)

# 1. Find tight content bounds
$minX = $bmp.Width; $minY = $bmp.Height; $maxX = 0; $maxY = 0
for ($y = 0; $y -lt $bmp.Height; $y++) {
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        $c = $bmp.GetPixel($x, $y)
        if ($c.A -gt 25) {
            if ($x -lt $minX) { $minX = $x }
            if ($x -gt $maxX) { $maxX = $x }
            if ($y -lt $minY) { $minY = $y }
            if ($y -gt $maxY) { $maxY = $y }
        }
    }
}

$pad = 12
$cropX = [Math]::Max(0, $minX - $pad)
$cropY = [Math]::Max(0, $minY - $pad)
$cropW = [Math]::Min($bmp.Width - $cropX, ($maxX - $minX) + ($pad * 2))
$cropH = [Math]::Min($bmp.Height - $cropY, ($maxY - $minY) + ($pad * 2))

Write-Output "Tight Emblem Crop: ${cropW}x${cropH} at (${cropX}, ${cropY})"

# Create tight-cropped high-res logo
$cropped = New-Object System.Drawing.Bitmap $cropW, $cropH, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$gCrop = [System.Drawing.Graphics]::FromImage($cropped)
$gCrop.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$gCrop.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
$gCrop.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$gCrop.DrawImage($bmp, (New-Object System.Drawing.Rectangle 0, 0, $cropW, $cropH), $cropX, $cropY, $cropW, $cropH, [System.Drawing.GraphicsUnit]::Pixel)
$gCrop.Dispose()
$bmp.Dispose()

# Save tight cropped logo to assets
$cropped.Save("F:\Pashu_Dev\pashuarogya_mobile_app\assets\images\pashuarogya_logo.png", [System.Drawing.Imaging.ImageFormat]::Png)
$cropped.Save("F:\Pashu_Dev\pashuarogya_mobile_app\assets\images\Pashu_logo.png", [System.Drawing.Imaging.ImageFormat]::Png)
Write-Output "Saved tight-cropped bold logo to assets/images/pashuarogya_logo.png"

# 2. Generate Master 512x512 App Launcher Icon with circular/squircle safety margin
$masterSize = 512
$masterBmp = New-Object System.Drawing.Bitmap $masterSize, $masterSize, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$gMaster = [System.Drawing.Graphics]::FromImage($masterBmp)
$gMaster.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$gMaster.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
$gMaster.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

# Background: Clean White (#FFFFFF)
$brush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::White)
$gMaster.FillRectangle($brush, 0, 0, $masterSize, $masterSize)
$brush.Dispose()

# Scale emblem into center (~74% of 512 = ~380px)
$targetDim = 380
$scale = [Math]::Min($targetDim / $cropped.Width, $targetDim / $cropped.Height)
$drawW = [int]($cropped.Width * $scale)
$drawH = [int]($cropped.Height * $scale)
$drawX = [int](($masterSize - $drawW) / 2)
$drawY = [int](($masterSize - $drawH) / 2)

$gMaster.DrawImage($cropped, $drawX, $drawY, $drawW, $drawH)
$gMaster.Dispose()

# 3. Generate Android mipmap sizes
$sizes = @{
    "mipmap-mdpi" = 48
    "mipmap-hdpi" = 72
    "mipmap-xhdpi" = 96
    "mipmap-xxhdpi" = 144
    "mipmap-xxxhdpi" = 192
}

$resDir = "F:\Pashu_Dev\pashuarogya_mobile_app\android\app\src\main\res"

foreach ($k in $sizes.Keys) {
    $dim = $sizes[$k]
    $dir = Join-Path $resDir $k
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }

    $targetBmp = New-Object System.Drawing.Bitmap $dim, $dim, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($targetBmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.DrawImage($masterBmp, 0, 0, $dim, $dim)
    $g.Dispose()

    # Save ic_launcher.png
    $outPath = Join-Path $dir "ic_launcher.png"
    $targetBmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)

    # Save ic_launcher_round.png
    $roundPath = Join-Path $dir "ic_launcher_round.png"
    $targetBmp.Save($roundPath, [System.Drawing.Imaging.ImageFormat]::Png)

    $targetBmp.Dispose()
    Write-Output "Generated ${k} icon: ${dim}x${dim}"
}

$masterBmp.Dispose()
$cropped.Dispose()
Write-Output "App launcher icons successfully generated!"

