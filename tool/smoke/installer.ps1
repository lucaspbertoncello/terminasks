<#
Installs the app, opens it, installs it again over the open one and uninstalls
it, as a person would along the months. The data has to stay all the while.

Usage: powershell -File tool/smoke/installer.ps1 -Setup <installer> -Version <version>

It comes after windows.ps1, on the same build: it starts by deleting the data that
the app of this version keeps for the user. So it only runs on GitHub. What it saw
is written as a notice of the checks, and each thing that is not as expected as an
error.
Exit code: 0 when everything is as expected, 1 otherwise.
#>
param(
  [Parameter(Mandatory = $true)][string]$Setup,
  [Parameter(Mandatory = $true)][string]$Version
)
if (-not $env:GITHUB_ACTIONS) {
  Write-Host 'installer.ps1 deletes the data of the app: it only runs on GitHub'
  exit 1
}

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$BuildFolder = Join-Path $PSScriptRoot '..\..\build\windows\x64\runner\Release'
# A file of the app that nobody holds while it is open.
$SpoiledFile = 'data\flutter_assets\NOTICES.Z'

$script:Failures = 0
$script:Seen = @()

# Without a file of the build, the app may open here and not on another computer.
function Confirm-WholeProgram {
  $built = Get-ProgramFiles $BuildFolder
  Confirm-ProgramFiles 'installed build' $script:Names $built
  $script:Seen += "installed $($built.Count) files in $($script:Names.ProgramFolder)"
}

function Test-UninstallingOpenApp($App) {
  $case = 'uninstalling the open app'
  $before = Get-ProgramFiles $script:Names.ProgramFolder
  $done = Invoke-Uninstaller $script:Names
  if ($done.Code -eq 0) {
    Confirm-Equal $case 'an exit code other than 0' "0`n$($done.Told)"
  }
  Confirm-Equal "${case}, app ended" 'False' $App.Process.HasExited
  Confirm-Installed $case $script:Names 'True'
  Confirm-ProgramFiles $case $script:Names $before
  $script:Seen += "${case}: gave up with exit code $($done.Code)"
}

# Spoils a file, to see the new version put it back, and installs over the app.
function Test-InstallingOverOpenApp($App) {
  $case = 'installing over the open app'
  $installed = Join-Path $script:Names.ProgramFolder $SpoiledFile
  $built = (Get-FileHash -LiteralPath (Join-Path $BuildFolder $SpoiledFile)).Hash
  Set-Content -LiteralPath $installed -Value 'spoiled'
  Confirm-Equal "${case}, file spoiled before" 'True' ((Get-FileHash -LiteralPath $installed).Hash -cne $built)
  Confirm-Equal "${case}, app open before" 'False' $App.Process.HasExited

  Install-App $Setup $script:Names
  Confirm-Equal "${case}, $SpoiledFile" $built (Get-FileHash -LiteralPath $installed).Hash
  # Killed, it would end with another code.
  Confirm-Equal "${case}, the app that was open" 'the app ended with code 0' (Get-OpeningState $App.Process)
  $script:Seen += "${case}: $(Get-OpeningState $App.Process)"
}

function Test-FirstVersion {
  Install-App $Setup $script:Names
  Confirm-WholeProgram
  $app = Open-Installed $script:Names
  try {
    $script:Data = Confirm-Database 'first opening' $script:Names
    $script:Seen += "first opening: $($script:Data)"
    Test-UninstallingOpenApp $app
    Test-InstallingOverOpenApp $app
  } finally {
    Stop-App $app.Process
  }
  Confirm-Equal 'database after installing over' $script:Data (Confirm-Database 'after installing over' $script:Names)
}

function Test-NextVersion {
  $app = Open-Installed $script:Names
  try {
    Close-Installed 'closing the new version' $app
  } finally {
    Stop-App $app.Process
  }
  Uninstall-App $script:Names
  Confirm-Equal 'database after uninstalling' $script:Data (Confirm-Database 'after uninstalling' $script:Names)
  $script:Seen += 'uninstalled: the program is gone, and the data is the same'
}

try {
  # First, to tell what goes wrong in the others.
  . "$PSScriptRoot/confirm.ps1"
  . "$PSScriptRoot/app_names.ps1"
  . "$PSScriptRoot/window_api.ps1"
  . "$PSScriptRoot/installer_api.ps1"
  # Before deleting anything.
  $Setup = (Resolve-Path -LiteralPath $Setup).ProviderPath
  $script:Names = Get-AppNames -Version $Version
  Clear-AppData $script:Names
  Test-FirstVersion
  Test-NextVersion
} catch {
  Write-Stop $_
}
exit (Write-Outcome)
