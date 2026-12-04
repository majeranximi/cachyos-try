# Try CachyOS KDE Plasma in the browser

**Launch:** https://majeranximi.github.io/cachyos-try/

A real CachyOS + KDE Plasma virtual machine that runs in a GitHub Codespace (QEMU with KVM) and is shown in the browser through noVNC.

- No passwords: it logs in automatically, and `sudo` and the package installer work without one.
- Pick the language on the launch page (English by default). It reaches the VM through QEMU `fw_cfg`.
- The VM runs with `-snapshot`, so installed packages and changes are wiped about 2 minutes after the desktop tab is closed, when the VM restarts clean.

Layout: `vm/install.sh` installs CachyOS with pacstrap into a disk image. `.github/workflows/vm.yml` builds it weekly, boot-tests it and ships it in the Codespace image `ghcr.io/majeranximi/cachyos-try`. `vm/run.sh` runs the VM inside the Codespace, `.devcontainer/` holds one config per language, and `index.html` is the launch page.

Why a VM and not a container: KWin 6.8 needs a DRM device and there is no X11 session anymore, so Plasma cannot start in a GPU-less container.
