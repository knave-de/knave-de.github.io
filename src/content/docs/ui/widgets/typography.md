---
title: Typography and display
---

## Choose an element

| Element | API | Purpose |
| --- | --- | --- |
| Text | `Widget::Text` | Display text (chain `.ellipsize(true)` for grapheme-aware `…` truncation). |
| Heading | `Element::heading` | Semantic `HeadingLevel::{H1, H2, H3}` heading. |
| Subtitle and caption | `Element::subtitle`, `Element::caption` | Secondary semantic text. |
| Paragraph and spans | `Widget::Paragraph`, `Element::span` | Rich text (`Scene::set_text` updates spans individually). |
| Link | `Widget::Link` | Semantic link emitting `Action::OpenLink`. |
| Themed Tabler icon | `TablerIcon::named` / `Widget::TablerIcon` | 19 bundled Tabler icons (`IconVariant::Outline` / `Filled`) rasterized at device scale. |
| Custom icon or image | `UiImage::from_svg`, `UiImage::from_rgba` | Caller-supplied SVG (via `resvg`) or RGBA8 bitmaps in `Widget::Icon` / `Widget::Image`. |
| Badge and separator | `Element::badge`, `Widget::Separator` | Compact badge label and visual divider. |
| Snapshot | `Widget::SceneSnapshot` | Frozen captured display list (recapture after theme changes). |

## Create a heading

```rust
use knave_ui::{HeadingLevel, toolkit::*};

let title = Element::heading(10, "Settings", HeadingLevel::H1);
```

Headings match `heading`, `h1`/`h2`/`h3`, and `text` in CSS. Bundled fonts (`Poppins`, `Noto Serif`, `JetBrains Mono`) load automatically in `knave-renderer`; see [CSS selectors](/css/selectors/).
