---
title: Cascade and inheritance
---

Styles apply in five ordered layers, from lowest to highest priority:

1. Scheme defaults.
2. Shell or component styles.
3. Selected named theme (`light.css` or `dark.css`).
4. High-contrast or monochrome policy.
5. Application overrides.

A later layer always beats an earlier layer even with a less specific selector. Within one layer, specificity and source order apply. Custom properties and text styling inherit; `opacity` applies as an isolated composited group effect rather than an inherited computed property (menus inherit their owner's cumulative opacity, while tooltips render outside the owner's opacity group).

Because policy tokens live in layer 4, explicit per-widget colors in named themes or application CSS must respect accessibility preferences if overriding policy tokens directly.
