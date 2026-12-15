---
title: Shell Styling
---

Knave Shell assigns surface classes so custom themes can style desktop components. These classes target shell surfaces; the [CSS reference](/css/overview/) covers the underlying selector and property rules.

## 1. Select a theme

Open **Knave Settings → Appearance**, enter a **Custom theme name**, and pick **Mode** (`Dark` or `Light`), or edit `[appearance.theme]` in `~/.config/knave/config.toml`:

```toml
[appearance.theme]
theme = "custom"
mode = "dark"
```

Run `knave config check` after manual edits. `mode = "system"` currently resolves to dark for Knave Shell, Knave apps, and portal apps, which all follow the selected theme, mode, and contrast.

## 2. Create the stylesheet

For the example above, create `~/.local/share/knave/themes/custom/dark.css` (or `$XDG_DATA_HOME/knave/themes/custom/dark.css`, and `light.css` for light mode).

```css
.statusbar__workspace-label--active {
    color: #60cbed;
}
```

Knave Shell watches the selected theme file and configuration for live updates. Invalid replacements leave the previous valid stylesheet active; missing theme files fall back to the built-in defaults.

## 3. Find the element

CSS customizes paint and supported dimensions while Rust compositions and the compositor control overall geometry. Generic widget selectors and painted parts live in the [CSS reference](/css/selectors/).

- [Shared shell classes](/desktop/styling/shared/)
- [Status bar](/desktop/styling/status-bar/)
- [Overview and search](/desktop/styling/overview/)
- [Notifications](/desktop/styling/notifications/)
- [Quick Settings](/desktop/styling/quick-settings/)
- [Dialogs](/desktop/styling/dialogs/)
