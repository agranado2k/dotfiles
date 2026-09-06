# INSTALL — agent instructions

Instructions for an AI coding agent (Claude Code, etc.) setting up these
dotfiles on a fresh machine. Written to be followed top to bottom.

**Supported:** macOS (Homebrew) and Arch Linux (pacman + yay/AUR).

---

## TL;DR

If the machine already has `git` and network access, the whole install is:

```bash
curl -Lks https://raw.githubusercontent.com/agranado2k/dotfiles/main/.bootstrap.sh | bash
```

`.bootstrap.sh` is idempotent — re-running it is safe. Everything below
describes what it does and how to do it by hand when a step fails.

---

## 0. Before you start

Detect the OS and confirm prerequisites. Do not assume macOS.

```bash
uname -s                      # Darwin = macOS, Linux = Linux
[ -f /etc/arch-release ] && echo arch
command -v git curl zsh
```

**Never run `sudo` non-interactively.** In a sandboxed agent session `sudo`
cannot read a password. When a step needs root, stop and ask the user to run
that one command themselves, then continue.

---

## 1. Package manager

| OS | Action |
|----|--------|
| macOS | Install Xcode CLT (`xcode-select --install`), then Homebrew |
| Arch | `sudo pacman -Sy`, then install `yay` if missing (needs `base-devel`) |

---

## 2. Check out the dotfiles

These dotfiles use the [bare repo](https://www.atlassian.com/git/tutorials/dotfiles)
pattern — **not** symlinks and **not** a normal clone into `~/dotfiles`.
The git dir lives at `~/.cfg` and the work tree is `$HOME` directly.

```bash
git clone --bare git@github.com:agranado2k/dotfiles.git "$HOME/.cfg"
# no SSH key on this machine yet? use HTTPS and fix the remote later:
# git clone --bare https://github.com/agranado2k/dotfiles.git "$HOME/.cfg"

config() { git --git-dir="$HOME/.cfg/" --work-tree="$HOME" "$@"; }
```

**Back up conflicts first.** A fresh bare clone has an *empty index*, so
`config ls-files` returns nothing — use `ls-tree` instead or the backup loop
silently does nothing and `config checkout` aborts:

```bash
mkdir -p "$HOME/.dotfiles-backup"
while IFS= read -r f; do
  [ -e "$HOME/$f" ] || continue
  mkdir -p "$HOME/.dotfiles-backup/$(dirname "$f")"
  cp -a "$HOME/$f" "$HOME/.dotfiles-backup/$f"
  rm -f "$HOME/$f"
done < <(config ls-tree -r HEAD --name-only)

config checkout
config config --local status.showUntrackedFiles no
config config --local core.excludesFile "$HOME/.config-gitignore"
```

Daily use afterwards: `config status`, `config add ~/.zshrc`, `config commit`,
`config push`. The `config` alias is defined in `.zshrc`.

---

## 3. Install packages

| OS | Manifest | Command |
|----|----------|---------|
| macOS | `Brewfile` | `brew bundle --file="$HOME/Brewfile"` |
| Arch | `Archfile` | `sudo pacman -S --needed $(pkglist Archfile)` |
| Arch | `Archfile.aur` | `yay -S --needed $(pkglist Archfile.aur)` |

Manifests allow `# inline comments`, so strip them before passing to the
package manager:

```bash
pkglist() { sed -e 's/#.*//' -e 's/[[:space:]]*$//' "$1" | grep -v '^$' | tr '\n' ' '; }
```

AUR builds are slow and occasionally break. Treat AUR failures as non-fatal.

**Keep the manifests in sync.** Adding a tool to `Brewfile` means adding the
Arch counterpart to `Archfile` (or `Archfile.aur`), and vice versa. Note the
name differences: `gh`→`github-cli`, `awscli`→`aws-cli-v2`,
`kubernetes-cli`→`kubectl`, `pstree`→`psmisc`, `telnet`→`inetutils`,
`pinentry-mac`→`pinentry`.

---

## 4. zsh and Oh-My-Zsh

Install zsh **before** Oh-My-Zsh — the official installer aborts if zsh is
absent.

```bash
# Arch:  sudo pacman -S --needed zsh zsh-completions
# macOS: brew install zsh
```

Then Oh-My-Zsh. **`--keep-zshrc` is mandatory** — without it the installer
overwrites the tracked `.zshrc` you just checked out:

```bash
RUNZSH=no KEEP_ZSHRC=yes sh -c \
  "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
  "" --unattended --keep-zshrc
```

If the installer cannot run (no zsh yet, no network to the script), cloning
by hand gives the identical result and never touches `.zshrc`:

```bash
git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
```

Custom plugins and theme — `.zshrc` sets `ZSH_THEME="dracula"` and expects
all three:

```bash
ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"
git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions.git     "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
git clone --depth=1 https://github.com/dracula/zsh.git                       "$ZSH_CUSTOM/themes/dracula"
ln -sf "$ZSH_CUSTOM/themes/dracula/dracula.zsh-theme" "$ZSH_CUSTOM/themes/dracula.zsh-theme"
```

The symlink matters: Oh-My-Zsh looks for `$ZSH_CUSTOM/themes/dracula.zsh-theme`,
but the repo nests it one level deeper.

Set the login shell:

```bash
grep -qxF "$(command -v zsh)" /etc/shells || echo "$(command -v zsh)" | sudo tee -a /etc/shells
chsh -s "$(command -v zsh)"
```

---

## 5. Other tooling

```bash
git clone --depth=1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
```

**fzf** differs by platform and `.zshrc` already handles both — do not add a
third path:
- macOS: `$(brew --prefix)/opt/fzf/install --key-bindings --completion --no-update-rc` writes `~/.fzf.zsh`.
- Arch: `pacman` ships `/usr/share/fzf/{key-bindings,completion}.zsh`, sourced directly.

---

## 6. Verify

```bash
zsh -i -c 'echo $ZSH_THEME; echo $plugins; echo OK'
```

Expected: `dracula`, the plugin list, `OK`, and **no errors or warnings**.

Common failures:

| Symptom | Cause |
|---------|-------|
| `plugin not found: brew/macos` | OS guard in `.zshrc` was bypassed — those load only when `IS_MACOS=1` |
| `thefuck: command not found` | `thefuck` not installed; `.zshrc` guards it with `command -v`, so this means the guard was lost |
| `pyenv: command not found` | same, in `.zshrc.d/pyenv.zsh.after` |
| `no matches found: ~/.zshrc.d/*.zsh` | the `(N)` null-glob qualifier was dropped from the loops |

---

## 7. Manual steps (cannot be automated)

Report these to the user; do not attempt them silently.

1. **SSH key** — needed to `config push`:
   ```bash
   ssh-keygen -t ed25519 -C "$(git config user.email)"
   cat ~/.ssh/id_ed25519.pub     # add at https://github.com/settings/keys
   ```
   If the repo was cloned over HTTPS, switch it after the key is added:
   ```bash
   config remote set-url origin git@github.com:agranado2k/dotfiles.git
   ```
2. **Commit signing** — `.gitconfig` sets `commit.gpgsign = true` but
   deliberately does **not** set a signing key, because the key differs per
   machine. **Every commit fails until `~/.gitconfig.local` provides one.**

   *Option A — SSH signing* (no key transfer; reuses the SSH key from step 1):
   ```bash
   cat >> ~/.gitconfig.local <<'EOF'
   [user]
   	signingkey = ~/.ssh/id_ed25519.pub
   [gpg]
   	format = ssh
   [gpg "ssh"]
   	allowedSignersFile = ~/.ssh/allowed_signers
   EOF
   printf '%s %s\n' "$(git config user.email)" \
     "$(cut -d' ' -f1,2 ~/.ssh/id_ed25519.pub)" > ~/.ssh/allowed_signers
   ```
   Then add the **same** public key to GitHub a second time with key type
   **Signing Key** — GitHub tracks auth and signing keys separately, and
   commits show *Unverified* until the signing entry exists.
   `allowedSignersFile` only affects local `git log --show-signature`; without
   it, signing still works but local verification errors.

   *Option B — GPG signing* (matches the macOS setup, key `C1ED87C80FB4738C`):
   ```bash
   gpg --import <private-key-file>
   echo "signingkey = C1ED87C80FB4738C" # into ~/.gitconfig.local [user]
   echo "pinentry-program $(command -v pinentry)" >> ~/.gnupg/gpg-agent.conf
   ```
3. **GitHub CLI** — `gh auth login`
4. **Secrets** — `~/.zshrc.d/*.zsh` files are untracked by design. See
   `~/.zshrc.d/secrets.zsh.template` for the expected variables.
5. **tmux plugins** — open tmux, press `prefix + I`.

---

## 8. Notes for editing this repo

- `.config-gitignore` is a **whitelist**: it ignores `*` and then un-ignores
  each tracked path. A new tracked file is invisible to git until it is added
  there. Nested dirs need the two-line `!dir/` + `dir/*` dance — see the
  zellij and `gh` entries.
- Never track anything under `~/.zshrc.d/` that holds a real secret, and never
  track `.config/gh/hosts.yml` (it contains tokens).
- Shell config must stay OS-aware. `.zshrc` sets `IS_MACOS` from `uname -s`
  at the top; gate any platform-specific block on it rather than assuming
  macOS.
- `.gitconfig` ends with `[include] path = ~/.gitconfig.local`. Anything
  machine-specific — signing key, `gpg.format`, pinentry, work identities —
  belongs in that untracked file, never in the tracked `.gitconfig`. The
  include must stay last so local values win.
