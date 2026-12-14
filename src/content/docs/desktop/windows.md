---
title: Windows & Tiling
---

Knave arranges windows automatically into a **master-stack** layout so new windows fit side by side without manual placement.

![Two tiled applications side by side on the Knave desktop](../../../assets/screenshots/desktop-tiling.png)

## Master-stack layout

- A single tiled window fills the usable workspace area (minus gaps and the status bar).
- Opening a second window places the **master** window on the left (`50%` width by default) and the **stack** on the right.
- Additional tiled windows stack vertically in the right column.

## Focus and moving windows

| Action | Shortcut | Notes |
| --- | --- | --- |
| Focus directionally | <kbd>MOD</kbd>+<kbd>H</kbd>/<kbd>J</kbd>/<kbd>K</kbd>/<kbd>L</kbd> | Left, down, up, right |
| Cycle focus | <kbd>MOD</kbd>+<kbd>Tab</kbd> / <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>Tab</kbd> | Walks layout or most-recently-used order |
| Move / swap tiled window | <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>H</kbd>/<kbd>J</kbd>/<kbd>K</kbd>/<kbd>L</kbd> | Swaps with neighbor or promotes to master |
| Move window with pointer | <kbd>MOD</kbd>+<kbd>Left Drag</kbd> | Moves floating windows; swaps tiled drop targets |
| Close focused window | <kbd>MOD</kbd>+<kbd>Q</kbd> | Requests graceful close |

Moving the pointer also focuses the window underneath by default (**Focus follows mouse** in **Knave Settings → Input & devices**). `MOD` defaults to <kbd>Super</kbd> and can be changed to <kbd>Alt</kbd> in **Knave Settings → Shortcuts**.

## Resizing

- **Drag dividers or edges directly:** Drag the gap between master and stack, a horizontal stack divider (resizes only its two neighbors), or any floating window edge/corner with a plain left-click drag.
- **Pointer resize shortcut:** Hold <kbd>MOD</kbd>+<kbd>Right Drag</kbd> anywhere on a window to resize a floating window from its nearest corner or adjust the master split for tiled windows.
- **Keyboard split adjustment:** Press <kbd>MOD</kbd>+<kbd>Ctrl</kbd>+<kbd>Left</kbd> / <kbd>Right</kbd> to step the master width by ±5%, or <kbd>MOD</kbd>+<kbd>Ctrl</kbd>+<kbd>R</kbd> to reset to your configured **Master width**.

## Floating, maximize, and minimize

| State | Shortcut | Behavior |
| --- | --- | --- |
| Float / tile | <kbd>MOD</kbd>+<kbd>V</kbd> | Toggles between tiled and floating, remembering floating geometry |
| Maximize | <kbd>MOD</kbd>+<kbd>F</kbd> | Fills usable area while preserving tiled/floating layout behind it |
| Minimize | <kbd>MOD</kbd>+<kbd>M</kbd> | Hides the window into the workspace's Overview minimized tray |
| Restore minimized | <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>M</kbd> | Restores and focuses the most recently minimized window |

You can also toggle float, maximize, minimize, and close from the hover controls in [Overview](/desktop/overview/). Fullscreen apps cover the entire output and take precedence over maximization.

To configure titlebars, borders, gaps, blur, or automatic per-app placement rules, see [Windows, Workspaces & Rules](/desktop/configuration/windows/).
