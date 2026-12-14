---
title: Dialogs
---

These classes target portal pickers, shortcut assignment prompts, Polkit authentication dialogs, Quick Settings confirmation dialogs, and system tray menus.

| Selector | Element or state |
| --- | --- |
| `.portal-picker` | Portal source selection surface. |
| `.portal-card` | Selectable portal source card. |
| `.portal-selected` | Currently selected portal source or shortcut row. |
| `.portal-error` | Shortcut conflict or validation error message. |
| `.quick-settings-dialog`, `.quick-settings-confirm` | Quick Settings confirmation dialog and confirm button. |
| `.polkit-dialog`, `.polkit-field` | Authentication dialog root and input field. |
| `.tray-menu-panel` | System tray context menu panel. |
| `.tray-menu-action` | System tray menu action row. |
| `.tray-menu-status` | System tray menu secondary status text. |

```css
.portal-selected { border: 1px solid #60cbed; }
```

See [theme setup](/desktop/styling/getting-started/) and the [portal composition](https://github.com/knave-de/knave/blob/master/crates/knave-shell/src/portal.rs).
