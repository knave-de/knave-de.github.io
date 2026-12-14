---
title: Limitations
---

Knave UI implements a bounded CSS subset, not browser layout or general CSS animations:

- **Atomic validation:** Unknown types, unsupported selectors, unsupported declarations, or values outside the 1,000,000 logical-pixel layout limit reject the stylesheet atomically and keep the last valid styles active. Named theme files are capped at 64 KiB; missing files act as an empty layer.
- **No general CSS transitions:** Scene-owned feedback animations (spinners, indeterminate progress bars) and toast timers run natively; CSS property transitions/animations are not supported.
- **Fixed painted-part geometry:** Parts like `slider-thumb` and `scrollbar-thumb` support colors, opacity, borders, and radii (plus typography on text-bearing parts), not padding, margin, gap, outline, classes, IDs, or `*`.
- **Opacity budget:** Composited opacity groups support up to 48 nested levels within a 128 MiB offscreen target budget.
- **Inline spans & snapshots:** `Element::span` supports inline text styling without independent backgrounds, borders, dimensions, or hit targets. `SceneSnapshot` is frozen until recaptured.

See [properties and values](/css/properties/) and [selectors](/css/selectors/) for supported syntax.
