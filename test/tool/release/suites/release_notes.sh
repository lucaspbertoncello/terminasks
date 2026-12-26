# The title and the text of a version, for release_scripts_test.sh.
# shellcheck shell=bash

readonly NOTES=$ROOT/tool/release/release_notes.sh

# confirm_notes <what> <tag> <title> <text before how to open it>
confirm_notes() {
  local left=$work/notes/left-$2 opening
  opening=$(sed "s/@VERSION@/${2#v}/g" "$ROOT/tool/release/first_opening.md")
  accepts "$1" "title: $3" \
    in_folder "$work/notes/checkout" bash "$NOTES" "$2" "$left"
  confirm_text "$1: the title" "$3" "$left/title.txt"
  confirm_text "$1: the text" "$4$opening" "$left/notes.md"
}

test_notes() {
  local origin=$work/notes/origin
  mkdir "$work/notes"
  make_origin "$origin"
  tag_version "$origin" v0.1.0
  tag_version "$origin" v0.2.0 v0.2.0
  tag_version "$origin" v0.3.0 0.3.0
  tag_version "$origin" v0.4.0 ''
  tag_version "$origin" v1.0.0 'O quadro & a agenda'
  tag_version "$origin" v1.1.0 $'As notas têm "título"\nna linha de baixo\n\n- uma\n- outra'
  tag_version "$origin" v1.2.0 $'v1.2.0\n\nSó consertos.'
  check_out_whole "$origin" v1.0.0 "$work/notes/checkout"

  confirm_notes 'a tag with no message' v0.1.0 0.1.0 ''
  confirm_notes 'a tag with only its name' v0.2.0 0.2.0 ''
  confirm_notes 'a tag with only the number' v0.3.0 0.3.0 ''
  confirm_notes 'a tag with an empty message' v0.4.0 0.4.0 ''
  confirm_notes 'a message of one line' v1.0.0 'O quadro & a agenda' ''
  confirm_notes 'a message with more lines' v1.1.0 'As notas têm "título"' \
    $'na linha de baixo\n\n- uma\n- outra\n\n'
  confirm_notes 'a text under the number' v1.2.0 1.2.0 $'Só consertos.\n\n'

  refuses 'a tag that is not there' 'expected the tag v9.0.0' \
    in_folder "$work/notes/checkout" bash "$NOTES" v9.0.0 "$work/notes/none"
}

# A command to copy, with nothing to fill in.
test_opening() {
  accepts 'the command of Linux with the number' \
    'sudo apt install ./terminasks-1.0.0-linux-amd64.deb' \
    cat "$work/notes/left-v1.0.0/notes.md"
}

test_arguments_of_notes() {
  local usage='usage: bash tool/release/release_notes.sh'
  refuses 'no tag' "$usage" bash "$NOTES"
  refuses 'no folder' "$usage" bash "$NOTES" v1.0.0
}

test_notes
test_opening
test_arguments_of_notes
