<#
What windows.ps1 uses to photograph the app and check the colors of the photo. It
needs Confirm-Equal, of windows.ps1, and window_api.ps1.

Usage: . "$PSScriptRoot/app_photo.ps1"
#>

Add-Type -AssemblyName System.Drawing

# Of the dark, where a new database starts.
$BarColor = '#262624'
$GroundColor = '#1F1E1D'

# Where the colors are read, in pixels of a screen at 100%: how far from the left
# side, and how far from the top and from the foot.
$PhotoColumn = 5
$PhotoInset = 10

# Photographs what the app draws, without the borders of the window. Returns the
# colors along its left side: near the top, in the middle and near the foot.
function Save-AppPhoto($App, [string]$Path) {
  $area = Get-AppArea $App.Window
  $width = $area.Right - $area.Left
  $height = $area.Bottom - $area.Top
  $photo = New-Object System.Drawing.Bitmap $width, $height
  try {
    $canvas = [System.Drawing.Graphics]::FromImage($photo)
    try {
      $canvas.CopyFromScreen($area.Left, $area.Top, 0, 0, $photo.Size)
    } finally {
      $canvas.Dispose()
    }
    $photo.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
    return Get-SideColors $photo $App.Scale
  } finally {
    $photo.Dispose()
  }
}

function Get-SideColors([System.Drawing.Bitmap]$Photo, [double]$Scale) {
  $x = [int][Math]::Floor($PhotoColumn * $Scale)
  $inset = [int][Math]::Floor($PhotoInset * $Scale)
  $middle = [int][Math]::Floor($Photo.Height / 2)
  $rows = $inset, $middle, ($Photo.Height - 1 - $inset)
  $colors = foreach ($y in $rows) {
    $color = $Photo.GetPixel($x, $y)
    '#{0:X2}{1:X2}{2:X2}' -f $color.R, $color.G, $color.B
  }
  return @{ Top = $colors[0]; Middle = $colors[1]; Foot = $colors[2] }
}

# Saves the photo and expects the two bars, with the ground between them.
function Confirm-Photo($App, [string]$Folder, [string]$Name) {
  $colors = Save-AppPhoto $App (Join-Path $Folder $Name)
  Confirm-Equal "color near the top of $Name" $BarColor $colors.Top
  Confirm-Equal "color in the middle of $Name" $GroundColor $colors.Middle
  Confirm-Equal "color near the foot of $Name" $BarColor $colors.Foot
}
