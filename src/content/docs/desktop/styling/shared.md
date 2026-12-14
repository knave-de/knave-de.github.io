---
title: Shared shell classes
---

These classes are shared across shell surfaces alongside generic [Knave UI selectors](/css/selectors/).

| Selector | What it targets |
| --- | --- |
| `.knave-shell` | Root element wrapped by the shared shell styling helper. |
| `.shell-light`, `.shell-dark` | Active light or dark scheme on the root element. |
| `.shell-structure` | Structural panel in shell compositions. |
| `.shell-overlay` | Structural overlay root (such as Overview). |
| `.shell-control` | Shared interactive control elements in surfaces that assign it. |
| `.shell-text` | Shared primary text elements in surfaces that assign it. |
| `.shell-muted` | Shared secondary text in surfaces that assign it. |
| `.shell-card` | Shared card containers, including the tray menu panel. |
| `.high-contrast` | Added to Quick Settings and notification roots when high contrast is active. |
| `.keyboard-focus-visible` | Added to notification close controls when keyboard focus is visible. |

Structural roots can cover the entire output. The bundled stylesheet keeps `.shell-structure` and `.shell-overlay` transparent; prefer surface-specific panel classes (such as `.notifications-panel` or `.quick-settings-panel`) when setting backgrounds.

[Source: shell styles helper](https://github.com/knave-de/knave/blob/master/crates/knave-shell-ui/src/styles/mod.rs)
