<#
The scene of windows.ps1 in which a person writes a task and closes the app before
the database takes it: the app has to wait. It proves too that the keys of the
computer reach the app. It uses windows.ps1 and the other files of this folder.

Usage: . "$PSScriptRoot/saved_close.ps1"
#>

# The byte that SQLite locks to write: RESERVED_BYTE, in its os.h.
$WriteLockByte = 0x40000001

# How long the app has to show what a key opened or wrote.
$ShowMs = 1000
# From Enter to the close, and from the close to the end of the lock. Together,
# less than the 2 s for which the app waits for a file in use.
$SaveToCloseMs = 300
$HeldMs = 500

# Says whether $Text is in the file of the database, which others may be using.
function Test-InDatabase([string]$Text) {
  $file = [System.IO.File]::Open($script:Names.Database, 'Open', 'Read', 'ReadWrite')
  try {
    $bytes = New-Object byte[] $file.Length
    [void]$file.Read($bytes, 0, $bytes.Length)
  } finally {
    $file.Dispose()
  }
  return [System.Text.Encoding]::ASCII.GetString($bytes).Contains($Text)
}

function Test-SavedClose {
  $case = 'closed while saving'
  $title = 'smoke' + [Guid]::NewGuid().ToString('N').Substring(0, 12)
  $failuresBefore = $script:Failures
  $database = [System.IO.File]::Open($script:Names.Database, 'Open', 'ReadWrite', 'ReadWrite')
  try {
    Invoke-Opening $case {
      param($App)
      Set-InFront $App
      Send-Text 'n'
      Start-Sleep -Milliseconds $ShowMs
      Send-Text $title
      Start-Sleep -Milliseconds $ShowMs
      [void](Save-AppPhoto $App (Join-Path $script:Folder 'written.png'))
      $database.Lock($WriteLockByte, 1)
      Send-Key $EnterKey
      Start-Sleep -Milliseconds $SaveToCloseMs
    } {
      param($App)
      Start-Sleep -Milliseconds $HeldMs
      $hasEnded = $App.Process.HasExited
      $isSaved = Test-InDatabase $title
      $database.Unlock($WriteLockByte, 1)
      Confirm-Equal "${case}, app ended with the write held" 'False' $hasEnded
      Confirm-Equal "${case}, task saved with the write held" 'False' $isSaved
    }
  } finally {
    $database.Dispose()
  }
  Confirm-Equal "${case}, task saved after the end" 'True' (Test-InDatabase $title)
  if ($script:Failures -eq $failuresBefore) {
    $script:Seen += "${case}: the keys wrote a task, and the app ended only after saving it"
  }
}
