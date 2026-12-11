# Fedora Workstation Dotfiles

Automated bootstrap script and [GNU Stow](https://www.gnu.org/software/stow/) dotfiles for a full-stack development environment on Fedora Workstation.

## Stack

- **Runtimes & SDKs:** .NET SDK 8.0 & 10.0, Node.js (LTS), and Python via `mise`
- **IDEs & AI Tools:** JetBrains Toolbox, VS Code, Cursor, Google Antigravity CLI (`agy`)
- **CLI & Shell:** Bash, Starship, Zoxide, `fzf`, `ripgrep`, `bat`, `fd`, `tmux`, Git, GitHub CLI (`gh`), Docker (`moby-engine`)
- **Desktop Apps:** Telegram, Discord (Flathub), balenaEtcher
- **UI & Automation:** JetBrainsMono Nerd Font (`12pt` system/Ptyxis terminal, `14px` IDE editor & integrated terminal), Inter UI font, scheduled light/dark theme & 4K wallpaper switcher (`16:00–06:00` dark) via `systemd` user timer

## Repository Layout

Each top-level directory is a GNU Stow package mirroring `$HOME`:

| Package | Target | Description |
| :--- | :--- | :--- |
| `bash/` | `~/.bashrc`, `~/.bash_profile` | Clean `PATH` setup, aliases, `mise`, `starship`, and `zoxide` |
| `starship/` | `~/.config/starship.toml` | Prompt configuration with Nerd Font symbols |
| `vscode/` | `~/.config/Code/User/settings.json` | VS Code editor, theme sync, and `14px` terminal settings |
| `cursor/` | `~/.config/Cursor/User/settings.json` | Cursor editor, theme sync, and `14px` terminal settings |
| `scripts/` | `~/.local/bin/auto-theme.sh` | GNOME light/dark theme and wallpaper switcher |
| `systemd/` | `~/.config/systemd/user/auto-theme.*` | User service & timer running at `06:00` and `16:00` |
| `wallpapers/` | `~/.local/share/wallpapers/` | 4K (`3840x2160`) minimal day (`#FFFFFF`) and night (`#000000`) wallpapers |

## Usage

### Full Workstation Bootstrap

```bash
git clone https://github.com/vzalxndr/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

### Symlink Dotfiles Only

```bash
sudo dnf install -y stow
mkdir -p ~/.config/Code/User ~/.config/Cursor/User ~/.config/systemd/user ~/.local/bin ~/.local/share/wallpapers
cd ~/dotfiles
stow -R -t ~ bash starship vscode cursor scripts systemd wallpapers
```

### Custom Wallpapers

Replace `day.png` and `night.png` in `wallpapers/.local/share/wallpapers/` (or use `.jpg`/`.jpeg`/`.webp`), then run:

```bash
~/.local/bin/auto-theme.sh
```
