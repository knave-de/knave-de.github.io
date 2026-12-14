---
title: Introduction to Knave UI
---

Knave UI is a reusable Rust UI toolkit (`0.0.1`, Rust 1.88+ / Edition 2024). Its logical geometry, styles, display lists, and retained scene toolkit have no GPU or desktop-service dependency. **Knave Renderer** (`knave-renderer`) paints display lists with `wgpu`, **Knave App** (`knave-app`) hosts standalone Linux/Wayland/X11 windows, and **Knave Shell** consumes `knave-ui` and `knave-renderer` directly for desktop surfaces.

- **Bundled fonts:** Ships `Poppins` (`sans-serif`), `Noto Serif` (`serif`), and `JetBrains Mono` (`monospace`), loaded automatically by `knave-renderer`.
- **Icons & SVG:** Includes 19 curated themed Tabler icons (`TablerIcon::named`), plus `UiImage::from_svg` and `UiImage::from_rgba`.
- **Software rendering fallback:** Supports CPU software adapters (Mesa `lavapipe` / `llvmpipe`) when hardware GPU adapters are unavailable.

Run the interactive widget gallery from a checkout of [Knave UI](https://github.com/knave-de/knave-ui):

```sh
cargo run -p knave-app --example widget-gallery --locked
```

See its [standalone application guide](https://github.com/knave-de/knave-ui/blob/master/docs/architecture/standalone-apps.md) and [widget catalog](https://github.com/knave-de/knave-ui/blob/master/docs/architecture/widget-catalog.md), or continue with [Getting Started](/ui/getting-started/) and the [CSS reference](/css/selectors/).
