---
title: Elements and state
---

A Knave UI scene is a tree of retained elements. Each element has a unique `ElementId` and a `Widget`, plus optional layout, styling, `.ellipsize(true)` grapheme truncation, and children.

## Create a scene

```rust
use knave_ui::toolkit::*;

let root = Element::new(1, Widget::Panel).children(vec![
    Element::new(2, Widget::Text("Ready".into())),
    Element::new(3, Widget::Button("Continue".into())),
]);
let mut scene = Scene::new(root)?;
scene.set_text(ElementId(2), "Updated")?;
```

## Handle actions

User interactions emit typed `Action` values to `Application::action`:

| Action | Trigger |
| --- | --- |
| `Activated(id)` / `OpenLink(id, url)` | Button activated or link clicked |
| `TextChanged(id, text)` / `Submitted(id, text)` | Text input changed or submitted |
| `ValidationFailed(id, message)` | Input validation failed |
| `CheckChanged(id, state)` / `Toggled(id, value)` | Checkbox or switch toggled |
| `Selected(id, item)` / `ItemActivated(id, item)` | Selection or collection item activated |
| `ValueChanged(id, v)` / `ValueCommitted(id, v)` | Numeric input or slider changed/committed |
| `ColorChanged(id, color, committed)` | Color picker updated or committed |
| `PageChanged(id, page)` / `ToastDismissed(id)` | Pagination changed or toast dismissed |
| `DragStarted(id)` / `DragMoved(id, pos)` / `DragFinished(id, pos)` | Direct draggable widget movement |
| `DragBegan { source, payload }` / `DragOver { source, target }` / `Drop { source, payload, target, position }` | Element drag-and-drop onto compatible `.drop_target()` / `.drop_target_accepting(...)` ancestors |

## Update elements

| Scene method | Purpose |
| --- | --- |
| `set_text` | Update text for an existing element (including `Element::span` in paragraphs). |
| `set_widget` | Replace an element's widget. |
| `set_enabled` / `set_visible` | Enable/disable or show/hide an element. |
| `set_layout` / `set_style` | Update layout or Rust style overrides. |

`ElementId` identifies elements for actions and mutations; CSS selectors use widget types, `.class(...)`, and `.style_id(...)`. See [Styling elements](/ui/styling/).
