---
title: Status bar
---

Add status bar overrides to your [selected theme](/desktop/styling/getting-started/).

## Workspaces

| Selector | What it targets |
| --- | --- |
| `.statusbar__workspace-island` | The workspace switcher group. |
| `.statusbar__workspace-action` | A workspace button. |
| `.statusbar__workspace-label` | Workspace number text. |
| `.statusbar__workspace-label--active` | Active workspace label. |
| `.statusbar__workspace-label--occupied` | Occupied workspace label. |

Active and occupied are independent: a label can carry both classes. Workspace buttons also use the toolkit's primary, secondary, or ghost variant.

```css
.statusbar__workspace-label--active {
    color: #60cbed;
    font-weight: 700;
}
```

## Focused window, clock, and tray applets

| Selector | What it targets |
| --- | --- |
| `.statusbar__focus-island` | Focused window group. |
| `.statusbar__focused-title` | Focused window title. |
| `.statusbar__focused-icon` | Focused application icon. |
| `.statusbar__clock` | Clock label. |
| `.statusbar__applet-island` | System tray group. |
| `.statusbar__applet-action` | Tray applet action button. |
| `.statusbar__applet-icon` | Tray applet icon. |
| `.statusbar__applet-label` | Tray applet label. |
| `.statusbar__applet-attention` | Tray applet attention indicator. |

## Notifications and system modules

| Selector | What it targets |
| --- | --- |
| `.statusbar__notification-island` | Notification group. |
| `.statusbar__notifications-action` | Notification Center button. |
| `.statusbar__notification-icon` | Notification icon. |
| `.statusbar__unread-badge` | Unread count badge background. |
| `.statusbar__unread-count` | Unread count text. |
| `.statusbar__dnd-marker` | Do Not Disturb marker. |
| `.statusbar__notification-state` | Notification state text. |
| `.statusbar__system-island` | Combined System Quick Settings group. |
| `.statusbar__system-item` | Individual indicator inside the System island. |
| `.statusbar__quick-settings-action` | Quick Settings action target. |
| `.statusbar__network-icon` | Network indicator icon. |
| `.statusbar__volume-icon` | Volume indicator icon. |
| `.statusbar__battery-label` | Battery module text. |
| `.statusbar__bluetooth-label` | Bluetooth module text. |
| `.statusbar__microphone-label` | Microphone module text. |
| `.statusbar__brightness-label` | Brightness module text. |
| `.statusbar__power-label` | Power module label. |

## Root and launcher

| Selector | What it targets |
| --- | --- |
| `.statusbar`, `#statusbar` | Bar root panel. |
| `.statusbar__overview-island` | Launcher / Overview group. |
| `.statusbar__overview-action` | Overview action button. |
| `.statusbar__brand` | Knave logo image. |
| `.statusbar__action` | Fallback action class. |
| `.statusbar__content` | Fallback content class. |

The bar assigns each base name as both a class and a style ID; multiple buttons (such as workspaces or applets) share the same base name. Bar module ordering and visibility live in [Appearance, Display & Status Bar](/desktop/configuration/appearance/#status-bar).

[Source: status bar composition](https://github.com/knave-de/knave/blob/master/crates/knave-shell-ui/src/status_bar.rs)
