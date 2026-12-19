# Knave Documentation

The centralized documentation site uses Astro Starlight. Install dependencies with `npm ci`, run `npm run dev` locally, and run `npm run build` to validate the production build. GitHub Actions builds pull requests and deploys pushes to `master` to GitHub Pages; the repository's Pages source must be set to GitHub Actions.

Documentation describes development in progress. Verify public interfaces against the relevant source repositories before publishing changes.

## Installer

`public/install.sh` is served as `https://knave-de.github.io/install.sh`. It installs one release set named by `public/releases/<version>.toml` (`public/releases/stable` holds the current version): it downloads each component's tarball from its GitHub release, verifies checksums and each tarball's `BUILDINFO`, refuses sets whose components were built against different `knave` tags, then runs each tarball's `install.sh`. The install is system-wide by default (`--system`: `/usr/local`, with the Wayland session registered by `knave`'s own installer, using `sudo` where needed); `--user` installs into `~/.local` instead and `--uninstall --user` removes it. Run `bash scripts/test-install.sh` for the offline tests (they use fake tarballs, package managers, `sudo` and `systemctl`, never the real ones).

Knave needs systemd (`knave-session@.target` user units and logind); the installer stops early on a host where systemd is not PID 1. Before installing components, it also sets up the system around them:

- **Packages.** `dependency_table` in `public/install.sh` lists, per component and per distribution (Arch, Fedora 45, Debian 13), the *required* packages (Knave does not start or a core function breaks) and the *recommended* ones (one feature degrades), each with the feature or button that needs it. Missing packages are installed with `pacman`, `dnf` or `apt-get` through `sudo`. When a component starts using another program, library or D-Bus service, add a `dep` row there and check the name against the distribution's repository index.
- **Services.** `bluetooth`, `NetworkManager` (only when no other network manager such as systemd-networkd, iwd, connman or dhcpcd is running) and `power-profiles-daemon` are enabled with `systemctl enable --now`; PipeWire, its PulseAudio socket and WirePlumber are enabled for the invoking user. Units that are already enabled are skipped, nothing is ever disabled or stopped, and Fedora's `tuned-ppd` (or an existing `powerprofilesctl`) replaces `power-profiles-daemon`. Over ssh, where there is no user manager, the user-unit commands are printed instead.
- **Confirmation.** The plan is printed and confirmed once, on `/dev/tty` (stdin is the script under `curl | bash`). Without a terminal, pass `--yes`. Declining stops the install when required packages are missing, and only warns for recommended ones.

Options: `--system` (default), `--user`, `--no-session` (with `--user`), `--yes`, `--no-deps` (no packages or services; prints what is missing), `--no-recommended`, `--no-services`, and `--dry-run` (prints the package and service plan only). `--uninstall` never removes packages or services.
