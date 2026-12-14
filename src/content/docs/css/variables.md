---
title: Theme variables
---

Custom properties inherit through the element tree. Reference them with `var(--name)` or `var(--name, fallback)`:

```css
:root { --my-accent: #60cbed; }
button.primary { background-color: var(--my-accent, #60cbed); }
```

## Built-in appearance profiles & tokens

Knave UI bundles **eight appearance profiles** via `ThemePolicy::new(scheme, contrast, chroma)` (`Dark`/`Light` × `Standard`/`High` contrast × `FullColor`/`Monochrome`). High-contrast profiles meet a 7:1 primary text contrast ratio and omit shadows in favor of crisp borders.

Key palette and surface tokens exposed by the bundled themes include:

- **Core surfaces & text:** `--canvas`, `--panel-surface`, `--surface`, `--surface-raised`, `--surface-sunken`, `--surface-hover`, `--surface-pressed`, `--surface-selected`, `--text`, `--text-secondary`, `--text-disabled`, `--text-accent`
- **Accents & semantic states:** `--accent`, `--accent-hover`, `--accent-pressed`, `--on-accent`, `--danger`, `--danger-hover`, `--danger-pressed`, `--on-danger`, `--warning`, `--success`
- **Borders, controls & elevation:** `--border`, `--border-strong`, `--edge-control`, `--edge-panel`, `--nav-surface`, `--shadow-low`, `--shadow-raised`, `--shadow-floating`
- **Desktop chrome:** `--window-border-color`, `--shadow-active-window`

In Rust, `Scene::theme_color` resolves color tokens and `Scene::theme_value` resolves custom properties such as shadow declarations.

Named user themes live at `$XDG_DATA_HOME/knave/themes/<theme>/light.css` and `dark.css`. See [Appearance, Display & Status Bar](/desktop/configuration/appearance/) and [cascade](/css/cascade/).
