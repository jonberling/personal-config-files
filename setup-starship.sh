#!/usr/bin/env bash
# Install nerd fonts and starship prompt

set -e

# Make non-matching globs (e.g. *.zip) expand to nothing instead of the literal pattern
shopt -s nullglob

tmp_dir=$(mktemp -d)
pushd "$tmp_dir" > /dev/null

# $1: font name as it appears in nerd-fonts releases (e.g. "JetBrainsMono")
# $2: fc-list search string to detect if already installed (e.g. "JetBrainsMono")
install_nerd_font() {
    local name="$1"
    local fc_pattern="$2"
    if ! fc-list | grep "$fc_pattern" >/dev/null; then
        echo "Installing $name..."
        curl --location --silent "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/${name}.zip" -o "${name}.zip"
    else
        echo "$name is already installed, skipping."
    fi
}

# Install popular nerd fonts
install_nerd_font Hack           "Hack Nerd"
install_nerd_font JetBrainsMono  "JetBrainsMono"
install_nerd_font FiraCode       "FiraCode"
install_nerd_font Meslo          "Meslo"

for zip in *.zip; do
    unzip -q "$zip" -d "${zip%.zip}"
    sudo cp "${zip%.zip}"/*.ttf /usr/local/share/fonts/ 2>/dev/null || true
    rm "$zip"
done

sudo fc-cache -f  # Update font cache

popd > /dev/null
rm -r "$tmp_dir"

# Set up the default terminal font (GNOME Terminal on <= 25.04, Ptyxis on >= 25.10)
FONT='Hack Nerd Font'

has_schema() {
    gsettings list-schemas 2>/dev/null | grep -qx "$1"
}

# Only switch fonts if the font is installed, otherwise the terminal falls back to a non-monospaced font
if [[ -n "$(fc-list "$FONT" family)" ]]; then
    if has_schema org.gnome.Ptyxis; then
        echo "Configuring Ptyxis font..."
        gsettings set org.gnome.Ptyxis use-system-font false
        gsettings set org.gnome.Ptyxis font-name "$FONT 11"
    fi

    if has_schema org.gnome.Terminal.ProfilesList; then
        echo "Configuring GNOME Terminal font..."
        PROFILE_ID=$(gsettings get org.gnome.Terminal.ProfilesList default | tr -d "'")
        PROFILE_PATH="org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$PROFILE_ID/"
        gsettings set "$PROFILE_PATH" use-system-font false
        gsettings set "$PROFILE_PATH" font "$FONT 12"
    fi
else
    echo "Warning: $FONT was not found, leaving the terminal font unchanged." >&2
fi

# Install starship
echo "Installing starship prompt..."
curl -sS https://starship.rs/install.sh | sh -s -- -y > /dev/null

# Add starship init to ~/.bashrc so it takes effect on login
bashrc="$HOME/.bashrc"
init_line='eval "$(starship init bash)"'

touch "$bashrc"

if ! grep -qF "$init_line" "$bashrc"; then
    # Ensure the file ends with a newline before adding the blank line
    [[ -s "$bashrc" && $(tail -c1 "$bashrc") != "" ]] && printf '\n' >> "$bashrc"
    printf '\n%s\n' "$init_line" >> "$bashrc"
fi

eval "$(starship init bash)"

echo
echo "Optionally copy config-files/starship.toml to ~/.config/starship.toml."
echo "  cp config-files/starship.toml ~/.config/starship.toml"
echo "  source ~/.bashrc"
echo
echo "If the terminal font looks wrong, close all terminal windows and reopen them, or log out and back in."
echo
echo "Starship installation complete."
