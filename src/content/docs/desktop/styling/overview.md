---
title: Overview and search
---

Overview pairs shell controls with compositor-rendered workspace previews. Add these selectors to your [theme file](/desktop/styling/getting-started/).

## Search and general controls

| Selector | What it targets |
| --- | --- |
| `.overview-search` | Search text input. |
| `.overview-results` | Search results panel. |
| `.overview-control` | Overview buttons and navigation controls. |
| `.overview-muted` | Placeholder, status, and secondary text. |
| `.overview-error` | Error text in Overview. |

```css
.overview-search { border: 1px solid #60cbed; }
.overview-error { color: #f27e84; }
```

## Workspaces, window controls, and drag-and-drop

| Selector | What it targets |
| --- | --- |
| `.overview-workspace-strip` | Top workspace thumbnail strip. |
| `.overview-workspace-thumbnail` | Thumbnail container inside a workspace card. |
| `.overview-card-selected` | Currently selected workspace card. |
| `.overview-card-idle` | Non-selected workspace card. |
| `.overview-workspace-number` | Workspace index badge text. |
| `.overview-workspace-badge` | Workspace badge container. |
| `.overview-window-controls` | Hover control bar over a window preview. |
| `.overview-window-control` | Individual float, minimize, maximize, or close button. |
| `.overview-tray`, `.overview-tray-divider` | Minimized-window tray and divider on a workspace card. |
| `.overview-window-icon` | Minimized window icon in the tray. |
| `.overview-drag-source`, `.overview-drop-target` | Window drag source and workspace drop target states. |
| `.overview-drag-ghost`, `.overview-drag-ghost-ready` | Drag preview ghost container. |
| `.overview-drag-title`, `.overview-drag-hint` | Title and drop-hint text in the drag ghost. |

## Pinned dock

| Selector | What it targets |
| --- | --- |
| `.overview-dock` | Bottom dock container. |
| `.overview-dock-app` | Dock application button. |
| `.overview-dock-app-idle` | Pinned dock app with no open windows. |
| `.overview-dock-running` | Running indicator beneath an open dock app. |
| `.overview-dock-count` | Open window count badge on a dock item. |
| `.overview-dock-divider` | Divider separating pinned and running sections. |

CSS styles shell chrome around compositor previews; it does not recolor window contents or rearrange compositor preview geometry.

[Source: Overview composition](https://github.com/knave-de/knave/blob/master/crates/knave-shell/src/overview/view.rs)
