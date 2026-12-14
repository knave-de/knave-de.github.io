---
title: Keyboard Shortcuts
---

`MOD` defaults to <kbd>Super</kbd> and can be changed to <kbd>Alt</kbd> in **Knave Settings → Shortcuts** (`compositor.modkey`). Custom entries in `[[compositor.bind]]` replace only defaults with the same key combination.

## Desktop & system

| Shortcut | Action |
| --- | --- |
| <kbd>MOD</kbd> | Toggle Overview & launcher |
| <kbd>MOD</kbd>+<kbd>Return</kbd> | Launch terminal (`kitty`) |
| <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>L</kbd> | Lock screen |

## Windows & layout

| Shortcut | Action |
| --- | --- |
| <kbd>MOD</kbd>+<kbd>Q</kbd> | Close focused window |
| <kbd>MOD</kbd>+<kbd>V</kbd> | Toggle floating / tiled |
| <kbd>MOD</kbd>+<kbd>F</kbd> | Toggle maximize |
| <kbd>MOD</kbd>+<kbd>M</kbd> | Minimize focused window |
| <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>M</kbd> | Restore most recently minimized window |
| <kbd>MOD</kbd>+<kbd>Ctrl</kbd>+<kbd>Left</kbd> / <kbd>Right</kbd> | Resize master split by -5% / +5% |
| <kbd>MOD</kbd>+<kbd>Ctrl</kbd>+<kbd>R</kbd> | Reset master split to configured default |
| <kbd>MOD</kbd>+<kbd>Left Drag</kbd> | Move window (or swap tiled window) |
| <kbd>MOD</kbd>+<kbd>Right Drag</kbd> | Resize floating window or master split |

## Focus & window movement

| Shortcut | Action |
| --- | --- |
| <kbd>MOD</kbd>+<kbd>H</kbd> / <kbd>J</kbd> / <kbd>K</kbd> / <kbd>L</kbd> | Focus left / down / up / right |
| <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>H</kbd> / <kbd>J</kbd> / <kbd>K</kbd> / <kbd>L</kbd> | Move window left / down / up / right |
| <kbd>MOD</kbd>+<kbd>Tab</kbd> / <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>Tab</kbd> | Cycle focus forward / backward |

## Workspaces

| Shortcut | Action |
| --- | --- |
| <kbd>MOD</kbd>+<kbd>1</kbd> .. <kbd>MOD</kbd>+<kbd>0</kbd> | Switch to workspace 1–10 |
| <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>1</kbd> .. <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>0</kbd> | Move focused window to workspace 1–10 |
| <kbd>MOD</kbd>+<kbd>Left</kbd> / <kbd>MOD</kbd>+<kbd>Right</kbd> | Switch to previous / next workspace |
| <kbd>MOD</kbd>+<kbd>`</kbd> | Return to last active workspace |

## Media & hardware keys

| Key | Action |
| --- | --- |
| <kbd>XF86AudioRaiseVolume</kbd> / <kbd>XF86AudioLowerVolume</kbd> | Increase / decrease volume |
| <kbd>XF86AudioMute</kbd> / <kbd>XF86AudioMicMute</kbd> | Toggle output / microphone mute |
| <kbd>XF86MonBrightnessUp</kbd> / <kbd>XF86MonBrightnessDown</kbd> | Increase / decrease display brightness |
| <kbd>XF86AudioPlay</kbd> / <kbd>Pause</kbd> / <kbd>Next</kbd> / <kbd>Prev</kbd> / <kbd>Stop</kbd> | Control media playback via `playerctl` |

Screenshot shortcuts (`PRINT`, `CTRL+PRINT`, etc.) are unbound by default; see [Screenshots & CLI](/desktop/cli/#screenshots) to enable them.
