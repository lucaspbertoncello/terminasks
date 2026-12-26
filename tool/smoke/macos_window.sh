# What macos_app.sh uses to look at the windows of the Mac and to press its keys,
# through System Events. The machine of GitHub already lets it do so, and take
# photos: images/macos/scripts/build/configure-tccdb-macos.sh, in
# actions/runner-images. Without the permission, it says so in its answer. It needs
# confirm.sh.
#
# Usage: . tool/smoke/macos_window.sh
# shellcheck shell=bash

readonly ANSWER_SECONDS=60

# limited <command...>: ends the command when it does not answer. The Mac has no
# timeout, and one that asks for a permission would wait forever.
limited() {
  local code=0
  perl -e 'alarm shift; exec @ARGV or die "$ARGV[0]: $!\n"' "$ANSWER_SECONDS" \
    "$@" || code=$?
  tell_late "$code" "$1" "$ANSWER_SECONDS"
}

# System Events gives back a process by its name, and the two versions have the
# same one: the scripts below look for the number each time, inside a tell, and
# never keep the process.

# ask_window <process>: how many windows it has and, from the first one, the place
# and the size: 1 0,25,1024,743
ask_window() {
  limited osascript - "$1" << 'END'
on run argv
  set wanted to (item 1 of argv) as integer
  tell application "System Events"
    tell (first process whose unix id is wanted)
      set total to count windows
      if total is 0 then return "0 windows"
      set {x, y} to position of window 1
      set {w, h} to size of window 1
    end tell
  end tell
  return (total as text) & " " & x & "," & y & "," & w & "," & h
end run
END
}

# bring_to_front <process>
bring_to_front() {
  limited osascript - "$1" << 'END'
on run argv
  set wanted to (item 1 of argv) as integer
  tell application "System Events"
    set frontmost of (first process whose unix id is wanted) to true
    repeat 50 times
      if frontmost of (first process whose unix id is wanted) then return
      delay 0.1
    end repeat
  end tell
  error "expected the app in front of the others within 5 s"
end run
END
}

# Presses Cmd+Q, for the app in front.
press_quit() {
  limited osascript -e \
    'tell application "System Events" to keystroke "q" using command down'
}

# One line for each app that shows itself.
list_windows() {
  limited osascript << 'END'
set told to ""
tell application "System Events"
  repeat with found in (get unix id of (processes whose visible is true))
    set wanted to found as integer
    tell (first process whose unix id is wanted)
      set told to told & wanted & " " & (get name) & ": " & (count windows) & " windows, front: " & (get frontmost) & linefeed
    end tell
  end repeat
end tell
return told
END
}
