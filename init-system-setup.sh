#!/usr/bin/env bash
# Initial system setup script for Ubuntu desktop systems

export DEBIAN_FRONTEND=noninteractive
set -e  # Exit immediately if a command exits with a non-zero status

# Exit before changing anything if this isn't a desktop install
if ! dpkg-query -W -f='${Status}' ubuntu-desktop-minimal 2>/dev/null | grep -q "ok installed"; then
    echo "Error: no Ubuntu desktop was found (ubuntu-desktop-minimal is not installed)." >&2
    echo "This script installs desktop software and is not meant for servers. Nothing was changed." >&2
    exit 1
fi

# Update and upgrade existing packages
sudo apt update -y
sudo apt upgrade -y

echo "Starting installation of packages..."
# install common packages
sudo apt install -y \
    clang gcc g++ cmake \
    git \
    ripgrep \
    btop htop tree vim \
    wget curl rsync \
    python3 python3-pip python-is-python3 pipx \
    openssh-client openssh-server \
    nfs-common \
    util-linux-extra \
    snapd \
    bat \
    software-properties-common \
    gedit \
    fd-find ripgrep \
    unattended-upgrades \

# Install the CUDA toolkit if there is an Nvidia GPU (vendor 10de, display class 03).
# Uses lspci since nvidia-smi only works once the driver is installed.
if [[ -n "$(lspci -d 10de::03xx)" ]]; then
    sudo apt install -y nvidia-cuda-toolkit
else
    echo "No Nvidia GPU found, skipping the CUDA toolkit."
fi

# Have apt's daily job pre-download upgradeable packages so upgrades are faster.
# Uses its own file so it overrides 10periodic without editing a package-owned conffile.
echo 'APT::Periodic::Download-Upgradeable-Packages "1";' | sudo tee /etc/apt/apt.conf.d/99download-upgradeable >/dev/null

# Enable automatic daily updates. Third-party sources (PPAs, etc) still need to be upgraded manually.
# Pre-accept the prompt so dpkg-reconfigure runs without asking.
echo "unattended-upgrades unattended-upgrades/enable_auto_updates boolean true" | sudo debconf-set-selections
sudo dpkg-reconfigure -f noninteractive unattended-upgrades

# Include regular updates, not just security updates.
# Uses its own file so it adds to 50unattended-upgrades without editing a package-owned conffile.
sudo tee /etc/apt/apt.conf.d/52unattended-upgrades-local >/dev/null <<'EOF'
Unattended-Upgrade::Allowed-Origins {
	"${distro_id}:${distro_codename}-updates";
};
EOF

# fastfetch isn't in the default Ubuntu repos, so add its PPA before checking for it
sudo add-apt-repository -y ppa:zhangsongcui3371/fastfetch
sudo apt update -y

# Install fastfetch if available, otherwise fall back to neofetch
if apt-cache show fastfetch >/dev/null 2>&1; then
    sudo apt install -y fastfetch
else
    sudo apt install -y neofetch
fi

# Install uv
curl -LsSf https://astral.sh/uv/install.sh | sh

# Install Rust - uv must be installed first
if ! command -v rustup >/dev/null; then
    echo "Installing Rust..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source ~/.cargo/env
else
    echo "Rust is already installed, skipping."
fi

# Move to a temporary directory for packages that require downloading and installing
tmp_dir=$(mktemp -d)
pushd "$tmp_dir" > /dev/null

# Install mdcat
curl --location --silent https://github.com/swsnr/mdcat/releases/download/mdcat-2.7.1/mdcat-2.7.1-x86_64-unknown-linux-gnu.tar.gz -o mdcat-2.7.1-x86_64-unknown-linux-gnu.tar.gz
tar -xf mdcat-2.7.1-x86_64-unknown-linux-gnu.tar.gz
sudo chmod +x mdcat-2.7.1-x86_64-unknown-linux-gnu/mdcat
sudo cp mdcat-2.7.1-x86_64-unknown-linux-gnu/mdcat /usr/local/bin/mdcat

# We are done with the temporary directory, return to the original directory and remove it
popd > /dev/null
rm -r "$tmp_dir"

if command -v gsettings >/dev/null; then
    gnome_schemas=$(gsettings list-schemas)

    # Enable thumbnails on network shares when the corresponding schemas are installed.
    if grep -Fxq 'org.gnome.desktop.thumbnailers' <<< "$gnome_schemas"; then
        gsettings set org.gnome.desktop.thumbnailers disable-all false
    fi
    if grep -Fxq 'org.gnome.nautilus.preferences' <<< "$gnome_schemas"; then
        gsettings set org.gnome.nautilus.preferences show-image-thumbnails 'always'
        if [[ -z "${SSH_CONNECTION:-}" && ( -n "${WAYLAND_DISPLAY:-}" || -n "${DISPLAY:-}" ) ]] &&
            command -v nautilus >/dev/null; then
            nautilus -q || echo "Could not quit Nautilus. Continuing setup." >&2
        fi
    fi

    # Enable select-to-copy / middle-click paste (disabled by default starting in Ubuntu 26.04).
    if grep -Fxq 'org.gnome.desktop.interface' <<< "$gnome_schemas"; then
        gsettings set org.gnome.desktop.interface gtk-enable-primary-paste true
    fi
fi

# check if ttf-mscorefonts-installer is installed, if not install it
if ! dpkg -l | grep ttf-mscorefonts-installer >/dev/null; then
    echo -e "\nInstalling Microsoft fonts...\n"

    # Pre-accept the Microsoft fonts EULA
    echo ttf-mscorefonts-installer msttcorefonts/accepted-mscorefonts-eula select true | sudo debconf-set-selections

    # Install microsoft fonts
    sudo apt install -y ttf-mscorefonts-installer
fi

# Set up the docker group ahead of installing Docker (see download-software.md), so docker works without sudo.
# Docker's package uses the existing group. Takes effect at the next login.
if ! getent group docker >/dev/null; then
    sudo groupadd --system docker
fi
sudo usermod -aG docker "$USER"

# Ensure key home directories exist
mkdir -p $HOME/.local/bin
mkdir -p $HOME/.config
mkdir -p $HOME/.local/share
mkdir -p $HOME/.cache

# Final message
echo -e "\nSystem setup complete.\n"

mdcat download-software.md

echo -e "\nSee README.md for post-setup instructions.\n"
