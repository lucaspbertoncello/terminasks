<#
The scene of windows.ps1 in which the app is already open as administrator, and
someone opens it again without that: Windows does not let the second one even
touch what the first one holds. The second has to end all the same, since two of
them would write over each other. It uses windows.ps1.

Usage: . "$PSScriptRoot/refused_instance.ps1"
#>

function Test-RefusedInstance {
  $case = 'opening beside one open as administrator'
  # A list with nobody in it refuses everyone, as the one of an administrator
  # refuses who is not.
  $nobody = New-Object System.Security.AccessControl.MutexSecurity
  $nobody.SetAccessRuleProtection($true, $false)
  $isNew = $false
  $taken = New-Object System.Threading.Mutex($false, $script:Names.Instance, [ref]$isNew, $nobody)
  try {
    Confirm-Equal "${case}, name free before it" 'True' $isNew
    $app = Start-App $Exe
    try {
      [void]$app.WaitForExit($CloseLimitMs)
      $found = Get-OpeningState $app
      Confirm-Equal $case 'the app ended with code 0' $found
      $script:Seen += "${case}: $found"
    } finally {
      Stop-App $app
    }
  } finally {
    $taken.Dispose()
  }
}
