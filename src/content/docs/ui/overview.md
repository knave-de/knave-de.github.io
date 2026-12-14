---
title: Introduction to Knave UI
---

Knave UI is a reusable Rust UI toolkit (`0.0.2`, Rust 1.88+ / Edition 2024). Its logical geometry, styles, display lists, and retained scene toolkit have no GPU or desktop-service dependency. **Knave Renderer** (`knave-renderer`) paints display lists with `wgpu`, **Knave App** (`knave-app`) hosts standalone Linux, Wayland, X11, and cross-platform `wgpu` windows, and [Knave Desktop](https://github.com/knave-de/knave) consumes `knave-ui` and `knave-renderer` directly for desktop surfaces.

![Knave UI widget gallery](../../../assets/screenshots/widget-gallery.png)

## Crates & API reference

| Crate | Crates.io | API Reference | Role |
| --- | --- | --- | --- |
| `knave-ui` | [`knave-ui` `0.0.2`](https://crates.io/crates/knave-ui) | [`docs.rs/knave-ui`](https://docs.rs/knave-ui) | Renderer-independent geometry, `DisplayList`, retained `Scene` toolkit, CSS engine, bundled fonts, and Tabler/SVG icons. |
| `knave-renderer` | [`knave-renderer` `0.0.2`](https://crates.io/crates/knave-renderer) | [`docs.rs/knave-renderer`](https://docs.rs/knave-renderer) | `wgpu` 2D painter (`WgpuPainter`), SDF shapes, group opacity, Wayland display-first EGL startup, and Cosmic Text / Glyphon text rendering. |
| `knave-app` | [`knave-app` `0.0.2`](https://crates.io/crates/knave-app) | [`docs.rs/knave-app`](https://docs.rs/knave-app) | Standalone `winit` + `wgpu` window host with clipboard, IME, live portal/file theme updates, file drops, and `WakeHandle`s. |

## Highlights

- **Bundled fonts:** Ships `Poppins` (`sans-serif`), `Noto Serif` (`serif`), and `JetBrains Mono` (`monospace`), loaded automatically by `knave-renderer`.
- **Icons & SVG:** Includes 19 curated themed Tabler icons (`TablerIcon::named`), plus `UiImage::from_svg` and `UiImage::from_rgba`.
- **Software rendering fallback:** Supports CPU software adapters (Mesa `lavapipe` / `llvmpipe`) when hardware GPU adapters are unavailable.

Run the interactive widget gallery from a checkout of [Knave UI](https://github.com/knave-de/knave-ui):

```sh
cargo run -p knave-app --example widget-gallery --locked
```

Continue with [Getting Started](/ui/getting-started/), [Application Model](/ui/application-model/), [Widgets](/ui/widgets/), [Examples](/ui/examples/), and the [CSS reference](/css/selectors/).
