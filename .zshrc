# Detect OS so this file works on both macOS and Linux.
case "$(uname -s)" in
  Darwin) IS_MACOS=1 ;;
  *)      IS_MACOS=0 ;;
esac

# Path to your oh-my-zsh installation.
export ZSH=$HOME/.oh-my-zsh

# Theme
ZSH_THEME="dracula"

# Plugins
plugins=(
  git
  colored-man-pages
  colorize
  pip
  python
  zsh-syntax-highlighting
  zsh-autosuggestions
)
# brew/macos plugins only exist on macOS
if [[ $IS_MACOS == 1 ]]; then
  plugins+=(brew macos)
fi

source $ZSH/oh-my-zsh.sh

# Editor
export EDITOR='nvim'

# Aliases
alias g="git"
alias lg="lazygit"
alias config='git --git-dir=$HOME/.cfg/ --work-tree=$HOME'

# Tmux
export DISABLE_AUTO_TITLE=true

# Load all .zsh files from .zshrc.d directory
if [ -d $HOME/.zshrc.d ]; then
  for file in $HOME/.zshrc.d/*.zsh(N); do
    source $file
  done
fi

# PATH setup
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.rvm/bin:$PATH"
export PATH="$HOME/.composer/vendor/bin:$PATH"

# fzf — macOS/Homebrew writes ~/.fzf.zsh; Linux distros ship shell integration
if [ -f ~/.fzf.zsh ]; then
  source ~/.fzf.zsh
elif [ -d /usr/share/fzf ]; then
  [ -f /usr/share/fzf/key-bindings.zsh ] && source /usr/share/fzf/key-bindings.zsh
  [ -f /usr/share/fzf/completion.zsh ] && source /usr/share/fzf/completion.zsh
fi

# Configure The Fuck
if command -v thefuck &>/dev/null; then
  eval $(thefuck --alias)
fi

# GPG
export GPG_TTY=$(tty)

# Homebrew (macOS)
if [[ $IS_MACOS == 1 ]]; then
  export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
  alias ibrew='arch -x86_64 /usr/local/bin/brew'
fi

# Load .zsh.after files from .zshrc.d directory
if [ -d $HOME/.zshrc.d ]; then
  for file in $HOME/.zshrc.d/*.zsh.after(N); do
    source $file
  done
fi

# Google Cloud SDK
if [ -f "$HOME/Downloads/google-cloud-sdk/path.zsh.inc" ]; then . "$HOME/Downloads/google-cloud-sdk/path.zsh.inc"; fi
if [ -f "$HOME/Downloads/google-cloud-sdk/completion.zsh.inc" ]; then . "$HOME/Downloads/google-cloud-sdk/completion.zsh.inc"; fi

# pnpm
if [[ $IS_MACOS == 1 ]]; then
  export PNPM_HOME="$HOME/Library/pnpm"
else
  export PNPM_HOME="$HOME/.local/share/pnpm"
fi
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# Task Master
alias tm='task-master'
alias taskmaster='task-master'
