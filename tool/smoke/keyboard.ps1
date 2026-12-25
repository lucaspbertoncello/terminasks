<#
What windows.ps1 uses to write in the app as a person would, with the keys of the
computer. They go to the window in front, so it has to be the one of the app. It
needs window_api.ps1.

Usage: . "$PSScriptRoot/keyboard.ps1"
#>

$EnterKey = 0x0D
$AltKey = 0x12

Add-Type -Namespace Smoke -Name Keyboard -MemberDefinition @'
public const uint Release = 2;

[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr window);
[DllImport("user32.dll")] public static extern uint MapVirtualKey(uint key, uint kind);
[DllImport("user32.dll")]
public static extern void keybd_event(byte key, byte place, uint flags, UIntPtr extra);
'@

# Presses and releases a key, given by its virtual code.
function Send-Key([byte]$Key) {
  # Flutter tells the keys by their place on the keyboard.
  $place = [byte][Smoke.Keyboard]::MapVirtualKey($Key, 0)
  [Smoke.Keyboard]::keybd_event($Key, $place, 0, [UIntPtr]::Zero)
  [Smoke.Keyboard]::keybd_event($Key, $place, [Smoke.Keyboard]::Release, [UIntPtr]::Zero)
  Start-Sleep -Milliseconds $PollMs
}

# Writes small letters and digits: the code of their keys is that of the capital.
function Send-Text([string]$Text) {
  foreach ($character in $Text.ToUpperInvariant().ToCharArray()) {
    Send-Key ([byte]$character)
  }
}

# Brings the app to the front. Throws when it does not come: the keys would go to
# another program.
function Set-InFront($App) {
  if ([Smoke.Native]::GetForegroundWindow() -ne $App.Window) {
    # Windows only obeys the program that had the last key.
    Send-Key $AltKey
    [void][Smoke.Keyboard]::SetForegroundWindow($App.Window)
  }
  $isInFront = Wait-Until $ReactLimitMs {
    [Smoke.Native]::GetForegroundWindow() -eq $App.Window
  }
  if (-not $isInFront) {
    throw "bringing the app to the front: found $(Get-FrontProgram) there"
  }
}
