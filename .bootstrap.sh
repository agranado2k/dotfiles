#!/usr/bin/env bash
# Dotfiles bootstrap — macOS (Homebrew) and Arch Linux (pacman/AUR).
#
#   curl -Lks https://raw.githubusercontent.com/agranado2k/dotfiles/main/.bootstrap.sh | bash
#
# Idempotent: safe to re-run. Existing dotfiles are backed up to ~/.dotfiles-backup.
set -euo pipefail

REPO_SSH="git@github.com:agranado2k/dotfiles.git"
REPO_HTTPS="https://github.com/agranado2k/dotfiles.git"
BACKUP="$HOME/.dotfiles-backup"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }

config() { git --git-dir="$HOME/.cfg/" --work-tree="$HOME" "$@"; }

# Read a package manifest: strip inline "# comments" and blank lines.
pkglist() { sed -e 's/#.*//' -e 's/[[:space:]]*$//' "$1" | grep -v '^$' | tr '\n' ' '; }

# ---------------------------------------------------------------- OS detection
case "$(uname -s)" in
  Darwin) OS=macos ;;
  Linux)
    if [ -f /etc/arch-release ] || command -v pacman &>/dev/null; then
      OS=arch
    else
      warn "Unsupported Linux distro — package install will be skipped."
      OS=linux
    fi
    ;;
  *) echo "Unsupported OS: $(uname -s)" >&2; exit 1 ;;
esac
info "Detected OS: $OS"

# ------------------------------------------------------- 1. Package manager
if [ "$OS" = macos ]; then
  if ! xcode-select -p &>/dev/null; then
    info "Installing Xcode Command Line Tools..."
    xcode-select --install || true
    read -r -p "Press enter once the Xcode CLT install finishes. "
  fi
  if ! command -v brew &>/dev/null; then
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
elif [ "$OS" = arch ]; then
  info "Syncing pacman..."
  sudo pacman -Sy --noconfirm
  if ! command -v yay &>/dev/null; then
    info "Installing yay (AUR helper)..."
    sudo pacman -S --needed --noconfirm base-devel git
    tmp=$(mktemp -d)
    git clone https://aur.archlinux.org/yay.git "$tmp/yay"
    (cd "$tmp/yay" && makepkg -si --noconfirm)
    rm -rf "$tmp"
  fi
fi

# --------------------------------------------------- 2. Clone the bare repo
if [ ! -d "$HOME/.cfg" ]; then
  info "Cloning dotfiles into ~/.cfg..."
  if ! git clone --bare "$REPO_SSH" "$HOME/.cfg" 2>/dev/null; then
    warn "SSH clone failed (no key on this machine yet?) — falling back to HTTPS."
    git clone --bare "$REPO_HTTPS" "$HOME/.cfg"
  fi
fi

info "Backing up any conflicting dotfiles to $BACKUP..."
mkdir -p "$BACKUP"
while IFS= read -r f; do
  [ -e "$HOME/$f" ] || continue
  mkdir -p "$BACKUP/$(dirname "$f")"
  cp -a "$HOME/$f" "$BACKUP/$f"
  rm -f "$HOME/$f"
done < <(config ls-tree -r HEAD --name-only)

config checkout
config config --local status.showUntrackedFiles no
config config --local core.excludesFile "$HOME/.config-gitignore"

# ------------------------------------------------------- 3. Install packages
if [ "$OS" = macos ]; then
  info "Installing Homebrew packages..."
  brew bundle --file="$HOME/Brewfile"
elif [ "$OS" = arch ]; then
  if [ -f "$HOME/Archfile" ]; then
    info "Installing pacman packages..."
    # shellcheck disable=SC2046
    sudo pacman -S --needed --noconfirm $(pkglist "$HOME/Archfile")
  fi
  if [ -f "$HOME/Archfile.aur" ] && command -v yay &>/dev/null; then
    info "Installing AUR packages..."
    # shellcheck disable=SC2046
    yay -S --needed --noconfirm $(pkglist "$HOME/Archfile.aur") ||
      warn "Some AUR packages failed; continuing."
  fi
fi

# ---------------------------------------------------------- 4. zsh + Oh-My-Zsh
if ! command -v zsh &>/dev/null; then
  info "Installing zsh..."
  case "$OS" in
    macos) brew install zsh ;;
    arch)  sudo pacman -S --needed --noconfirm zsh zsh-completions ;;
  esac
fi

if [ ! -d "$HOME/.oh-my-zsh" ]; then
  info "Installing Oh-My-Zsh..."
  # --keep-zshrc so the installer does not overwrite our tracked .zshrc
  RUNZSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
    "" --unattended --keep-zshrc
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
clone_if_missing() {
  [ -d "$2" ] || git clone --depth=1 "$1" "$2"
}
clone_if_missing https://github.com/zsh-users/zsh-syntax-highlighting.git \
                 "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
clone_if_missing https://github.com/zsh-users/zsh-autosuggestions.git \
                 "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
clone_if_missing https://github.com/dracula/zsh.git "$ZSH_CUSTOM/themes/dracula"
ln -sf "$ZSH_CUSTOM/themes/dracula/dracula.zsh-theme" "$ZSH_CUSTOM/themes/dracula.zsh-theme"

# --------------------------------------------------------- 5. tmux TPM + fzf
clone_if_missing https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"

if [ "$OS" = macos ] && [ -f "$(brew --prefix)/opt/fzf/install" ]; then
  info "Installing fzf key bindings..."
  "$(brew --prefix)/opt/fzf/install" --key-bindings --completion --no-update-rc
fi
# On Arch, fzf ships /usr/share/fzf/*.zsh — .zshrc sources those directly.

# ------------------------------------------------------ 6. Default shell
ZSH_BIN="$(command -v zsh)"
if [ "${SHELL:-}" != "$ZSH_BIN" ]; then
  info "Setting zsh as the default shell..."
  grep -qxF "$ZSH_BIN" /etc/shells || echo "$ZSH_BIN" | sudo tee -a /etc/shells >/dev/null
  chsh -s "$ZSH_BIN" || warn "chsh failed — run it manually: chsh -s $ZSH_BIN"
fi

# --------------------------------------------------------------- 7. Wrap up
cat <<EOF

=== Bootstrap complete! ===

Manual steps remaining:
  1. SSH key for this machine:  ssh-keygen -t ed25519 -C "\$(git config user.email)"
     then add ~/.ssh/id_ed25519.pub at https://github.com/settings/keys
  2. Import GPG signing key:    gpg --import <private-key-file>
     (.gitconfig sets commit.gpgsign=true — commits fail without it)
  3. Authenticate GitHub CLI:   gh auth login
  4. Secrets:                   see ~/.zshrc.d/secrets.zsh.template
  5. tmux plugins:              open tmux, press prefix + I
  6. Restart your shell:        exec zsh
EOF
