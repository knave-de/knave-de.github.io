---
title: Keyboard Shortcuts
---

`MOD` defaults to <kbd>Super</kbd> and can be changed to <kbd>Alt</kbd> in **Knave Settings → Shortcuts**. Custom entries override only matching defaults; unmentioned shortcuts stay active.

## Desktop & system

| Shortcut | Action |
| --- | --- |
| <kbd>MOD</kbd> | Toggle Overview & launcher |
| <kbd>MOD</kbd>+<kbd>Return</kbd> | Launch terminal (`kitty`) |
| <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>L</kbd> | Lock screen |

## Screenshots

| Shortcut | Action |
| --- | --- |
| <kbd>Print</kbd> | Capture region to `Pictures/Screenshots` |
| <kbd>Shift</kbd>+<kbd>Print</kbd> | Capture focused output to `Pictures/Screenshots` |
| <kbd>MOD</kbd>+<kbd>Print</kbd> | Capture focused window to `Pictures/Screenshots` |
| <kbd>Ctrl</kbd>+<kbd>Print</kbd> | Copy region screenshot to clipboard |
| <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>Print</kbd> | Copy focused output screenshot to clipboard |
| <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>Print</kbd> | Copy focused window screenshot to clipboard |

Saved screenshots use local timestamps (`Screenshot_YYYY-MM-DD_HH-MM-SS.png`, appending `-1`, `-2`, … on collisions).

## Windows & layout

| Shortcut | Action |
| --- | --- |
| <kbd>MOD</kbd>+<kbd>Q</kbd> | Close focused window |
| <kbd>MOD</kbd>+<kbd>V</kbd> | Toggle floating / tiled |
| <kbd>MOD</kbd>+<kbd>F</kbd> | Toggle maximize |
| <kbd>MOD</kbd>+<kbd>M</kbd> | Minimize focused window |
| <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>M</kbd> | Restore most recently minimized window |
| <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>Return</kbd> | Swap focused tiled window with master (or master with first stack window) |
| <kbd>MOD</kbd>+<kbd>Ctrl</kbd>+<kbd>Left</kbd> / <kbd>Right</kbd> | Adjust master size by -5% / +5% (positive always grows master) |
| <kbd>MOD</kbd>+<kbd>Ctrl</kbd>+<kbd>R</kbd> | Reset active workspace's master ratio to configured default (`reset-master`) |
| <kbd>MOD</kbd>+<kbd>Left Drag</kbd> | Move window (or swap tiled window) |
| <kbd>MOD</kbd>+<kbd>Right Drag</kbd> | Resize floating window or master split |

`set-master-position` (`left`, `right`, `top`, `bottom`), `cycle-master-position` (`next` or `previous`, defaulting to clockwise `next`), and `reset-layout` (resets ratio, position, and stack weights on the active workspace) are also available as custom bindings or `knave dispatch` actions.

## Focus & window movement

| Shortcut | Action |
| --- | --- |
| <kbd>MOD</kbd>+<kbd>H</kbd> / <kbd>J</kbd> / <kbd>K</kbd> / <kbd>L</kbd> | Focus left / down / up / right |
| <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>H</kbd> / <kbd>J</kbd> / <kbd>K</kbd> / <kbd>L</kbd> | Move window left / down / up / right |
| <kbd>MOD</kbd>+<kbd>Tab</kbd> / <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>Tab</kbd> | Cycle focus forward / backward |

## Monitors

| Shortcut | Action |
| --- | --- |
| <kbd>MOD</kbd>+<kbd>\</kbd> | Focus next enabled monitor and move the pointer onto it |
| <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>\</kbd> | Move focused window to next enabled monitor and follow focus |

`focus-previous-monitor` and `move-to-previous-monitor` are also available as custom bindings or `knave dispatch` actions.

## Workspaces

| Shortcut | Action |
| --- | --- |
| <kbd>MOD</kbd>+<kbd>1</kbd> .. <kbd>MOD</kbd>+<kbd>0</kbd> | Switch to workspace 1–10 |
| <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>1</kbd> .. <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>0</kbd> | Move focused window to workspace 1–10 |
| <kbd>MOD</kbd>+<kbd>Left</kbd> / <kbd>MOD</kbd>+<kbd>Right</kbd> | Switch to previous / next workspace |
| <kbd>MOD</kbd>+<kbd>`</kbd> | Return to last active workspace |

In extended multi-monitor setups, workspace shortcuts use local numbers on the focused output by default (`independent` mode); see [Multi-monitor workspaces](/desktop/workspaces/#multi-monitor-workspaces) for `synchronized` and `globally_unique` modes.

## Media & hardware keys

| Key | Action |
| --- | --- |
| <kbd>XF86AudioRaiseVolume</kbd> / <kbd>XF86AudioLowerVolume</kbd> | Increase / decrease volume |
| <kbd>XF86AudioMute</kbd> / <kbd>XF86AudioMicMute</kbd> | Toggle output / microphone mute |
| <kbd>XF86MonBrightnessUp</kbd> / <kbd>XF86MonBrightnessDown</kbd> | Increase / decrease display brightness |
| <kbd>XF86AudioPlay</kbd> / <kbd>Pause</kbd> / <kbd>Next</kbd> / <kbd>Prev</kbd> / <kbd>Stop</kbd> | Control media playback via `playerctl` |

Customize or add bindings in **Knave Settings → Shortcuts** (see [Input, Keyboard, Shortcuts & Gestures](/desktop/configuration/input/#shortcuts)).
