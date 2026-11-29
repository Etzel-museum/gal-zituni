# יוצר את images/share.jpg – התמונה שמופיעה כששולחים את קישור האתר בוואטסאפ/פייסבוק.
# הרצה: powershell -ExecutionPolicy Bypass -File tools\make-share-image.ps1
# להריץ שוב אחרי החלפת הלוגו (images/logo-mark.jpg) או שינוי הטקסטים למטה.
param(
  [string]$Name    = 'גל זיתוני',
  [string]$Title   = 'מאמן בעלי כלבים עירוניים בתל אביב',
  [string]$Tagline = 'חיים טובים יותר עם הכלב שלכם',
  [string]$Phone   = '050-477-3842'
)
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot -Parent
$W = 1200; $H = 630

$bmp = New-Object System.Drawing.Bitmap $W, $H
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'; $g.InterpolationMode = 'HighQualityBicubic'; $g.TextRenderingHint = 'AntiAliasGridFit'

# רקע ירוק כהה בהדרגה
$bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush((New-Object System.Drawing.Point 0, 0), (New-Object System.Drawing.Point $W, $H),
  [System.Drawing.Color]::FromArgb(20, 53, 40), [System.Drawing.Color]::FromArgb(31, 77, 58))
$g.FillRectangle($bg, 0, 0, $W, $H)
$orange = [System.Drawing.Color]::FromArgb(245, 174, 69)
# עיגול "שמש" דקורטיבי ברקע
$g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(22, 245, 174, 69))), -200, 330, 560, 560)

# לוגו עגול עם מסגרת כתומה
$d = 380; $lx = 90; $ly = ($H - $d) / 2
$g.FillEllipse((New-Object System.Drawing.SolidBrush $orange), $lx - 10, $ly - 10, $d + 20, $d + 20)
$g.FillEllipse([System.Drawing.Brushes]::White, $lx - 2, $ly - 2, $d + 4, $d + 4)
$logo = [System.Drawing.Image]::FromFile("$root\images\logo-mark.jpg")
$clip = New-Object System.Drawing.Drawing2D.GraphicsPath
$clip.AddEllipse($lx, $ly, $d, $d)
$g.SetClip($clip)
$s = [Math]::Min($logo.Width, $logo.Height)
$g.DrawImage($logo, (New-Object System.Drawing.Rectangle $lx, $ly, $d, $d), [int](($logo.Width - $s) / 2), [int](($logo.Height - $s) / 2), $s, $s, 'Pixel')
$g.ResetClip(); $logo.Dispose()

# טקסטים (מיושרים לימין)
$fmt = New-Object System.Drawing.StringFormat
$fmt.FormatFlags = [System.Drawing.StringFormatFlags]::DirectionRightToLeft
$fmt.Alignment = 'Near'
$right = 1120; $boxW = 620; $x = $right - $boxW
function Text($t, $size, $style, $color, $y) {
  $f = New-Object System.Drawing.Font('Arial', $size, $style, [System.Drawing.GraphicsUnit]::Pixel)
  $g.DrawString($t, $f, (New-Object System.Drawing.SolidBrush $color), (New-Object System.Drawing.RectangleF $x, $y, $boxW, ($size * 1.5)), $fmt)
}
Text $Name 104 'Bold' ([System.Drawing.Color]::White) 150
Text $Title 36 'Bold' $orange 300
$g.FillRectangle((New-Object System.Drawing.SolidBrush $orange), $right - 90, 370, 90, 6)
Text $Tagline 38 'Regular' ([System.Drawing.Color]::FromArgb(235, 255, 255, 255)) 400
Text ("☎  " + $Phone) 34 'Bold' ([System.Drawing.Color]::FromArgb(210, 255, 255, 255)) 490

$enc = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | ? MimeType -eq 'image/jpeg'
$p = New-Object System.Drawing.Imaging.EncoderParameters 1
$p.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]88)
$bmp.Save("$root\images\share.jpg", $enc, $p)
$g.Dispose(); $bmp.Dispose()
Write-Host "Saved $root\images\share.jpg"
