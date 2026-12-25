# Personal Config Files

This repository contains scripts and configuration files to help set up a new Linux system quickly and consistently. Each script is designed to automate the installation and configuration of common tools, shell environments, and network services.

Only Ubuntu 24.04 and 26.04 (desktop and server) are supported.

## Scripts Overview

Run `init-system-setup.sh` first. The other scripts depend on packages it installs.

### `init-system-setup.sh`

Automates the initial setup of a new Linux system by installing common packages, plus Rust, `uv`, and `mdcat`. It also displays links to download additional software (Chrome, VS Code, etc) not available via apt, see `download-software.md`.

### `setup-bash.sh`

Copies `config-files/bashrc` to `~/.config/bash/bashrc` and adds a line to `~/.bashrc` that sources it, if that line isn't already there. Safe to re-run; re-run it after editing `config-files/bashrc` to install the changes.

### `setup-starship.sh`

Installs nerd fonts (Hack, JetBrainsMono, FiraCode, Meslo), configures the default GNOME Terminal font to "Hack Nerd Font 12", and installs the [starship](https://starship.rs) prompt.

### `setup-git.sh`

Installs git if not already present, then configures git global defaults (user name, email, `init.defaultBranch`, `core.editor`, `pull.rebase`, `core.excludesfile`, `fetch.prune`). By default, fetching from any remote prunes its stale remote-tracking branches. Run interactively.

### `setup-npm.sh`

Installs NVM and the latest stable version of Node.js/npm via NVM.

### `setup-ai-tools.sh`

Installs the Antigravity, Codex, and Claude Code CLIs using their official install scripts. On desktop installs, it also installs the Codex and Claude desktop apps and adds the current user to the `kvm` group (needed for Claude's Cowork; log out and back in afterwards). The desktop apps are skipped on Ubuntu Server. The Antigravity app is not installed since it's only available as a tarball.

### `setup-gaming.sh`

Configures gaming defaults, including the `ntsync` kernel module for improved Wine/Proton performance.

### `setup-search-domain.sh`

Sets the IPv4 DNS search domain on a NetworkManager connection so short hostnames resolve on the local network (e.g. with `home.arpa`, `nas` resolves as `nas.home.arpa`). Run interactively: it lists the available connections, then prompts for a connection name (e.g. "Wired connection 1") and a search domain. Replaces any existing search domains on that connection and restarts it; skips both if the domain is already set.

## `download-software.md`

Links to software not available via apt (Chrome, VS Code, etc). Displayed at the end of `init-system-setup.sh`.

## License

See `LICENSE` for details.
