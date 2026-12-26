---
title: Notifications & Screen Lock
---

Knave includes a built-in notification daemon and native screen locking backed by `ext-session-lock-v1` and Swaylock.

![Notification Center open showing recent notifications and Do Not Disturb toggle](../../../assets/screenshots/desktop-notifications.png)

## Notifications

- **Banners & history:** Applications send desktop notifications over D-Bus (`org.freedesktop.Notifications`). Banners appear temporarily (default `6000 ms`, up to `3` stacked) and are stored in history (default `200` items / `7` days). If another notification daemon already owns the bus at login, Knave yields to it automatically.
- **Multi-monitor placement:** Passive banners default to the `primary` output and can be routed to the `focused` output, `all` active outputs, or specific connector patterns (`outputs` with case-insensitive `*`/`?` wildcards and optional `max_banner_outputs`). If no configured output matches, or when displays are mirrored, banners fall back to the primary output. The interactive Notification Center always opens on the clicked status bar's output. See [System, Notifications & Session](/desktop/configuration/session/#notifications) for `[notifications]` options.
- **Notification Center:** Click the bell icon on the status bar to browse paginated history, click cards with a default action to activate them (including archived cards), dismiss cards, or clear notifications.
- **Do Not Disturb:** Toggle Do Not Disturb inside the Notification Center to suppress banners while keeping history. Enable **Critical in DND** in **Knave Settings → Notifications** if critical alerts should still break through.
- **Per-app policies:** Disable notifications or suppress banners for specific application IDs in **Knave Settings → Notifications**.

## Screen lock

Lock your session at any time:

- Press <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>L</kbd>.
- Open **Quick Settings → Power menu → Lock**.
- Run `knave dispatch lock`.

### How locking behaves

- Villain grants `ext-session-lock-v1` exclusively to the foreground Swaylock process, which handles PAM authentication.
- While locked, desktop input and screen capture are blocked until presentation confirms on every active output. If the locker process exits unexpectedly, the screen stays covered until a replacement locker authenticates.
- On direct TTY sessions, Knave listens for `logind` lock and sleep events (holding a delay inhibitor until lock confirms) and respects laptop lid switches when external displays are connected.
- Idle locking defaults to `600` seconds (10 minutes) and display power-off while locked defaults to `60` seconds. Adjust either or set it to `0` to disable in **Knave Settings → Screen lock**.
