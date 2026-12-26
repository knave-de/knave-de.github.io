---
title: Getting Started
---

Knave is in active development. Install the desktop and its companion apps with the installer below, or explore the standalone Knave UI toolkit on your existing Linux desktop.

## Install the desktop

Knave requires Linux with systemd. On supported Arch, Fedora 45, and Debian 13 systems, run:

```sh
curl -fsSL https://knave-de.github.io/install.sh | bash
```

The installer offers stable and nightly releases, installs dependencies, and registers the Knave session system-wide. Select **Knave** in your display manager after installation. For a user-local installation, pass `--user`:

```sh
curl -fsSL https://knave-de.github.io/install.sh | bash -s -- --user
```

Run the same command with `--help` to see all options, including `--stable`, `--nightly`, and `--dry-run`. `--nightly` always installs the newest published release: the nightly build when it is newer than stable, and the stable release otherwise. The release set includes [Settings](/apps/settings/), [Notes](/apps/notes/), and [Files](/apps/files/). Installed systems check for updates automatically and can also check or update manually with `knave update --check` and `knave update`.

## First session essentials

Once logged into a Knave session (`knave session start` on TTY or via your display manager):

1. Press <kbd>Super</kbd> to open **Overview**, search for installed apps, or inspect workspaces.
2. Press <kbd>Super</kbd>+<kbd>Return</kbd> to launch a terminal (`kitty` by default).
3. Open **Knave Settings** from the Overview launcher to configure theme, wallpaper, status bar, shortcuts, and startup apps.
4. If editing `~/.config/knave/config.toml` manually, run `knave config check` and `knave reload`.

Continue with [Windows & Tiling](/desktop/windows/), [Overview & Launcher](/desktop/overview/), and the [Keyboard Shortcuts](/desktop/shortcuts/) cheat sheet. For contributor and harness testing workflows, see [desktop testing](https://github.com/knave-de/knave/blob/master/docs/desktop-testing.md).

## Explore Knave UI

Knave UI (`0.0.4`) runs independently of the Knave desktop on any Wayland or X11 session. Run the widget gallery from a checkout of [Knave UI](https://github.com/knave-de/knave-ui):

```sh
git clone https://github.com/knave-de/knave-ui.git
cd knave-ui
cargo run -p knave-app --example widget-gallery --locked
```

Continue with the [Knave UI overview](/ui/overview/) and [CSS reference](/css/selectors/).
