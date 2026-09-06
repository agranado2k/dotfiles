# Dotfiles

Personal dotfiles managed with a [bare git repo](https://www.atlassian.com/git/tutorials/dotfiles).

Supported platforms: **macOS** (Homebrew) and **Arch Linux** (pacman + AUR).
Shell config is OS-aware — the same `.zshrc` works on both.

> Setting this up with an AI agent? Point it at [`INSTALL.md`](INSTALL.md),
> which documents the install step by step along with the pitfalls.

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
- **Meta**: `Brewfile`, `Archfile`, `Archfile.aur`, `.bootstrap.sh`, `README.md`, `INSTALL.md`, `.config-gitignore`

## Packages

| Platform | Manifest | Installed with |
|----------|----------|----------------|
| macOS | `Brewfile` | `brew bundle` |
| Arch Linux | `Archfile` | `pacman -S --needed` |
| Arch Linux (AUR) | `Archfile.aur` | `yay -S --needed` |

Keep the manifests in sync when adding a tool. Names differ across platforms:
`gh`/`github-cli`, `awscli`/`aws-cli-v2`, `kubernetes-cli`/`kubectl`,
`pstree`/`psmisc`, `telnet`/`inetutils`, `pinentry-mac`/`pinentry`.

## Commit signing

`.gitconfig` sets `commit.gpgsign = true` but intentionally carries no signing
key — that is per-machine. Provide one in `~/.gitconfig.local` (untracked,
pulled in by the `[include]` at the end of `.gitconfig`), otherwise every
commit fails.

- **macOS**: GPG key `C1ED87C80FB4738C` — `gpg --import <private-key-file>`
- **Linux boxes without that key**: SSH signing with `~/.ssh/id_ed25519.pub`

See [`INSTALL.md`](INSTALL.md) § 7 for the exact config for either option.

Anything else machine-specific — pinentry, work identities — goes in
`~/.gitconfig.local` too.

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
