---
title: Notifications
---

Use these classes in your [theme file](/desktop/styling/getting-started/) to target banners and the Notification Center.

## Panel and cards

| Selector | What it targets |
| --- | --- |
| `.notifications-root` | Full surface root (keep transparent). |
| `.notifications-panel` | Visible Notification Center panel. |
| `.notifications-structure` | Structural layout containers. |
| `.notifications-heading` | Panel header row. |
| `.notifications-title` | Notification Center heading text. |
| `.notifications-recent` | Recent notifications header/section. |
| `.notifications-list` | Scrollable card list container. |
| `.notifications-card` | Individual notification card. |
| `.notifications-unread` | Unread card (added to `.notifications-card`). |
| `.notifications-critical` | Critical card (added to `.notifications-card`). |
| `.notifications-summary` | Notification summary text. |
| `.notifications-body` | Notification body text. |
| `.notifications-metadata` | App name and timestamp metadata. |
| `.notifications-progress` | Progress indicator inside a card. |
| `.notifications-text`, `.notifications-muted` | Primary and secondary notification text. |
| `.notifications-footer` | History pagination footer. |

## Controls and states

| Selector | What it targets |
| --- | --- |
| `.notifications-dnd` | Do Not Disturb card container. |
| `.notifications-dnd-title`, `.notifications-dnd-subtitle` | Do Not Disturb label and subtitle. |
| `.notifications-toggle` | Do Not Disturb toggle switch. |
| `.notifications-button`, `.notifications-text-button` | Action and text buttons. |
| `.notifications-close` | Card or panel close button. |
| `.notifications-keyboard-focus` | Close button when keyboard focus is active. |
| `.notifications-page-button`, `.notifications-page-label` | History pagination button and page indicator. |

```css
.notifications-unread { background-color: #1c3944; }
.notifications-critical { border: 1px solid #f27e84; }
```

[Source: notification composition](https://github.com/knave-de/knave/blob/master/crates/knave-shell/src/notifications/view.rs)
