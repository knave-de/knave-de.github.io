---
title: Getting Started
---

Knave UI applications run on any Wayland or X11 desktop; a Knave session is not required. Install Rust 1.88+ and the window/GPU dependencies for your system.

Run the widget gallery from a checkout of [Knave UI](https://github.com/knave-de/knave-ui) to explore widgets and interaction states:

```sh
git clone https://github.com/knave-de/knave-ui.git
cd knave-ui
cargo run -p knave-app --example widget-gallery --locked
```

Its source in `crates/knave-app/examples/widget-gallery.rs` serves as a reference for constructors and action handling.

## Create a small application

Create a Rust binary project with `cargo new counter`, then add the published crates from [crates.io](https://crates.io/crates/knave-app) to `Cargo.toml` (API docs on [`docs.rs/knave-app`](https://docs.rs/knave-app) and [`docs.rs/knave-ui`](https://docs.rs/knave-ui)):

```toml
[dependencies]
knave-app = "0.0.4"
knave-ui = "0.0.4"
```

Replace `src/main.rs` with:

```rust
use knave_app::{AppContext, AppResult, Application};
use knave_ui::toolkit::{Action, Element, ElementId, Scene, Widget};

struct Counter {
    scene: Scene,
    count: u32,
}

impl Application for Counter {
    fn scene(&mut self) -> &mut Scene {
        &mut self.scene
    }

    fn action(&mut self, action: Action, _ctx: &mut AppContext<'_>) -> AppResult {
        if action == Action::Activated(ElementId(3)) {
            self.count += 1;
            self.scene
                .set_text(ElementId(2), format!("Count: {}", self.count))?;
        }
        Ok(())
    }
}

fn main() -> AppResult {
    let root = Element::new(1, Widget::Panel).children(vec![
        Element::new(2, Widget::Text("Count: 0".into())),
        Element::new(3, Widget::Button("Add one".into())),
    ]);
    let app = Counter {
        scene: Scene::new(root)?,
        count: 0,
    };
    knave_app::run("Counter", [400.0, 240.0], app)
}
```

Run `cargo run` from the project directory. Continue with the [application model](/ui/application-model/) and [elements and state](/ui/elements-state/).
