<#
The names of the app that the scripts of this folder need. A build for tests,
whose version is 0.0.0, has names of its own. They repeat what is in
windows/runner/app_names.h, in lib/domain/version/app_build.dart and in
tool/release/windows/terminasks.iss.

Usage: . "$PSScriptRoot/app_names.ps1"
#>

# Returns the names of the app of $Version: the folder of its data, the file of
# its database, the key of the registry with the place of its window, the title
# of its window, what keeps it from opening twice, the folder where it is installed
# and its shortcut in the Start menu. It touches none of them.
function Get-AppNames([Parameter(Mandatory = $true)][string]$Version) {
  # Something may come after the three numbers, as in 0.0.0+7.
  if ($Version -match '^0\.0\.0(\D|$)') {
    $isTest = $true
    $dataName = 'terminasks-teste'
    $title = 'terminasks (teste)'
    $instance = 'Local\dev.terminasks.terminasks.teste'
  } else {
    $isTest = $false
    $dataName = 'terminasks'
    $title = 'terminasks'
    $instance = 'Local\dev.terminasks.terminasks'
  }
  $folder = Join-Path $env:APPDATA $dataName
  return @{
    IsTest = $isTest
    DataFolder = $folder
    Database = Join-Path $folder 'terminasks.sqlite'
    PlacementKey = "HKCU:\Software\$dataName"
    WindowTitle = $title
    Instance = $instance
    ProgramFolder = Join-Path $env:LOCALAPPDATA "Programs\$dataName"
    Shortcut = Join-Path ([Environment]::GetFolderPath('Programs')) "$title.lnk"
  }
}
