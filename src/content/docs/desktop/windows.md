---
title: Windows & Tiling
---

Knave arranges windows automatically into a **master-stack** layout so new windows fit side by side without manual placement.

![Two tiled applications side by side on the Knave desktop](../../../assets/screenshots/desktop-tiling.png)

## Master-stack layout

- A single tiled window fills the usable workspace area (minus gaps and the status bar).
- Opening a second window splits the workspace into a **master** area (`50%` by default, configurable from `10–90%`) and a **stack** area.
- By default, master sits on the **left** (`master_position = "left"`), stack windows run vertically on the right, and new tiled windows append to the **end of the stack** (`new_window = "stack_end"`).
- `left` and `right` split horizontally with a vertical stack; `top` and `bottom` split vertically with a horizontal stack. Custom stack weights carry over when you change orientation.
- Configure default `master_position`, `master_percent`, and `new_window` placement under **Knave Settings → Windows → Tiling layout** (see [Tiling layout](/desktop/configuration/windows/#tiling-layout)).

## Focus and moving windows

| Action | Shortcut | Notes |
| --- | --- | --- |
| Focus directionally | <kbd>MOD</kbd>+<kbd>H</kbd>/<kbd>J</kbd>/<kbd>K</kbd>/<kbd>L</kbd> | Left, down, up, right |
| Cycle focus | <kbd>MOD</kbd>+<kbd>Tab</kbd> / <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>Tab</kbd> | Walks layout or most-recently-used order |
| Move / swap tiled window | <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>H</kbd>/<kbd>J</kbd>/<kbd>K</kbd>/<kbd>L</kbd> | Swaps with neighbor or promotes to master |
| Promote to master | <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>Return</kbd> | Swaps focused tiled window with master (or master with the first stack window) |
| Move window with pointer | <kbd>MOD</kbd>+<kbd>Left Drag</kbd> | Moves floating windows; swaps tiled drop targets |
| Close focused window | <kbd>MOD</kbd>+<kbd>Q</kbd> | Requests graceful close |

Moving the pointer also focuses the window underneath by default (**Focus follows mouse** in **Knave Settings → Input & devices**). `MOD` defaults to <kbd>Super</kbd> and can be changed to <kbd>Alt</kbd> in **Knave Settings → Shortcuts**.

## Resizing & orientation

- **Drag dividers or edges directly:** Drag the divider between master and stack, a stack divider (vertical or horizontal depending on master position, resizing only its two neighbors), or any floating window edge/corner with a plain left-click drag. Cursors follow the active split axis; press <kbd>Escape</kbd> to cancel an active drag. Changing orientation cancels any in-progress divider drag cleanly.
- **Pointer resize shortcut:** Hold <kbd>MOD</kbd>+<kbd>Right Drag</kbd> anywhere on a window to resize a floating window from its nearest corner or adjust the master split for tiled windows.
- **Keyboard split adjustment:** Press <kbd>MOD</kbd>+<kbd>Ctrl</kbd>+<kbd>Left</kbd> / <kbd>Right</kbd> to adjust the master size by -5% / +5% (clamped to `10–90%`; positive always grows master regardless of which side it occupies).
- **Per-workspace orientation & resets:** Both master size and master position can be overridden per workspace at runtime and survive `knave reload`. Use `knave dispatch set-master-position <left|right|top|bottom>` or `cycle-master-position [next|previous]` (clockwise `left → top → right → bottom → left`). Press <kbd>MOD</kbd>+<kbd>Ctrl</kbd>+<kbd>R</kbd> (`reset-master`) to reset only the active workspace's master ratio, or bind/run `reset-layout` to reset its master ratio, master position, and custom stack weights to the configured defaults. To clear saved user overrides in `config.toml`, use **Use inherited layout** in **Knave Settings → Windows → Tiling layout**.

## Floating, maximize, and minimize

| State | Shortcut | Behavior |
| --- | --- | --- |
| Float / tile | <kbd>MOD</kbd>+<kbd>V</kbd> | Toggles between tiled and floating, remembering floating geometry |
| Maximize | <kbd>MOD</kbd>+<kbd>F</kbd> | Fills usable area while preserving tiled/floating layout behind it |
| Minimize | <kbd>MOD</kbd>+<kbd>M</kbd> | Hides the window into the workspace's Overview minimized tray |
| Restore minimized | <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>M</kbd> | Restores and focuses the most recently minimized window |

You can also toggle float, maximize, minimize, and close from the hover controls in [Overview](/desktop/overview/). Fullscreen apps cover the entire output and take precedence over maximization.

To configure titlebars, borders, gaps, blur, or automatic per-app placement rules, see [Windows, Workspaces & Rules](/desktop/configuration/windows/).
