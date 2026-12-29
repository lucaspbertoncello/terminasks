# Using terminasks

The app is in Portuguese. Everything can be done with the mouse or with the keyboard, and `?` opens the list of the keys inside the app.

## Keys

What acts on a task is for the one with the cursor. While a text is written, the letters are of the text.

| Keys | What they do |
| --- | --- |
| `↑` `↓` or `k` `j` | Go to the task above or below |
| `←` `→` or `h` `l` | Go to the column beside, or to the day beside in the agenda |
| `g` `G` | Go to the first or the last task of the column, or of the day in the agenda |
| `Shift` + `←` `→`, or `H` `L` | Move the task to the column beside |
| `x` or `Space` | Complete the task, or open it again |
| `Enter` or `e` | Edit the task |
| `n` or `a` | New task |
| `d` or `Delete` | Delete the task; a fixed one, only on that day |
| `[` `]` | Previous or next day |
| `{` `}` | Previous or next week |
| `1` to `7` | Day of the open week, from Monday |
| `t` | Back to today |
| `v` `V` | Next or previous view |
| `/` | Board: search in the tasks of the day |
| `f` `F` | Board: filter by category, or take every filter away |
| `+` `-` `0` | Agenda: taller or shorter hours, or the standard size |
| Arrows, then `Enter` | Heatmap: change the open day, and show it on the board |
| `b` | Open the notes, or close them from outside of their panel; in it, `Esc` closes them |
| `c` | Light or dark mode |
| `m` | Sound on or off |
| `:` | Command line |
| `Ctrl` + `Enter` (Cmd on macOS) | Save the form |
| `Esc` | Close or cancel |
| `?` | Help |

## Agenda

The mouse takes a block to another hour or another day, stretches it by its foot, and drags the borders of the days and the column of the hours to size them.

## Notes

The notes are in a panel at the right, which `b` opens and closes: loose or in folders, each with a title and a text of topics, items and boxes to mark, saved as it is written. A task can point at a note, and its card opens it.

A link of a note opens with a click while the note is read, and while it is written with a click on its arrow or with Ctrl and a click on its word (Cmd on macOS); the right button on it opens, copies or changes it.

## Command line

`:` opens the command line, in the status bar. Its commands are in Portuguese, as the app: the list over it says what each one does and narrows while it is typed. Tab completes, Enter runs and Esc closes it.

| To | Commands |
| --- | --- |
| Create a task | `nova <título>` |
| Go to a day or a view | `hoje`, `dia <dd/mm>`, `ver <quadro\|agenda\|heatmap>` |
| Change how the app looks and sounds | `tema <nome>`, `fonte <nome>`, `modo <claro\|escuro>`, `som <on\|off>` |
| Open a panel | `notas`, `categorias`, `fixas`, `copia`, `ajuda` |

Two of the panels change what the tasks are made of. `categorias` creates, renames, colors and deletes the categories. `fixas` lists the tasks that repeat, to edit one, to stop it or to create another.
