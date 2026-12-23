---
title: Workspaces & Gestures
---

Knave pairs numbered **permanent workspaces** with an automatic **dynamic tail**, so an empty workspace is always ready when you need it.

## How workspaces grow and clean up

- **Permanent workspaces** (default `1`) keeps that many workspaces permanently available from Workspace 1 upward.
- After the highest occupied workspace, Knave always keeps one trailing empty workspace ready.
- When you move away from an empty dynamic workspace at the end of the list, it is removed automatically.

## Switching and moving windows

| Action | Shortcut |
| --- | --- |
| Jump to workspace 1–10 | <kbd>MOD</kbd>+<kbd>1</kbd> through <kbd>MOD</kbd>+<kbd>0</kbd> |
| Move focused window to workspace 1–10 | <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>1</kbd> through <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>0</kbd> |
| Previous / next workspace | <kbd>MOD</kbd>+<kbd>Left</kbd> / <kbd>MOD</kbd>+<kbd>Right</kbd> |
| Return to previous workspace | <kbd>MOD</kbd>+<kbd>`</kbd> |
| Focus next monitor | <kbd>MOD</kbd>+<kbd>\</kbd> |
| Move focused window to next monitor | <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>\</kbd> |

Workspace switches slide windows and wallpaper smoothly (160 ms ease-out, respecting **Reduced motion** in **Knave Settings → Accessibility**) while keeping the status bar stationary. Turn on **Skip empty** in **Knave Settings → Workspaces** if you want next/previous navigation and swipes to skip empty workspaces.

## Touchpad gestures

By default, Knave binds three-finger libinput touchpad swipes:

- **3-finger swipe left / right:** Switch to the next or previous workspace.
- **3-finger swipe up / down:** Open or close [Overview](/desktop/overview/).

Change swipe directions or set an action to **None** (to pass three-finger swipes through to applications) in **Knave Settings → Gestures** (see [Input, Keyboard, Shortcuts & Gestures](/desktop/configuration/input/#gestures)).

## Multi-monitor workspaces

In extended multi-monitor layouts, each status bar and Overview show the workspaces owned by their own output. Click a monitor or press <kbd>MOD</kbd>+<kbd>\</kbd> to focus it; press <kbd>MOD</kbd>+<kbd>Shift</kbd>+<kbd>\</kbd> to move the focused window to the next monitor and follow focus.

Choose the extended workspace policy at session startup in **Knave Settings → Workspaces** (`compositor.workspace.mode` in `~/.config/knave/config.toml`; see [Windows, Workspaces & Rules](/desktop/configuration/windows/#workspaces)):

- **Independent per monitor** (`independent`, default): Each output has its own workspace list, local numbering starting at `1`, and independent dynamic growth. Configure per-output counts and growth under **Display → Display overrides**.
- **Synchronized across monitors** (`synchronized`): Switching workspaces moves every output to the same workspace number together while keeping each output's windows and tiling area separate. When **Skip empty workspaces** is enabled, empty synchronized groups are skipped as a unit.
- **Globally unique IDs** (`globally_unique`): Each workspace has a unique global ID owned by one output. A numbered shortcut focuses the output that owns that workspace, while relative shortcuts and history stay on the focused output. Configure each output's count, dynamic growth, and optional initial IDs under **Display → Display overrides**.

**Local vs. global IDs:** Keyboard shortcuts and relative navigation use local workspace numbers on the focused output (except numbered shortcuts in `globally_unique` mode, which target global ownership). `knave snapshot` and explicit `knave dispatch workspace` / `move-to-workspace` arguments always use global IDs. Single-output and mirrored setups share a single workspace list.
