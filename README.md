# vzalxndr's dotfiles

my fedora workstation setup and gnu stow configs.

## installed stuff

- **shell:** bash, starship, zoxide, fzf, ripgrep, bat, fd, tmux
- **sdks & runtimes:** .net 8 & 10, node.js (lts), python (via mise)
- **editors & tools:** vs code, cursor, jetbrains toolbox, antigravity cli (`agy`), docker (`moby-engine`), github cli (`gh`)
- **apps:** telegram, discord (flathub), balenaetcher
- **fonts:** jetbrainsmono nerd font (12pt terminal, 14px editor & integrated terminal), inter

## layout

```text
bash/         ~/.bashrc, ~/.bash_profile
starship/     ~/.config/starship.toml
vscode/       ~/.config/Code/User/settings.json
cursor/       ~/.config/Cursor/User/settings.json
scripts/      ~/.local/bin/auto-theme.sh
systemd/      ~/.config/systemd/user/auto-theme.{service,timer}
wallpapers/   ~/.local/share/wallpapers/{day,night}.png
```

## setup

full bootstrap on a fresh fedora install:

```bash
git clone https://github.com/vzalxndr/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

configs only (with gnu stow):

```bash
sudo dnf install -y stow
mkdir -p ~/.config/Code/User ~/.config/Cursor/User ~/.config/systemd/user ~/.local/bin ~/.local/share/wallpapers
cd ~/dotfiles
stow -R -t ~ bash starship vscode cursor scripts systemd wallpapers
```

## theme & wallpapers

`auto-theme.timer` runs at `06:00` and `16:00` (dark mode from `16:00` to `06:00`, light mode otherwise) and sets 4k `day.png` / `night.png` wallpapers from `~/.local/share/wallpapers/`.
