---
title: Notes
---

**Notes** ([knave-notepad](https://github.com/knave-de/knave-notepad)) is a plain-text editor built with `knave-ui`. Its binary is `knave-notepad` and its launcher name is **Notes**.

![Notes showing the Library tab and open editor tabs](../../../assets/screenshots/app-notes.png)

## Install and launch

See the [installation guide](/introduction/getting-started/) to install Knave and its apps.


Launch **Notes** from Overview to open the **Library**, or pass file paths from the command line (`knave-notepad ./README.md`) to open an editor window directly. Each window keeps its own tabs, cursor, selection, and scroll position while sharing text and undo history across windows viewing the same document.

## Managed notes and files

- **Autosaving Library:** Managed notes created with **New note** (<kbd>Ctrl</kbd>+<kbd>N</kbd> or <kbd>Ctrl</kbd>+<kbd>T</kbd>) autosave to the Library; the first non-empty line becomes the title unless renamed.
- **Filesystem editing:** **Open File** (<kbd>Ctrl</kbd>+<kbd>O</kbd>) edits files on disk directly while preserving UTF-8 BOM, uniform LF/CRLF/CR line endings, and trailing newlines. Bookmark a file to pin its path in the Library, or use **Import as Note** / **Export as File** to copy between managed notes and disk.
- **Safe saves & crash recovery:** Saving verifies file identity and detects external modifications (offering Reload, Overwrite, Save As, or Cancel). Unsaved edits to external files are checkpointed for recovery after a crash.

## Shortcuts

| Shortcut | Action |
| --- | --- |
| <kbd>Ctrl</kbd>+<kbd>T</kbd> / <kbd>Ctrl</kbd>+<kbd>N</kbd> | New managed note |
| <kbd>Ctrl</kbd>+<kbd>O</kbd> | Open file |
| <kbd>Ctrl</kbd>+<kbd>W</kbd> | Close current tab |
| <kbd>Ctrl</kbd>+<kbd>Tab</kbd> / <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>Tab</kbd> | Switch tabs |
| <kbd>Ctrl</kbd>+<kbd>S</kbd> / <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>S</kbd> | Save / Save As or Export |
| <kbd>Ctrl</kbd>+<kbd>F</kbd> / <kbd>Ctrl</kbd>+<kbd>H</kbd> | Find / Replace (literal, case-sensitive) |
| <kbd>Ctrl</kbd>+<kbd>Z</kbd> / <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>Z</kbd> | Undo / Redo (plain editing) |
| <kbd>Ctrl</kbd>+<kbd>+</kbd> / <kbd>-</kbd> / <kbd>0</kbd> | Adjust or reset font size |

## Vim motions & settings

Toggle **Vim motions** in Notes' in-app **Settings** (along with font size, line numbers, relative numbers, spaces/tabs, tab width `1–16`, auto-indent, current-line highlight, and visible whitespace).

Supported modal editing includes Normal/Insert/Visual modes, counts, motions (`hjkl`, word/line, `gg`/`G`), operators (`d`, `c`, `y`, `p`/`P`, `.`, `u`/`Ctrl+R`), shared registers across tabs, literal search (`/` / `?`, `n` / `N`), and Ex commands (`:w`, `:q`, `:wq`, `:x`, `:e <path>`, `:123`, `:set nu|rnu|et|ai|ts=N`).

## Storage locations

| Path | Purpose |
| --- | --- |
| `~/.local/share/knave-notepad/notes/<uuid>.json` | Individual managed note records |
| `~/.local/share/knave-notepad/library.json` | Library index, bookmarked file paths, and tab order |
| `~/.config/knave-notepad/settings.json` | Editor preferences |
| `~/.local/state/knave-notepad/recovery/<uuid>.json` | Crash-recovery checkpoints for unsaved external edits |
