<#
The scene of windows.ps1 in which the other version is already open: the
published one, for a build for tests, or the reverse. The app has to open a window
of its own all the same. It uses windows.ps1 and app_names.ps1.

Usage: . "$PSScriptRoot/other_version.ps1"
#>

function Test-BesideOtherVersion {
  $other = if ($script:Names.IsTest) { '9.9.9' } else { '0.0.0' }
  $instance = (Get-AppNames -Version $other).Instance
  # All that an open app shows to the next one: with the same name, this one
  # would end without a window.
  $taken = New-Object System.Threading.Mutex $false, $instance
  try {
    Invoke-Opening "beside version $other" {}
  } finally {
    $taken.Dispose()
  }
}
