---
title: Selectors
---

Knave UI uses a bounded CSS subset to style widgets and their painted parts.

## Selector syntax

Select elements by type (`button`), `.class`, or `#style-id`. Use spaces for descendants, commas for selector lists, and `*` to match retained elements. CSS block comments (`/* ... */`) are supported.

```css
button.primary:hover { background: #585b70; }
slider slider-thumb { background: var(--accent); }
```

See [pseudo-classes and states](/css/states/), [theme variables](/css/variables/), and [cascade and inheritance](/css/cascade/). To assign classes or style IDs in Rust, see [Styling elements](/ui/styling/); for Knave Shell surfaces, see [Shell Styling](/desktop/styling/getting-started/).

## Elements

Every retained widget has a type selector:

- `panel`, `text`, `paragraph`, `icon`, `image`, `scene-snapshot`, `pagination`, `color-swatch`, `collection`, `progress`, `spinner`, `toast`
- `button`, `link`, `checkbox`, `mixed-checkbox`, `toggle` (also `switch`), `slider`, `splitter`, `disclosure`, `text-input`, `combo-box`, `dropdown`, `context-menu`, `menu`, `selectable`, `draggable`, `separator`, `scroll`, `popup` (also `dialog` for modal popups)

More specific selectors match alongside the underlying type:

- `heading`, `h1`, `h2`, `h3`, `subtitle`, `caption`, `badge`, `alert`, `section`, `card`, `empty-state`, `split-button`, `breadcrumbs`, `command-palette`, `expander`, `accordion`, `split-view`, `color-picker`
- `button.primary`, `button.secondary`, `button.ghost`, `button.destructive`, `button.icon`, `button:busy`
- `password-input`, `multiline-input`, `search-input`, `numeric-input`
- `tabs`, `sidebar`, `radio-group`, `segmented-control`, `chip-group`, `list`, `icon-grid`, `tree`, `table`; group children match `tab`, `sidebar-item`, `radio`, `segment`, `chip`, `list-item`, `grid-item`
- `row`, `column`, `grid`, `overlay` for panel flows; `navigation`, `status`, and `alert` for semantic roles
- `span` for inline `Element::span` children of `Widget::Paragraph`

## Painted parts

Painted parts address internal pieces painted by a widget and can be scoped under an owner (such as `dropdown menu-surface menu-item`):

- `checkbox-indicator`, `checkbox-mark`, `switch-track`, `switch-thumb`
- `slider-track`, `slider-fill`, `slider-thumb`, `progress-track`, `progress-fill`, `spinner-dot`
- `text-selection`, `text-caret`, `text-placeholder`, `scrollbar-thumb`
- `menu-surface`, `menu-item`, `menu-separator`, `collection-item`, `table-header`, `table-cell`

Parts accept `background`/`background-color`, `color`, `opacity`, border widths/colors, and corner radii. Text-bearing parts (`checkbox-mark`, `text-placeholder`, `menu-item`, `collection-item`, `table-header`, `table-cell`) also accept typography; `checkbox-mark` accepts `content` (`"..."` or `none`). Parts have fixed geometry, no individual classes/IDs, and do not match `*`.

`canvas`, `surface`, `modal-overlay`, and `tooltip` are global auxiliary selectors (no classes, IDs, ancestors, or states). All support backgrounds; `tooltip` also supports text properties, padding, corner radii, and `box-shadow`.

Continue with [Properties and values](/css/properties/), [Pseudo-classes and states](/css/states/), [Theme variables](/css/variables/), and [Cascade and inheritance](/css/cascade/).
