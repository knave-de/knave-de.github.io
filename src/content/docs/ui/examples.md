---
title: Examples
---

The [Knave UI](https://github.com/knave-de/knave-ui) checkout contains complete standalone applications built with [`knave-app`](https://docs.rs/knave-app):

| Example | Run from the checkout | Source | Demonstrates |
| --- | --- | --- | --- |
| Widget gallery | `cargo run -p knave-app --example widget-gallery --locked` | [`widget-gallery.rs`](https://github.com/knave-de/knave-ui/blob/master/crates/knave-app/examples/widget-gallery.rs) | Controls, layout, interaction, themes, and state. |
| Opacity demo | `cargo run -p knave-app --example opacity-demo --locked` | [`opacity-demo.rs`](https://github.com/knave-de/knave-ui/blob/master/crates/knave-app/examples/opacity-demo.rs) | Isolated CSS group opacity applied to buttons. |

Both run independently of Knave Desktop on a supported Wayland or X11 session. Start with [Getting Started](/ui/getting-started/) and use [Elements and state](/ui/elements-state/) to understand how actions connect to your application.
