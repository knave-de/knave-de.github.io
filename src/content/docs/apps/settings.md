---
title: Knave Settings
---

**Knave Settings** ([knave-settings](https://github.com/knave-de/knave-settings)) is Knave's native desktop configuration app, built with `knave-app` and `knave-ui`.

![Knave Settings showing the Appearance page](../../../assets/screenshots/settings-appearance.png)

## Open and install

Open **Knave Settings** from the Overview launcher, or run `knave-settings`.

Install from a checkout of `knave-settings`:

```sh
scripts/install.sh --user
```

Use `--system` for `/usr/local` (or set `PREFIX` for another prefix). User installs target `~/.local/bin` and `~/.local/share` (respecting `XDG_BIN_HOME` and `XDG_DATA_HOME`).

## Sections at a glance

- **Desktop:** Appearance, Display, Status bar, Windows, Workspaces, Window rules — see [Appearance, Display & Status Bar](/desktop/configuration/appearance/) and [Windows, Workspaces & Rules](/desktop/configuration/windows/).
- **Input:** Input & devices, Keyboard, Shortcuts, Gestures — see [Input, Keyboard, Shortcuts & Gestures](/desktop/configuration/input/).
- **System:** Notifications, Screen lock, Accessibility, Quick settings, Startup & dock — see [System, Notifications & Session](/desktop/configuration/session/).

## How Settings saves changes

- **Layered config, user-only writes:** Knave Settings reads the merged system and user configuration, writes only user overrides to `~/.config/knave/config.toml`, and leaves system configuration files read-only.
- **Save & reload** validates your draft, takes a brief advisory lock on `config.toml`'s parent directory, preserves existing comments, symlinks, and unrecognized keys, and applies live changes with `knave reload`. Conflicting edits made externally to the same section are rejected cleanly rather than overwritten.
- **Revert** discards unsaved draft changes back to the loaded file.
- **Interactive helpers:** Import PNG or JPEG wallpapers with a live fit preview, pick installed `.desktop` apps for startup, dock pins, or window rules, and detect libinput devices live.
