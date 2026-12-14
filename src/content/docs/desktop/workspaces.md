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

Workspace switches slide windows and wallpaper smoothly (160 ms ease-out, respecting **Reduced motion** in **Knave Settings → Accessibility**) while keeping the status bar stationary. Turn on **Skip empty** in **Knave Settings → Workspaces** if you want next/previous navigation and swipes to skip empty workspaces.

## Touchpad gestures

By default, Knave binds three-finger libinput touchpad swipes:

- **3-finger swipe left / right:** Switch to the next or previous workspace.
- **3-finger swipe up / down:** Open or close [Overview](/desktop/overview/).

Change swipe directions or set an action to **None** (to pass three-finger swipes through to applications) in **Knave Settings → Gestures** (see [Input, Keyboard, Shortcuts & Gestures](/desktop/configuration/input/#gestures)).

## Multi-monitor workspaces

- Each connected display shows its own active workspace independently, and each status bar highlights the workspace on its display.
- Click a display to focus it, or press a number shortcut for a workspace already visible on another display to focus that display.
- Relative workspace shortcuts (<kbd>MOD</kbd>+<kbd>Left</kbd>/<kbd>Right</kbd>) skip workspaces currently visible on another output.
