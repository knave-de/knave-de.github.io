---
title: Quick Settings
---

Add Quick Settings selectors to your [theme file](/desktop/styling/getting-started/) alongside generic Knave UI widget selectors.

## Panel and text

| Selector | What it targets |
| --- | --- |
| `.quick-settings-root` | Full surface root (keep transparent). |
| `.quick-settings-panel` | Visible Quick Settings panel. |
| `.quick-settings-header` | Top header bar (title, power menu, close button). |
| `.quick-settings-card` | Grouped settings card. |
| `.quick-settings-structure` | Structural panel containers. |
| `.quick-settings-title` | Panel heading text. |
| `.quick-settings-text`, `.quick-settings-muted` | Primary and secondary text. |
| `.quick-settings-value` | Displayed setting value. |
| `.quick-settings-separator` | Divider between controls. |

## Controls

| Selector | What it targets |
| --- | --- |
| `.quick-settings-tile` | Toggleable feature tile (Network, Bluetooth). |
| `.quick-settings-active` | Active state added to `.quick-settings-tile`. |
| `.quick-settings-button` | General buttons and menu controls. |
| `.quick-settings-header-button` | Header action buttons. |
| `.quick-settings-icon`, `.quick-settings-icon-control` | Icons and icon-bearing controls. |
| `.quick-settings-slider` | Volume and brightness sliders. |
| `.quick-settings-navigation` | Subpage navigation button (Night Light, Charge limit). |
| `.quick-settings-device-link` | External mixer/settings link button. |
| `.quick-settings-profile` | Power mode selector. |
| `.quick-settings-dialog`, `.quick-settings-confirm` | Confirmation dialog and confirm button. |

```css
.quick-settings-tile { border-radius: 8px; }
.quick-settings-active { background-color: #1c3944; }
.quick-settings-slider slider-thumb { background-color: #60cbed; }
```

See [painted parts](/css/selectors/#painted-parts) for properties accepted by `slider-thumb`.

[Source: Quick Settings composition](https://github.com/knave-de/knave/blob/master/crates/knave-shell/src/quick_settings/view.rs)
