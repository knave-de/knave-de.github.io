---
title: Application model
---

Knave UI separates application state, the retained UI tree, rendering, and the window host.

## The pieces

| Crate / Layer | Responsibility |
| --- | --- |
| Your application | Owns state, implements `Application`, and handles actions. |
| [`knave-ui`](https://crates.io/crates/knave-ui) ([API](https://docs.rs/knave-ui)) | Retained `Scene`, element tree, layout, CSS engine, and input state. |
| [`knave-renderer`](https://crates.io/crates/knave-renderer) ([API](https://docs.rs/knave-renderer)) | Paints display commands with `wgpu` and shapes text with `glyphon`. |
| [`knave-app`](https://crates.io/crates/knave-app) ([API](https://docs.rs/knave-app)) | Single-window `winit` host, clipboard, IME, file drops, and live theme updates. |

## Lifecycle and `Application` hooks

Implement `knave_app::Application` (`scene()` and `action(&mut self, action, ctx)`) and pass your app to a launcher function. `AppContext<'_>` gives handlers window title control, `ctx.close()`, window state (resizable, min/max size, maximized, minimized, fullscreen, icon), clipboard access, redraw requests, and `WakeHandle` for background threads.

Optional `Application` hooks cover:

- `ready` — runs once text measurement and window context are ready before the first frame.
- `key_event` — intercepts shortcuts not consumed by the scene.
- `close_requested` — intercepts user close requests (return `false` to keep the window open).
- `wake` — handles wakeups from background threads via `WakeHandle`.
- `file_dropped` — receives file paths dropped onto the window.
- `theme_changed`, `theme_policy_changed`, `refresh_theme` — react to live theme updates.

## Hosting & theme modes

| Function | Behavior |
| --- | --- |
| `knave_app::run(title, size, app)` | Opens a window and follows desktop `org.freedesktop.portal.Settings` on Linux. |
| `knave_app::run_unthemed(title, size, app)` | Opts out of desktop theme updates and keeps the scene's initial theme. |
| `knave_app::run_with_theme_provider(title, size, app, provider)` | Resolves custom `ThemeSelection` and watches files for live reloads. |
| `knave_app::run_with_options(options, app)` | Configures `WindowOptions` (min/max sizes, `app_id`, decorations, icon, theme). |

On Wayland, `knave-renderer` tries hardware EGL on the window's own display first (avoiding probing unrelated GPUs) and falls back cleanly when explicit overrides or unsupported displays require general adapter selection.

Next: [Elements and state](/ui/elements-state/) and [Layout](/ui/layout/).
