# Try CachyOS KDE Plasma in the browser

**Launch:** https://majeranximi.github.io/cachyos-try/

A CachyOS + KDE Plasma desktop that runs in a GitHub Codespace and is shown in the browser through noVNC.

- No passwords. `sudo` and the package installer work without one.
- Pick the language on the launch page (English by default).
- Installed packages and changes are wiped about 2 minutes after the desktop tab is closed, because a fresh container from the clean image starts each time.

Layout: `container/` holds the desktop image (built weekly by GitHub Actions to `ghcr.io/majeranximi/cachyos-try`), `.devcontainer/` holds one Codespaces config per language, and `index.html` is the launch page (GitHub Pages).
