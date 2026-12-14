---
title: Pseudo-classes and states
---

Pseudo-classes match an element when its interaction or control state applies:

```css
button.primary:hover { background: #585b70; }
button:disabled { opacity: 0.5; }
```

| State | Matches |
| --- | --- |
| `:hover` | Element under the pointer (painted parts use their own hit area) |
| `:focus` | Focused element |
| `:pressed`, `:active` | Pressed element (`:active` is an alias) |
| `:selected`, `:checked`, `:indeterminate` | Selection or check state |
| `:expanded`, `:invalid`, `:busy` | Expanded disclosure/tree, invalid input, or loading state |
| `:enabled`, `:disabled` | Enabled or disabled control state |
| `:dragging` | Active drag source after passing threshold |
| `:drop`, `:drop-target` | Compatible drop target under an active drag |
| `:root` | Root element |

See [selectors](/css/selectors/) for widget types and painted parts.
