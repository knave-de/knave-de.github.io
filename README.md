# Knave Documentation

The centralized documentation site uses Astro Starlight. Install dependencies with `npm ci`, run `npm run dev` locally, and run `npm run build` to validate the production build. GitHub Actions builds pull requests and deploys pushes to `master` to GitHub Pages; the repository's Pages source must be set to GitHub Actions.

Documentation describes development in progress. Verify public interfaces against the relevant source repositories before publishing changes.

## Installer

`public/install.sh` is served as `https://knave-de.github.io/install.sh`. It installs one release set named by `public/releases/<version>.toml` (`public/releases/stable` holds the current version): it downloads each component's tarball from its GitHub release, verifies checksums and each tarball's `BUILDINFO`, refuses sets whose components were built against different `knave` tags, then runs each tarball's `install.sh`. Run `bash scripts/test-install.sh` for the offline tests.
