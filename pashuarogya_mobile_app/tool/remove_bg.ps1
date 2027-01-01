Add-Type -AssemblyName System.Drawing

$inputPath = "F:\Pashu_Dev\pashuarogya_mobile_app\assets\images\Pashu_logo.png"
$outputPath = "F:\Pashu_Dev\pashuarogya_mobile_app\assets\images\pashuarogya_logo_transparent.png"

$img = [System.Drawing.Bitmap]::FromFile($inputPath)
$width = $img.Width
$height = $img.Height

$transparentImg = New-Object System.Drawing.Bitmap($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)

for ($x = 0; $x -lt $width; $x++) {
    for ($y = 0; $y -lt $height; $y++) {
        $pixel = $img.GetPixel($x, $y)
        # If the pixel is near-white (background), make it transparent
        if ($pixel.R -ge 242 -and $pixel.G -ge 242 -and $pixel.B -ge 242) {
            $transparentImg.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(0, 0, 0, 0))
        } else {
            # Enhance green saturation/contrast slightly for a bold, crisp emblem
            $transparentImg.SetPixel($x, $y, $pixel)
        }
    }
}

$img.Dispose()
$transparentImg.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)
$transparentImg.Dispose()
Write-Output "Successfully generated transparent logo at $outputPath"

