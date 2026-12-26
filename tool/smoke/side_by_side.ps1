<#
Installs a published version and a build for tests on the same Windows, opens the
two together and uninstalls one after the other: neither may touch anything of
the other.

Usage: powershell -File tool/smoke/side_by_side.ps1 -Real <installer>
         -RealVersion <version> -Test <installer>

It comes after windows.ps1 and installer.ps1, on the two builds: it starts by
deleting the data that both keep for the user. So it only runs on GitHub. What it
saw is written as a notice of the checks, and each thing that is not as expected
as an error.
Exit code: 0 when everything is as expected, 1 otherwise.
#>
param(
  [Parameter(Mandatory = $true)][string]$Real,
  [Parameter(Mandatory = $true)][string]$RealVersion,
  [Parameter(Mandatory = $true)][string]$Test
)
if (-not $env:GITHUB_ACTIONS) {
  Write-Host 'side_by_side.ps1 deletes the data of the app: it only runs on GitHub'
  exit 1
}

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$script:Failures = 0
$script:Seen = @()

# Says of which of the two versions something has to be there: the folder of the
# data, which is born when the app opens, or the key with the place of the window,
# which is born when it closes.
function Confirm-Born([string]$Case, [string]$What, [bool]$OfReal, [bool]$OfTest) {
  Confirm-Equal "${Case}, $($RealNames[$What]) exists" $OfReal (Test-Path -LiteralPath $RealNames[$What])
  Confirm-Equal "${Case}, $($TestNames[$What]) exists" $OfTest (Test-Path -LiteralPath $TestNames[$What])
}

# Opens the two, closes them in the other order and leaves in $script:RealData and
# $script:TestData what each one has in its database.
function Test-OpenTogether {
  Confirm-Born 'before opening' 'DataFolder' $false $false
  $realApp = Open-Installed $RealNames
  try {
    Confirm-Born 'published version open' 'DataFolder' $true $false
    $testApp = Open-Installed $TestNames
    try {
      Confirm-Born 'the two open' 'DataFolder' $true $true
      $script:RealData = Confirm-Database 'the two open' $RealNames
      $script:TestData = Confirm-Database 'the two open' $TestNames
      Confirm-Born 'the two open' 'PlacementKey' $false $false
      Close-Installed 'closing the build for tests' $testApp
      Confirm-Born 'build for tests closed' 'PlacementKey' $false $true
    } finally {
      Stop-App $testApp.Process
    }
    Close-Installed 'closing the published version' $realApp
    Confirm-Born 'the two closed' 'PlacementKey' $true $true
  } finally {
    Stop-App $realApp.Process
  }
  $script:Seen += "published version: $($script:RealData)", "build for tests: $($script:TestData)"
}

# Uninstalls one version and expects the other to keep its program, its shortcut
# and its data, which was $KeptData.
function Test-UninstallingBeside([string]$Case, $Names, $KeptNames, [string]$KeptData) {
  $files = Get-ProgramFiles $KeptNames.ProgramFolder
  Uninstall-App $Names
  Confirm-Installed $Case $KeptNames 'True'
  Confirm-ProgramFiles "${Case}, the other" $KeptNames $files
  Confirm-Equal "${Case}, data of the other" $KeptData (Confirm-Database $Case $KeptNames)
  $script:Seen += "${Case}: looked for the $($files.Count) files, the shortcut and the data of the other"
}

try {
  # First, to tell what goes wrong in the others.
  . "$PSScriptRoot/confirm.ps1"
  . "$PSScriptRoot/app_names.ps1"
  . "$PSScriptRoot/window_api.ps1"
  . "$PSScriptRoot/installer_api.ps1"
  # Before deleting anything.
  $Real, $Test = $Real, $Test | ForEach-Object { (Resolve-Path -LiteralPath $_).ProviderPath }
  $RealNames = Get-AppNames -Version $RealVersion
  $TestNames = Get-AppNames -Version '0.0.0'
  Clear-AppData $RealNames
  Clear-AppData $TestNames
  Install-App $Real $RealNames
  Install-App $Test $TestNames
  Test-OpenTogether
  Test-UninstallingBeside 'build for tests uninstalled' $TestNames $RealNames $script:RealData
  Install-App $Test $TestNames
  Test-UninstallingBeside 'published version uninstalled' $RealNames $TestNames $script:TestData
  Uninstall-App $TestNames
} catch {
  Write-Stop $_
}
exit (Write-Outcome)
