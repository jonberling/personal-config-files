# Personal Config Files

Scripts and configuration files for setting up a new Ubuntu system quickly and consistently.

Only Ubuntu Desktop 24.04 and 26.04 are supported. `init-system-setup.sh` exits without changing anything if no desktop is installed.

## Getting Started

1. Clone this repository and run the scripts from inside it:

   ```bash
   git clone https://github.com/jonberling/personal-config-files.git
   cd personal-config-files
   ```

2. Run `./init-system-setup.sh` first. The other scripts depend on packages it installs.
3. Install any software you need from [`download-software.md`](download-software.md), which lists software not available via apt (Chrome, VS Code, Docker, etc). The init script displays it when it finishes.
4. Run any of the other scripts below.
5. Log out and back in so that the `docker` group and terminal font changes take effect.

## Scripts

### Base Setup

#### `init-system-setup.sh`

- Upgrades existing packages and installs common command-line and development tools
- Installs the CUDA toolkit if an Nvidia GPU is found
- Enables automatic daily updates, including regular updates as well as security updates
- Installs fastfetch, `uv`, Rust, `mdcat`, and the Microsoft fonts
- Enables thumbnails on network shares and middle-click paste in GNOME
- Creates the `docker` group if needed and adds the current user to it, so Docker works without `sudo` once installed

### Shell and Tools

#### `setup-bash.sh`

Installs `config-files/bashrc` and sources it from `~/.bashrc`. Safe to re-run; re-run it after editing `config-files/bashrc` to install the changes.

#### `setup-starship.sh`

Installs the [starship](https://starship.rs) prompt and nerd fonts (Hack, JetBrainsMono, FiraCode, Meslo), then sets the font in Ptyxis and GNOME Terminal to Hack Nerd Font. If the terminal font looks wrong afterwards, close all terminal windows and reopen them, or log out and back in.

#### `setup-git.sh`

Interactive: prompts for your name and email if they aren't already set. Installs git if needed and sets global defaults for `init.defaultBranch`, `core.editor`, `pull.rebase`, `core.excludesfile`, and `fetch.prune`. Existing settings are left unchanged.

### Optional

#### `setup-gaming.sh`

Loads the `ntsync` kernel module for improved Wine/Proton performance, and disables USB auto-suspend to prevent controller disconnects. Both persist across reboots.

#### `setup-search-domain.sh`

Interactive: prompts for a NetworkManager connection and a DNS search domain, so short hostnames resolve on the local network (e.g. with `home.arpa`, `nas` resolves as `nas.home.arpa`). Replaces any existing IPv4 search domains on that connection and restarts it.

## Config Files

| File | Installed to | How |
| --- | --- | --- |
| `config-files/bashrc` | `~/.config/bash/bashrc` | Run `setup-bash.sh` |
| `config-files/starship.toml` | `~/.config/starship.toml` | Copy it manually (optional) |

To install the starship config:

```bash
cp config-files/starship.toml ~/.config/starship.toml
```

## License

See [`LICENSE`](LICENSE) for details.
