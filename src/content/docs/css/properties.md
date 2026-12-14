---
title: Properties and values
---

These declarations are implemented by Knave UI's CSS engine. Applicability depends on whether the target is a retained element or painted part; see [selectors](/css/selectors/).

| Property | Values | Affects layout? |
| --- | --- | --- |
| `color`, `background`, `background-color` | Colors or `var(...)` tokens | No |
| `opacity` | Number `0`–`1` or `0%`–`100%` (clamped) | No |
| `box-shadow` | `none` or `offset-x offset-y blur [spread] color` | No |
| `width`, `height` | Logical px, `%`, `auto`, `fit-content` | Yes |
| `min-width`, `max-width`, `min-height`, `max-height` | Logical px (`max-*` also accepts `none`) | Yes |
| `padding`, `margin` | One to four logical pixel lengths | Yes |
| `gap` | Logical pixel length | Yes |
| `border`, `border-width`, `border-color`, per-edge shorthands/longhands | Solid border widths and colors | Width reserves space |
| `border-radius`, per-corner longhands | Logical pixel lengths | No |
| `outline`, `outline-width`, `outline-color`, `outline-offset` | Width, color, and offset (offset may be negative) | No |
| `font-family`, `font-size`, `font-style`, `font-weight`, `line-height` | Family, logical px, `normal`/`italic`/`oblique`, weight `1`–`1000` | Text metrics affect layout |
| `text-align`, `text-wrap` | `start`/`left`, `center`, `end`/`right`; `none`, `word`, `word-or-glyph` | Wrapping affects layout |
| `content` | Quoted string or `none` (`checkbox-mark` only) | No |

Colors accept `#RGB`, `#RRGGBB`, `#RRGGBBAA`, `transparent`, `white`, `black`, `accent`, `warning`, `danger`, `text`, and `background`. Declare a background when using `box-shadow` (otherwise the fill is transparent). Borders reserve layout space; outlines and box shadows paint without affecting layout. See [limitations](/css/limitations/).
