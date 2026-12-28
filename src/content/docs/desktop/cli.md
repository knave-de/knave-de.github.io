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

- **Targets:** `region` (interactive selection), `output` (focused monitor; captures only the primary output when mirroring is enabled), `window` (focused window).
- **Destinations:** `save` writes `Screenshot_YYYY-MM-DD_HH-MM-SS.png` (local time, appending `-1`, `-2`, … on collisions) under `Pictures/Screenshots` (respecting your configured XDG Pictures directory); `clipboard` copies the image without writing a file.

Customize or override any screenshot shortcut in **Knave Settings → Shortcuts**.

## Configuration & session commands

| Command | What it does |
| --- | --- |
| `knave version` | Print the Knave package version |
| `knave config path` | Print the active configuration file path (`KNAVE_CONFIG` or `~/.config/knave/config.toml`) |
| `knave config init` | Create a starter configuration file if one does not exist |
| `knave config check` | Validate `config.toml` without modifying it (including shortcuts, theme, keyboard map, and environment file) |
| `knave config migrate` | Update configuration files from an earlier release. This also happens at every login; use `sudo` for files under `/etc/xdg` |
| `knave config print` | Print the saved configuration file |
| `knave update --check` | Print the installed and latest published release for your installed channel (`stable` or `nightly`) |
| `knave update` | Run the installer in the terminal if a newer release is available |
| `knave reload` | Apply live compositor, shell, wallpaper, and theme changes |
| `knave session start` | Start a Knave desktop session |
| `knave session check` | Run the same validation as `knave config check` and report resolved backend and executable |

## Inspection commands

| Command | What it returns |
| --- | --- |
| `knave snapshot` | Full compositor state JSON (outputs, workspaces, windows, Overview) |
| `knave workspaces` | Workspace summaries including `number`, `owner`, `output`, and active/occupied state |
| `knave windows` | Window IDs, `app_id`, titles, PIDs, and logical geometry |
| `knave devices` | Detected libinput devices, capabilities, and matched rule index |
| `knave keybinds` | Active `modkey`, effective compositor bindings (with custom/default flags), and portal-registered global shortcuts |
| `knave watch` | Stream replacement `DesktopSnapshot` objects as newline-delimited JSON |
| `knave active-window` | Currently focused window, if any |
| `knave active-workspace` | Currently active workspace |
| `knave desktop-version` | Running compositor package identity and version |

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
| `knave dispatch focus-next-monitor` / `focus-previous-monitor` | Focus the next or previous enabled monitor and move the pointer onto it |
| `knave dispatch move-to-next-monitor` / `move-to-previous-monitor` | Move the focused window to the next or previous enabled monitor and follow focus |
| `knave dispatch resize-master <delta>` | Adjust the active workspace's master size by `-80..-1` or `1..80` percentage points (positive always grows master, clamped to `10–90%`) |
| `knave dispatch set-master-position <left\|right\|top\|bottom>` | Set the active workspace's master window side |
| `knave dispatch cycle-master-position [next\|previous]` | Cycle the active workspace's master position clockwise (`next`, default) or counter-clockwise (`previous`) |
| `knave dispatch promote-master` | Swap the focused tiled window with master (or master with the first stack window when master is focused) |
| `knave dispatch reset-master` | Reset only the active workspace's master ratio to the configured default |
| `knave dispatch reset-layout` | Reset the active workspace's master ratio, master position, and custom stack weights to configured defaults |
| `knave dispatch move-window` / `resize-window` | Start interactive pointer move or resize |
| `knave dispatch exec <program> [args...]` | Launch a program inside the Knave session |
| `knave dispatch lock` / `quit` | Lock the screen or ask the compositor to shut down |

In extended multi-monitor mode, explicit `workspace` and `move-to-workspace` arguments refer to global IDs from `knave snapshot`, while workspace keybindings and relative navigation use local workspace numbers on the focused output.

For full IPC bounds and automation details, see the [CLI reference](https://github.com/knave-de/knave/blob/master/docs/architecture/cli.md) in the `knave` repository.
