---
title: Getting Started
---

Knave is in active development. You can install a release with one command, build the desktop from source, or explore the standalone **Knave UI** toolkit on your existing Linux desktop.

## Install with the release installer

On Arch, Fedora and Debian (and derivatives) on x86_64 with systemd, one command installs the latest Knave release:

```sh
curl -fsSL https://knave-de.github.io/install.sh | bash
```

By default it installs system-wide and asks for `sudo` when needed. Useful options:

- `--stable` or `--nightly` picks the channel. Without either, the installer asks and suggests whichever was published more recently (nightlies are every component's latest `master`, built together).
- `--user` installs into `~/.local` without root.
- `--dry-run` downloads and verifies everything and prints what would be installed, without changing the system.
- `--uninstall` removes the release this script installed (add `--user` for a `--user` install).
- `--yes` skips the questions (taking the suggested channel) and the confirmation before installing packages and enabling services; it is required when no terminal is available to ask on.

Pass options after `bash -s --`, for example `curl -fsSL https://knave-de.github.io/install.sh | bash -s -- --user`. Run it with `--help` to see every option.

## Build from source

Prefer to build it yourself? Clone the desktop repository and the portal backend, then build and install both. Requires Git, Rust and Cargo, Python 3, Swaylock (for screen locking), and the Wayland/build dependencies on your system.

```sh
git clone https://github.com/knave-de/knave.git
git clone https://github.com/knave-de/xdg-desktop-portal-knave.git

(cd knave && ./scripts/install.sh --system)
(cd xdg-desktop-portal-knave && ./scripts/install.py --user)
```

- `--user` installs `knave` into `~/.local/bin` and theme wallpapers into `~/.local/share/knave/themes/knave/wallpapers`.
- `--system` installs to `/usr/local`, registers `/usr/share/wayland-sessions/knave.desktop` so display managers offer **Knave** as a login session, and requests `sudo` when needed.
- `--prefix /path` targets a custom installation prefix (`--user` and `--prefix` leave the display-manager entry unregistered).

### Install companion apps

Install [Knave Settings](/apps/settings/) and [Notes](/apps/notes/) alongside the desktop:

```sh
git clone https://github.com/knave-de/knave-settings.git
git clone https://github.com/knave-de/knave-notepad.git

(cd knave-settings && ./scripts/install.sh --user)
(cd knave-notepad && ./scripts/install.sh --user)
```

Use `--system` instead of `--user` for system-wide installation under `/usr/local`.

## First session essentials

Once logged into a Knave session (`knave session start` on TTY or via your display manager):

1. Press <kbd>Super</kbd> to open **Overview**, search for installed apps, or inspect workspaces.
2. Press <kbd>Super</kbd>+<kbd>Return</kbd> to launch a terminal (`kitty` by default).
3. Open **Knave Settings** from the Overview launcher to configure theme, wallpaper, status bar, shortcuts, and startup apps.
4. If editing `~/.config/knave/config.toml` manually, run `knave config check` and `knave reload`.

Continue with [Windows & Tiling](/desktop/windows/), [Overview & Launcher](/desktop/overview/), and the [Keyboard Shortcuts](/desktop/shortcuts/) cheat sheet. For contributor and harness testing workflows, see [desktop testing](https://github.com/knave-de/knave/blob/master/docs/desktop-testing.md).

## Explore Knave UI

Knave UI (`0.0.3`) runs independently of the Knave desktop on any Wayland or X11 session. Run the widget gallery from a checkout of [Knave UI](https://github.com/knave-de/knave-ui):

```sh
git clone https://github.com/knave-de/knave-ui.git
cd knave-ui
cargo run -p knave-app --example widget-gallery --locked
```

Continue with the [Knave UI overview](/ui/overview/) and [CSS reference](/css/selectors/).
