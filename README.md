# dotfiles

Shell, tmux, git, tig and yazi configuration that works on any machine: macOS, Ubuntu boxes and ssh sessions. It holds no secrets, credentials or personal data. Neovim's configuration lives in its own repo, [kickstart.nvim](https://github.com/nagakiran/kickstart.nvim).

## Install

```sh
git clone https://github.com/nagakiran/dotfiles ~/dotfiles
~/dotfiles/install.sh all     # oh-my-zsh + powerlevel10k + fzf-tab, then the symlinks
```

`install.sh links` only makes the symlinks listed in `links.txt`. It never replaces a real file: move the file aside (or turn its contents into a `local.d` file, below) and rerun. `DRY_RUN=1` shows what it would do. Every step is idempotent.

## Layout

| Path | What |
|---|---|
| `.bashrc` | Shared by bash and zsh (`.zshrc` sources it) |
| `.zshrc`, `.p10k.zsh`, `config.zsh` | zsh with oh-my-zsh and powerlevel10k; `config.zsh` is oh-my-zsh's custom file |
| `shell/aliases.sh` | PATH, exports and aliases every machine gets |
| `.gitconfig` | Shared git settings, linked as `~/.config/git/config` |
| `.tmux.conf`, `.tigrc`, `.config/yazi`, `.bc`, `.bcrc`, `.jq`, `.agignore` | Tool configs |

Optional tools are skipped when missing (zoxide, gcloud, nvm, pyenv, MacVim), so a fresh box starts without errors.

## Machine-specific and private additions

Nothing personal goes in this repo. Instead:

- `~/.config/shell/local.d/*.sh` is sourced at the end of `.bashrc` (bash and zsh); `*.zsh` files there are sourced at the end of `.zshrc`.
- `~/.gitconfig` holds `user.name`, `user.email`, credential helpers and work URL rewrites. Git reads it after `~/.config/git/config`, so it overrides the shared settings, and `git config --global` writes to it. `install.sh` creates an empty one if there is none, so those writes never land in this repo.
- `~/.secrets` (never committed) is sourced early by `.bashrc` for tokens a shell needs.

A private overlay repo can provide all three by linking its own files there. Mine does, and also keeps the scripts and data that only make sense on my own machines.
