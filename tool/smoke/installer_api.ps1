<#
What installer.ps1 and side_by_side.ps1 use to install, open and uninstall the
app, to start over, and to read its files and its database. It needs confirm.ps1 and window_api.ps1. When
an installer cannot do its part, it throws, with the end of what the installer
wrote.

Clear-AppData deletes the data of the app: only a script that refuses to run
outside GitHub may use this file.

Usage: . "$PSScriptRoot/installer_api.ps1"
#>

$SetupLimitMs = 180000
$DatabaseLimitMs = 10000
# How many lines of what an installer wrote go to the checks.
$LogLines = 15

# Prints one line, also about what goes wrong. It never creates the file.
$ReadDatabaseCode = @'
import pathlib, sqlite3, sys
try:
    address = pathlib.Path(sys.argv[1]).as_uri() + '?mode=ro'
    database = sqlite3.connect(address, uri=True)
    created = [moment for moment, in database.execute(
        'SELECT created_at FROM categories ORDER BY position')]
    check = database.execute('PRAGMA quick_check').fetchone()[0]
    first = created[0] if created else 'nothing'
    print(f'{len(created)} categories, the first of {first}, check {check}')
except Exception as error:
    print(f'not read: {error}')
'@

# Runs an installer or an uninstaller with nobody to answer it. Returns its exit
# code and the end of what it wrote.
function Invoke-Setup([string]$Path) {
  $log = [System.IO.Path]::GetTempFileName()
  $options = '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', "/LOG=`"$log`""
  $process = Start-Process -FilePath $Path -ArgumentList $options -PassThru
  # Windows PowerShell only knows the exit code of a process it holds.
  [void]$process.Handle
  # Not -Wait, which has no limit and would leave nothing to read.
  $hasEnded = $process.WaitForExit($SetupLimitMs)
  $told = (Get-Content -LiteralPath $log -Tail $LogLines -Encoding UTF8) -join "`n"
  if (-not $hasEnded) {
    throw "${Path}: expected it to end within $SetupLimitMs ms, found it running`n$told"
  }
  return @{ Code = $process.ExitCode; Told = $told }
}

function Install-App([string]$Setup, $Names) {
  $done = Invoke-Setup $Setup
  if ($done.Code -ne 0) {
    throw "installing ${Setup}: expected exit code 0, found $($done.Code)`n$($done.Told)"
  }
  Confirm-Installed "installing $Setup" $Names 'True'
}

function Invoke-Uninstaller($Names) {
  return Invoke-Setup (Join-Path $Names.ProgramFolder 'unins000.exe')
}

function Uninstall-App($Names) {
  $case = "uninstalling $($Names.WindowTitle)"
  Confirm-Installed "before $case" $Names 'True'
  $done = Invoke-Uninstaller $Names
  if ($done.Code -ne 0) {
    throw "${case}: expected exit code 0, found $($done.Code)`n$($done.Told)"
  }
  # The uninstaller deletes itself, and its folder, after it ended.
  [void](Wait-Until $CloseLimitMs { -not (Test-Path -LiteralPath $Names.ProgramFolder) })
  Confirm-Installed "after $case" $Names 'False'
}

# Says whether the program and its shortcut have to be there, or both gone.
function Confirm-Installed([string]$Case, $Names, [string]$Expected) {
  foreach ($path in $Names.ProgramFolder, $Names.Shortcut) {
    Confirm-Equal "${Case}, $path exists" $Expected (Test-Path -LiteralPath $path)
  }
}

function Get-ProgramFiles([string]$Folder) {
  return @(Get-ChildItem -LiteralPath $Folder -Recurse -File -Name)
}

# Expects the installed program to have the files of $Expected.
function Confirm-ProgramFiles([string]$Case, $Names, [string[]]$Expected) {
  $found = Get-ProgramFiles $Names.ProgramFolder
  $missing = @($Expected | Where-Object { $found -notcontains $_ })
  $told = if ($missing) { $missing -join ', ' } else { 'none' }
  Confirm-Equal "${Case}, missing of its $($Expected.Count) files" 'none' $told
}

function Open-Installed($Names) {
  return Open-App (Join-Path $Names.ProgramFolder 'terminasks.exe') $Names.WindowTitle
}

function Close-Installed([string]$Case, $App) {
  $closing = Close-App $App {}
  Confirm-Equal $Case 'exit code 0' "exit code $($closing.Code)"
}

# Deletes the data and the place of the window of one version. The app was opened
# and closed before, by windows.ps1: with neither there, the names are wrong, and
# finding nothing later would prove nothing.
function Clear-AppData($Names) {
  foreach ($path in $Names.DataFolder, $Names.PlacementKey) {
    if (-not (Test-Path -LiteralPath $path)) {
      throw "starting over: expected $path, left by windows.ps1, found nothing"
    }
    Remove-Item -LiteralPath $path -Recurse -Force
    if (Test-Path -LiteralPath $path) {
      throw "starting over: expected $path to be gone, found it"
    }
  }
}

# Expects a whole database with the five categories of a new one. Returns what is
# in it, to compare later: the moment of the first category tells one database
# from another. The app may still be creating it.
function Confirm-Database([string]$Case, $Names) {
  $read = @{ Text = '' }
  [void](Wait-Until $DatabaseLimitMs {
    $read.Text = [string](python -I -c $ReadDatabaseCode $Names.Database)
    $read.Text -notlike 'not read*'
  })
  if ($read.Text -notlike '5 categories, *, check ok') {
    Confirm-Equal "${Case}, $($Names.Database)" '5 categories, check ok' $read.Text
  }
  return $read.Text
}
