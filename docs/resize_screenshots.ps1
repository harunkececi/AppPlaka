# Bu script, kendi yanındaki "screenshots" klasöründeki PNG/JPG'leri işler.
$base = $PSScriptRoot
$dir  = Join-Path $base "screenshots"

Write-Host "Working dir: $dir"

if (!(Test-Path $dir)) {
    Write-Host "screenshots klasörü bulunamadı." -ForegroundColor Red
    exit
}

Set-Location $dir

Add-Type -AssemblyName System.Drawing

# Bulunan dosyaları göster
$files = Get-ChildItem -File | Where-Object {
    $_.Extension -in ".png", ".jpg", ".jpeg"
}

Write-Host "Bulunan dosya sayısı: $($files.Count)"
$files | ForEach-Object { Write-Host " - $($_.Name)" }

if ($files.Count -eq 0) {
    Write-Host "İşlenecek PNG/JPG bulunamadı." -ForegroundColor Yellow
    exit
}

# Hedef cihaz seçimi
Write-Host ""
Write-Host "Hangi format için ekran görüntüsü üreteceksiniz?" -ForegroundColor Cyan
Write-Host "  1) Telefon (16:9 veya 9:16, kısa kenar ~1080)"
Write-Host "  2) 7\" tablet (16:9 veya 9:16, kısa kenar ~1080)"
Write-Host "  3) 10\" tablet (16:9 veya 9:16, kısa kenar ~1600)"

$choice = Read-Host "Seçiminiz (1/2/3)"

switch ($choice) {
    "1" {
        $targetShortSide = 1080
        Write-Host "Telefon için boyutlandırma: kısa kenar 1080 px olacak." -ForegroundColor Green
    }
    "2" {
        $targetShortSide = 1080
        Write-Host "7\" tablet için boyutlandırma: kısa kenar 1080 px olacak." -ForegroundColor Green
    }
    "3" {
        $targetShortSide = 1600
        Write-Host "10\" tablet için boyutlandırma: kısa kenar 1600 px olacak." -ForegroundColor Green
    }
    Default {
        Write-Host "Geçersiz seçim, varsayılan olarak kısa kenar 1080 px kullanılacak." -ForegroundColor Yellow
        $targetShortSide = 1080
    }
}

$files | ForEach-Object {
    $file = $_
    Write-Host "İşleniyor: $($file.Name)"

    $img  = [System.Drawing.Image]::FromFile($file.FullName)

    $w = [double]$img.Width
    $h = [double]$img.Height

    if ($w -le 0 -or $h -le 0) {
        $img.Dispose()
        Write-Host "  -> Geçersiz boyut, atlandı."
        return
    }

    # Kısa kenarı seçilen hedef değere getir, oranı koru
    if ($w -le $h) {
        $newW = $targetShortSide
        $newH = [int]([double]$h * ([double]$targetShortSide / $w))
    } else {
        $newH = $targetShortSide
        $newW = [int]([double]$w * ([double]$targetShortSide / $h))
    }

    $newImg = New-Object System.Drawing.Bitmap $newW, $newH
    $gfx    = [System.Drawing.Graphics]::FromImage($newImg)
    $gfx.InterpolationMode  = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $gfx.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $gfx.SmoothingMode      = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality

    $gfx.DrawImage($img, 0, 0, $newW, $newH)

    $gfx.Dispose()
    $img.Dispose()

    $suffix = "_$($targetShortSide)"
    $newPath = [System.IO.Path]::Combine($file.DirectoryName,
        ($file.BaseName + $suffix + $file.Extension))

    $newImg.Save($newPath, $newImg.RawFormat)
    $newImg.Dispose()

    Write-Host "  -> Kaydedildi: $(Split-Path $newPath -Leaf)" -ForegroundColor Green
}