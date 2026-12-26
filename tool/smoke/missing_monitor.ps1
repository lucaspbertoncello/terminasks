<#
The scene of windows.ps1 in which the window was left on a monitor that is gone:
it has to open where the person reaches it. It uses windows.ps1 and the other
files of this folder.

Usage: . "$PSScriptRoot/missing_monitor.ps1"
#>

$PlacementValue = 'WindowPlacement'
# Where rcNormalPosition starts inside WINDOWPLACEMENT.
$NormalPositionOffset = 28

# Moves the saved place to where there is no monitor.
function Set-MissingMonitor {
  $key = $script:Names.PlacementKey
  $saved = (Get-ItemProperty -Path $key -Name $PlacementValue).$PlacementValue
  $offset = $NormalPositionOffset
  foreach ($side in 9000, 9000, 10000, 9700) {
    [BitConverter]::GetBytes($side).CopyTo($saved, $offset)
    $offset += 4
  }
  Set-ItemProperty -Path $key -Name $PlacementValue -Value $saved
}

function Test-MissingMonitor {
  Set-MissingMonitor
  Invoke-Opening 'missing monitor' {
    param($App)
    # It was also closed minimized, this time from its normal size.
    Confirm-State 'missing monitor' $App 'normal'
    Confirm-Reachable $App
  }
}
