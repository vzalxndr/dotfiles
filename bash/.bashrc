# ~/.bashrc

# Source global definitions
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# Helper to prepend a directory to PATH without duplicates
_path_prepend() {
    case ":$PATH:" in
        *":$1:"*) ;;
        *) export PATH="$1:$PATH" ;;
    esac
}

export DOTNET_ROOT="$HOME/.dotnet"

# Add user, toolchain, and IDE binary directories to PATH
_path_prepend "$HOME/.local/share/JetBrains/Toolbox/scripts"
_path_prepend "$DOTNET_ROOT/tools"
_path_prepend "$DOTNET_ROOT"
_path_prepend "$HOME/bin"
_path_prepend "$HOME/.local/bin"
unset -f _path_prepend

# Load modular drop-in configs if present
if [ -d "$HOME/.bashrc.d" ]; then
    for rc in "$HOME/.bashrc.d"/*; do
        if [ -f "$rc" ]; then
            . "$rc"
        fi
    done
    unset rc
fi

# Return early for non-interactive shells
[[ $- != *i* ]] && return

# Aliases
alias ll='ls -lah --color=auto'
alias gs='git status'
alias dc='docker compose'

# Activate toolchain and shell integrations (mise provides starship)
if [ -x "$HOME/.local/bin/mise" ]; then
    eval "$("$HOME/.local/bin/mise" activate bash)"
fi

if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
fi

if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init bash)"
fi
