#!/usr/bin/env bash
# Install AI coding tools: Antigravity, Codex, and Claude (CLI and desktop apps)

set -euo pipefail

# Antigravity CLI (installs agy to ~/.local/bin). Skip if already installed since it self-updates.
# Also checks ~/.local/bin directly in case it isn't on PATH until the next login.
if command -v agy >/dev/null || [ -x "$HOME/.local/bin/agy" ]; then
    echo "Antigravity CLI is already installed, skipping."
else
    echo "Installing Antigravity CLI..."
    curl -fsSL https://antigravity.google/cli/install.sh | bash
fi

# Codex CLI. Non-interactive so it doesn't prompt to start Codex after installing.
echo "Installing Codex CLI..."
curl -fsSL https://chatgpt.com/codex/install.sh | CODEX_NON_INTERACTIVE=1 sh

# Claude Code CLI (installs claude to ~/.local/bin)
echo "Installing Claude Code CLI..."
curl -fsSL https://claude.ai/install.sh | bash

# Only install the desktop apps if a desktop is installed (skips Ubuntu Server).
# The Antigravity app is only available as a tarball, so it's skipped.
if dpkg-query -W -f='${Status}' ubuntu-desktop-minimal 2>/dev/null | grep -q "ok installed"; then
    # Codex app (ChatGPT desktop app). Installing the .deb also adds OpenAI's apt repo for updates.
    if ! command -v chatgpt >/dev/null; then
        echo "Installing Codex app..."
        tmp_dir=$(mktemp -d)
        arch=$(dpkg --print-architecture)
        curl -fsSL "https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_${arch}.deb" -o "$tmp_dir/chatgpt_${arch}.deb"
        sudo apt install -y "$tmp_dir/chatgpt_${arch}.deb"
        rm -r "$tmp_dir"
    else
        echo "Codex app is already installed, skipping."
    fi

    # Claude desktop app, from Anthropic's apt repo
    echo "Installing Claude desktop app..."
    sudo curl -fsSLo /usr/share/keyrings/claude-desktop-archive-keyring.asc https://downloads.claude.ai/claude-desktop/key.asc
    echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/claude-desktop-archive-keyring.asc] https://downloads.claude.ai/claude-desktop/apt/stable stable main" \
        | sudo tee /etc/apt/sources.list.d/claude-desktop.list >/dev/null
    sudo apt update -y
    sudo apt install -y claude-desktop

    # Cowork in the Claude desktop app runs in a KVM virtual machine, which requires the kvm group
    if ! id -nG "$USER" | grep -qw kvm; then
        echo "Adding $USER to the kvm group (log out and back in for it to take effect)..."
        sudo usermod -aG kvm "$USER"
    else
        echo "$USER is already in the kvm group, skipping."
    fi
else
    echo "No desktop installed, skipping the Codex and Claude desktop apps."
fi

echo -e "\nAI tools setup complete."
