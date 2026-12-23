---
title: What is Knave?
---

Knave is a Wayland desktop environment for Linux built around automatic window tiling and a visual Overview. New windows arrange themselves without manual resizing, while Overview lets you inspect workspaces, control windows directly, launch apps, and drag windows between workspaces.

![Notes and Knave Settings tiled side by side on the Knave desktop](../../../assets/screenshots/desktop-tiling.png)

## What is included

- **Knave Desktop ([knave](https://github.com/knave-de/knave)):** Single executable providing the Wayland compositor, session supervisor, status bar, Overview, Quick Settings, notifications, wallpaper, and `knave` CLI.
- **Portal backend ([xdg-desktop-portal-knave](https://github.com/knave-de/xdg-desktop-portal-knave)):** Screen, window, and workspace sharing, screenshots, global shortcuts, background permissions, and desktop theme preferences.
- **Companion apps:** [Knave Settings](/apps/settings/) for visual desktop configuration, [Notes](/apps/notes/) for an autosaving note library and tabbed editor, and [Files](/apps/files/) for browsing files and portal dialogs.
- **Knave UI ([knave-ui](https://github.com/knave-de/knave-ui)):** Standalone Rust UI toolkit (`0.0.4`), `wgpu` renderer, and shared CSS engine usable on any Wayland or X11 desktop.

## Where to go next

- [Getting Started](/introduction/getting-started/) — install Knave and run your first session.
- [Windows & Tiling](/desktop/windows/) — learn the layout, focus, and resize controls.
- [Configuration](/desktop/configuration/) — customize Knave with Settings or `config.toml`.
- [Knave UI](/ui/overview/) — build standalone Rust applications with the toolkit.
