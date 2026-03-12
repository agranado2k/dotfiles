# Dotfiles

Personal dotfiles managed with a [bare git repo](https://www.atlassian.com/git/tutorials/dotfiles).

## Quick Start (New Machine)

```bash
curl -Lks https://raw.githubusercontent.com/agranado2k/dotfiles/main/.bootstrap.sh | bash
```

Or manually:

```bash
git clone --bare git@github.com:agranado2k/dotfiles.git $HOME/.cfg
alias config='git --git-dir=$HOME/.cfg/ --work-tree=$HOME'
config checkout
config config --local status.showUntrackedFiles no
config config --local core.excludesFile ~/.config-gitignore
```

## Daily Usage

```bash
config status
config add ~/.zshrc
config commit -m "update zshrc"
config push
```

## What's Tracked

- **Shell**: `.zshrc`, `.zprofile`, `.fzf.zsh`, `.zshrc.d/` (non-secret modules)
- **Git**: `.gitconfig`, `.gitignore_global`
- **Tmux**: `.tmux.conf`
- **Neovim**: `.config/nvim/` (LazyVim)
- **Kitty**: `.config/kitty/`
- **Zellij**: `.config/zellij/config.kdl`
- **GitHub CLI**: `.config/gh/config.yml`
- **Meta**: `Brewfile`, `.bootstrap.sh`, `README.md`, `.config-gitignore`

## Secrets

Secret files in `~/.zshrc.d/` are **not tracked**. See `~/.zshrc.d/secrets.zsh.template` for the list of expected environment variables. Fill them in manually or use 1Password CLI.

## Tools

| Tool | Purpose |
|------|---------|
| neovim + LazyVim | Editor |
| kitty | Terminal |
| zellij | Terminal multiplexer |
| tmux | Terminal multiplexer (legacy) |
| fzf | Fuzzy finder |
| fd | Fast file finder |
| lazygit | Git TUI |
| gh | GitHub CLI |
| thefuck | Command correction |
