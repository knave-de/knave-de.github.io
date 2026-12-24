import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

export default defineConfig({
  site: 'https://knave-de.github.io',
  integrations: [
    starlight({
      title: 'Knave',
      description: 'Knave DE is an independent, tiling-first Wayland desktop environment for Linux, written in Rust. Explore the desktop, companion apps, and Knave UI toolkit.',
      head: [
        { tag: 'meta', attrs: { property: 'og:site_name', content: 'Knave Desktop Environment' } },
      ],
      logo: {
        light: './src/assets/knave-logo-light.svg',
        dark: './src/assets/knave-logo-dark.svg',
      },
      favicon: '/favicon.png',
      components: {
        Hero: './src/components/Landing.astro',
      },
      customCss: ['./src/styles/custom.css'],
      social: [{ icon: 'github', label: 'GitHub', href: 'https://github.com/knave-de' }],
      sidebar: [
        {
          label: 'Start Here',
          items: [
            { label: 'What is Knave?', slug: 'introduction/overview' },
            { label: 'Getting Started', slug: 'introduction/getting-started' },
          ],
        },
        {
          label: 'Using Knave',
          items: [
            { label: 'Windows & Tiling', slug: 'desktop/windows' },
            { label: 'Workspaces & Gestures', slug: 'desktop/workspaces' },
            { label: 'Overview & Launcher', slug: 'desktop/overview' },
            { label: 'Status Bar & Quick Settings', slug: 'desktop/shell' },
            { label: 'Notifications & Screen Lock', slug: 'desktop/notifications-lock' },
            { label: 'Screenshots & CLI', slug: 'desktop/cli' },
            { label: 'Keyboard Shortcuts', slug: 'desktop/shortcuts' },
          ],
        },
        {
          label: 'Configuration',
          items: [
            { label: 'Overview', slug: 'desktop/configuration' },
            { label: 'Appearance, Display & Status Bar', slug: 'desktop/configuration/appearance' },
            { label: 'Windows, Workspaces & Rules', slug: 'desktop/configuration/windows' },
            { label: 'Input, Keyboard, Shortcuts & Gestures', slug: 'desktop/configuration/input' },
            { label: 'System, Notifications & Session', slug: 'desktop/configuration/session' },
            {
              label: 'Shell Styling',
              collapsed: true,
              items: [
                { label: 'Getting Started', slug: 'desktop/styling/getting-started' },
                { label: 'Shared Classes', slug: 'desktop/styling/shared' },
                { label: 'Status Bar', slug: 'desktop/styling/status-bar' },
                { label: 'Overview & Search', slug: 'desktop/styling/overview' },
                { label: 'Notifications', slug: 'desktop/styling/notifications' },
                { label: 'Quick Settings', slug: 'desktop/styling/quick-settings' },
                { label: 'Dialogs', slug: 'desktop/styling/dialogs' },
              ],
            },
          ],
        },
        {
          label: 'Apps',
          items: [
            { label: 'Knave Settings', slug: 'apps/settings' },
            { label: 'Notes', slug: 'apps/notes' },
            { label: 'Files', slug: 'apps/files' },
          ],
        },
        {
          label: 'Knave UI',
          items: [
            { label: 'Overview', slug: 'ui/overview' },
            { label: 'Getting Started', slug: 'ui/getting-started' },
            { label: 'Application Model', slug: 'ui/application-model' },
            { label: 'Elements & State', slug: 'ui/elements-state' },
            { label: 'Layout', slug: 'ui/layout' },
            { label: 'Styling', slug: 'ui/styling' },
            {
              label: 'Widgets',
              collapsed: true,
              items: [
                { label: 'Overview', slug: 'ui/widgets' },
                { label: 'Typography & Display', slug: 'ui/widgets/typography' },
                { label: 'Buttons & Actions', slug: 'ui/widgets/buttons' },
                { label: 'Inputs & Forms', slug: 'ui/widgets/inputs' },
                { label: 'Selection', slug: 'ui/widgets/selection' },
                { label: 'Navigation', slug: 'ui/widgets/navigation' },
                { label: 'Collections', slug: 'ui/widgets/collections' },
                { label: 'Feedback & Overlays', slug: 'ui/widgets/feedback' },
              ],
            },
            { label: 'Examples', slug: 'ui/examples' },
          ],
        },
        {
          label: 'CSS Reference',
          items: [
            { label: 'Overview', slug: 'css/overview' },
            { label: 'Selectors', slug: 'css/selectors' },
            { label: 'Pseudo-classes & States', slug: 'css/states' },
            { label: 'Properties & Values', slug: 'css/properties' },
            { label: 'Theme Variables', slug: 'css/variables' },
            { label: 'Cascade & Inheritance', slug: 'css/cascade' },
            { label: 'Limitations', slug: 'css/limitations' },
          ],
        },
      ],
    }),
  ],
});
