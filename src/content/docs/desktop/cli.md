---
title: Screenshots & CLI
---

The `knave` command validates configuration, reloads live settings, inspects compositor state, captures screenshots, and dispatches actions from scripts or shortcuts.

## Screenshots

Knave binds screenshot shortcuts by default (<kbd>Print</kbd>, <kbd>Shift</kbd>+<kbd>Print</kbd>, and <kbd>MOD</kbd>+<kbd>Print</kbd> save to `Pictures/Screenshots`; adding <kbd>Ctrl</kbd> copies to the clipboard—see [Keyboard Shortcuts](/desktop/shortcuts/#screenshots)).

You can also trigger captures from the CLI or scripts:

```sh
knave dispatch screenshot region clipboard
knave dispatch screenshot region save
knave dispatch screenshot output save
knave dispatch screenshot window clipboard
```

- **Targets:** `region` (interactive selection), `output` (focused monitor), `window` (focused window).
- **Destinations:** `save` writes a PNG under `Pictures/Screenshots` (respecting your configured XDG Pictures directory); `clipboard` copies the image without writing a file.

Customize or override any screenshot shortcut in **Knave Settings → Shortcuts**.

## Configuration & session commands

| Command | What it does |
| --- | --- |
| `knave config path` | Print the active configuration file path (`KNAVE_CONFIG` or `~/.config/knave/config.toml`) |
| `knave config init` | Create a starter configuration file if one does not exist |
| `knave config check` | Parse and validate `config.toml` without modifying it |
| `knave config print` | Print the saved configuration file |
| `knave reload` | Apply live compositor, shell, wallpaper, and theme changes |
| `knave session start` | Start a Knave desktop session |
| `knave session check` | Validate configuration and report resolved backend |

## Inspection commands

| Command | What it returns |
| --- | --- |
| `knave status` | Session and compositor health status |
| `knave snapshot` | Full compositor state JSON (outputs, workspaces, windows, Overview) |
| `knave outputs` | Connected outputs, scale, and geometry |
| `knave workspaces` | Workspace list and active/occupied state |
| `knave windows` | Window IDs, `app_id`, titles, PIDs, and logical geometry |
| `knave devices` | Detected libinput devices, capabilities, and matched rule index |
| `knave active-window` | Currently focused window, if any |
| `knave active-workspace` | Currently active workspace |

## Common `knave dispatch` actions

| Action | Description |
| --- | --- |
| `knave dispatch toggle-overview` | Open or close Overview |
| `knave dispatch toggle-floating` | Toggle focused window between tiled and floating |
| `knave dispatch maximize` / `unmaximize` / `toggle-maximize` | Control focused window maximization |
| `knave dispatch minimize` / `restore-minimized` | Minimize focused window or restore latest minimized |
| `knave dispatch focus-window <id>` / `restore-window <id>` | Focus or restore a specific window ID |
| `knave dispatch workspace <1-10>` / `move-to-workspace <1-10>` | Switch workspace or move focused window |
| `knave dispatch next-workspace` / `previous-workspace` / `last-workspace` | Relative workspace navigation |
| `knave dispatch resize-master <delta>` / `reset-master` | Adjust (-80..-1 or 1..80) or reset master split |
| `knave dispatch move-window` / `resize-window` | Start interactive pointer move or resize |
| `knave dispatch exec <program> [args...]` | Launch a program inside the Knave session |
| `knave dispatch lock` / `quit` | Lock the screen or ask the compositor to shut down |

For full IPC bounds and automation details, see the [CLI reference](https://github.com/knave-de/knave/blob/master/docs/architecture/cli.md) in the `knave` repository.
