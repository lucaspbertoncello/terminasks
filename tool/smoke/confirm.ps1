<#
What the scripts of this folder use to compare what they see with what they
expect, and to tell it. Each script has two variables of its own for this:
$script:Failures counts each thing that is not as expected, and $script:Seen has
the lines about what it saw. The functions that take $App need window_api.ps1.

Usage: . "$PSScriptRoot/confirm.ps1"
#>

# An annotation is a single line. The percent sign goes first: it starts the
# codes of the other two.
function Write-Annotation([string]$Kind, [string]$Text) {
  $line = $Text.Replace('%', '%25').Replace("`r", '%0D').Replace("`n", '%0A')
  Write-Host "::${Kind}::$line"
}

# Tells the error that stopped the script, and counts it.
function Write-Stop([System.Management.Automation.ErrorRecord]$Stop) {
  $script:Failures++
  Write-Annotation 'error' "$($Stop.Exception.Message)`n$($Stop.ScriptStackTrace)"
}

# Tells what the script saw. Returns the exit code of the script: 0 when
# everything was as expected, 1 otherwise.
function Write-Outcome {
  if ($script:Seen) {
    Write-Annotation 'notice' ($script:Seen -join "`n")
  }
  return [int]($script:Failures -gt 0)
}

function Confirm-Equal([string]$What, [string]$Expected, [string]$Found) {
  if ($Found -cne $Expected) {
    $script:Failures++
    Write-Annotation 'error' "${What}: expected $Expected, found $Found"
  }
}

function Confirm-State([string]$What, $App, [string]$Expected) {
  Confirm-Equal $What $Expected (Get-WindowState $App.Window)
}

# The title bar of the system is gone: the app starts where the window does or,
# maximized, where the work area does.
function Confirm-AppTop([string]$Case, $App) {
  $area = Get-AppArea $App.Window
  $window = Get-WindowArea $App.Window
  if ((Get-WindowState $App.Window) -ceq 'maximized') {
    Confirm-Equal "${Case}, top of the app" (Get-WorkArea $window).Top $area.Top
  } elseif ([Math]::Abs($area.Top - $window.Top) -gt 1) {
    Confirm-Equal "${Case}, top of the app" "at most 1 px from $($window.Top)" $area.Top
  }
}

# All that the app draws has to be inside the work area of a monitor. The borders
# of the window are invisible, and may be outside.
function Confirm-OnScreen([string]$Case, $App) {
  $area = Get-AppArea $App.Window
  $work = Get-WorkArea $area
  $fits = $area.Left -ge $work.Left -and $area.Top -ge $work.Top -and
    $area.Right -le $work.Right -and $area.Bottom -le $work.Bottom
  if (-not $fits) {
    Confirm-Equal "${Case}, place of the app" "all of it inside $work" $area
  }
}
