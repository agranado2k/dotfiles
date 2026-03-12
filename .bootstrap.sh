#!/bin/bash
set -e

echo "=== Dotfiles Bootstrap ==="

# 1. Xcode Command Line Tools
if ! xcode-select -p &>/dev/null; then
  echo "Installing Xcode CLT..."
  xcode-select --install
  echo "Press enter after Xcode CLT install completes."
  read
fi

# 2. Homebrew
if ! command -v brew &>/dev/null; then
  echo "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# 3. Clone dotfiles bare repo
if [ ! -d "$HOME/.cfg" ]; then
  echo "Cloning dotfiles..."
  git clone --bare git@github.com:agranado2k/dotfiles.git "$HOME/.cfg"

  # Backup any existing dotfiles that would conflict
  config() {
    git --git-dir="$HOME/.cfg/" --work-tree="$HOME" "$@"
  }

  if ! config checkout 2>/dev/null; then
    echo "Backing up conflicting dotfiles to ~/.dotfiles-backup/"
    mkdir -p "$HOME/.dotfiles-backup"
    config checkout 2>&1 | grep -E "^\s+" | awk '{print $1}' | while read f; do
      mkdir -p "$HOME/.dotfiles-backup/$(dirname "$f")"
      mv "$HOME/$f" "$HOME/.dotfiles-backup/$f"
    done
    config checkout
  fi

  config config --local status.showUntrackedFiles no
  config config --local core.excludesFile ~/.config-gitignore
fi

# 4. Install packages
echo "Installing brew packages..."
brew bundle --file="$HOME/Brewfile"

# 5. Oh-My-Zsh
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo "Installing Oh-My-Zsh..."
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# Custom plugins
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
  git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
  git clone https://github.com/zsh-users/zsh-autosuggestions.git "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi

# Dracula theme for Oh-My-Zsh
if [ ! -d "$ZSH_CUSTOM/themes/dracula" ]; then
  git clone https://github.com/dracula/zsh.git "$ZSH_CUSTOM/themes/dracula"
  ln -sf "$ZSH_CUSTOM/themes/dracula/dracula.zsh-theme" "$ZSH_CUSTOM/themes/dracula.zsh-theme"
fi

# 6. Tmux Plugin Manager
if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
  echo "Installing tmux TPM..."
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi

# 7. fzf key bindings
if [ -f "$(brew --prefix)/opt/fzf/install" ]; then
  "$(brew --prefix)/opt/fzf/install" --key-bindings --completion --no-update-rc
fi

echo ""
echo "=== Bootstrap complete! ==="
echo ""
echo "Manual steps remaining:"
echo "  1. Import GPG keys: gpg --import <private-key-file>"
echo "  2. Authenticate GitHub CLI: gh auth login"
echo "  3. Set up secrets in ~/.zshrc.d/ (see secrets.zsh.template)"
echo "  4. Install tmux plugins: press prefix + I in tmux"
echo "  5. Restart your shell: exec zsh"
