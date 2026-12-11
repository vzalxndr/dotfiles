#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

backup_if_needed() {
    local target="$1"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        mv "$target" "$target.bak"
    fi
}

echo "=== 1. Updating Fedora and installing core packages ==="
sudo dnf upgrade -y --refresh
sudo dnf install -y --skip-unavailable   git git-lfs gh stow curl wget jq unzip tar fuse fuse-libs   zsh fzf ripgrep fd-find bat zoxide tmux   moby-engine docker-compose   jetbrains-mono-fonts-all fira-code-fonts rsms-inter-fonts   gnome-tweaks @development-tools

sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"

echo "=== 2. Adding official VS Code repository ==="
sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
sudo tee /etc/yum.repos.d/vscode.repo > /dev/null << 'REPO'
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
REPO
sudo dnf install -y code

echo "=== 3. Configuring Flathub and installing Telegram & Discord ==="
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install -y flathub org.telegram.desktop com.discordapp.Discord

echo "=== 4. Installing latest balenaEtcher from official GitHub release ==="
ETCHER_URL=$(curl -fsSL https://api.github.com/repos/balena-io/etcher/releases/latest   | jq -r '.assets[] | select(.name | test("x86_64\\.rpm$")) | .browser_download_url'   | head -n 1)
if [ -n "$ETCHER_URL" ] && [ "$ETCHER_URL" != "null" ]; then
    curl -fL "$ETCHER_URL" -o /tmp/balena-etcher.rpm
    sudo dnf install -y /tmp/balena-etcher.rpm
    rm -f /tmp/balena-etcher.rpm
fi

echo "=== 5. Installing mise, Node.js (LTS), Python, and Starship ==="
curl -fsSL https://mise.run | sh
~/.local/bin/mise use --global node@lts python@latest starship@latest

echo "=== 6. Installing official .NET SDK 8.0 and 10.0 (Microsoft) ==="
mkdir -p ~/.dotnet
curl -fsSL https://dot.net/v1/dotnet-install.sh -o /tmp/dotnet-install.sh
chmod +x /tmp/dotnet-install.sh
/tmp/dotnet-install.sh --channel 8.0 --install-dir ~/.dotnet
/tmp/dotnet-install.sh --channel 10.0 --install-dir ~/.dotnet
rm -f /tmp/dotnet-install.sh

echo "=== 7. Installing Google Antigravity CLI ==="
curl -fsSL https://antigravity.google/cli/install.sh | bash

echo "=== 8. Installing JetBrains Toolbox ==="
mkdir -p ~/.local/opt ~/.local/bin ~/.local/share/applications
if [ ! -d ~/.local/share/JetBrains/Toolbox ]; then
    TMP_TB=$(mktemp -d)
    curl -fL "https://data.services.jetbrains.com/products/download?platform=linux&code=TBA" -o "$TMP_TB/toolbox.tar.gz"
    tar -xzf "$TMP_TB/toolbox.tar.gz" -C "$TMP_TB"
    TB_BIN=$(find "$TMP_TB" -type f -name "jetbrains-toolbox" | head -n 1)
    "$TB_BIN" &
    sleep 5
    rm -rf "$TMP_TB"
fi

echo "=== 9. Installing Cursor (official AppImage) ==="
CURSOR_URL=$(curl -fsSL "https://www.cursor.com/api/download?platform=linux-x64&releaseTrack=stable" | jq -r '.downloadUrl')
curl -fL "$CURSOR_URL" -o ~/.local/opt/cursor.AppImage
chmod +x ~/.local/opt/cursor.AppImage
ln -sf ~/.local/opt/cursor.AppImage ~/.local/bin/cursor

cat << DESKTOP > ~/.local/share/applications/cursor.desktop
[Desktop Entry]
Name=Cursor
Exec=$HOME/.local/opt/cursor.AppImage --no-sandbox %F
Type=Application
Categories=Development;IDE;
StartupWMClass=Cursor
DESKTOP

echo "=== 10. Installing JetBrainsMono Nerd Font ==="
mkdir -p ~/.local/share/fonts/JetBrainsMonoNerd
NF_URL=$(curl -fsSL https://api.github.com/repos/ryanoasis/nerd-fonts/releases/latest   | jq -r '.assets[] | select(.name == "JetBrainsMono.tar.xz") | .browser_download_url')
TMP_NF=$(mktemp -d)
curl -fL "$NF_URL" -o "$TMP_NF/JetBrainsMono.tar.xz"
tar -xf "$TMP_NF/JetBrainsMono.tar.xz" -C ~/.local/share/fonts/JetBrainsMonoNerd
rm -rf "$TMP_NF"
fc-cache -f

echo "=== 11. Creating workspace directories and symlinking dotfiles via GNU Stow ==="
mkdir -p ~/dev/{work,uni,playground} ~/docs/thesis ~/bin
mkdir -p ~/.config/Code/User ~/.config/Cursor/User ~/.config/systemd/user ~/.local/bin ~/.local/share/wallpapers

for target in     ~/.bashrc     ~/.bash_profile     ~/.config/starship.toml     ~/.config/Code/User/settings.json     ~/.config/Cursor/User/settings.json     ~/.local/bin/auto-theme.sh     ~/.config/systemd/user/auto-theme.service     ~/.config/systemd/user/auto-theme.timer     ~/.local/share/wallpapers/day.png     ~/.local/share/wallpapers/night.png; do
    backup_if_needed "$target"
done

cd "$DOTFILES_DIR"
stow -R -t ~ bash starship vscode cursor scripts systemd wallpapers

echo "=== 12. Applying GNOME fonts, disabling Night Light, and enabling theme timer ==="
gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 12'
gsettings set org.gnome.desktop.interface document-font-name 'Inter 11'
gsettings set org.gnome.desktop.interface font-name 'Inter 11'
gsettings set org.gnome.settings-daemon.plugins.color night-light-enabled false

if gsettings list-schemas | grep -q '^org\.gnome\.Ptyxis$'; then
    gsettings set org.gnome.Ptyxis use-system-font true
    gsettings set org.gnome.Ptyxis interface-style 'system'
fi

systemctl --user daemon-reload
systemctl --user enable --now auto-theme.timer
~/.local/bin/auto-theme.sh

echo "Done! Reboot your machine to apply docker group permissions and the latest kernel."
