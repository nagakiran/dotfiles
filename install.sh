#!/usr/bin/env bash
# install.sh — link these dotfiles into $HOME, and optionally install what .zshrc expects.
#
# Usage: ./install.sh [step...]          (no step: links)
#   links   symlink everything in links.txt (never overwrites a real file; replaces old symlinks)
#   zsh     oh-my-zsh, the powerlevel10k theme and the fzf-tab plugin that .zshrc loads
#   all     zsh, then links
# Environment: DRY_RUN=1 prints what would change.
#
# Personal or machine-specific additions go in ~/.config/shell/local.d/ (*.sh for bash and zsh,
# *.zsh for zsh only) and ~/.gitconfig; a private overlay repo can link its files there.
# Neovim's config is separate: https://github.com/nagakiran/kickstart.nvim (scripts/install-deps.sh).

if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
	echo "Run this script, do not source it: bash ${BASH_SOURCE[0]}" >&2
	return 1
fi
set -uo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN="${DRY_RUN:-}"
failed=()

log() { printf '==> %s\n' "$*"; }
ok() { printf '    ok   %s\n' "$*"; }
skip() { printf '    skip %s\n' "$*"; }
fail() {
	printf '    FAIL %s\n' "$*" >&2
	failed+=("$*")
}
run() {
	if [[ -n "$DRY_RUN" ]]; then
		printf '    + %s\n' "$*"
		return 0
	fi
	"$@"
}

# link <source> <dest>: idempotent; refuses to replace a real file or directory
link() {
	local src="$1" dst="$2"
	[[ -e "$src" ]] || {
		fail "link source missing: $src"
		return 1
	}
	if [[ -L "$dst" ]]; then
		[[ "$(readlink "$dst")" == "$src" ]] && {
			skip "$dst"
			return 0
		}
		log "relinking $dst (was -> $(readlink "$dst"))"
	elif [[ -e "$dst" ]]; then
		fail "$dst exists and is not a symlink; move it aside (or into a local.d file) and rerun"
		return 1
	fi
	run mkdir -p "$(dirname "$dst")" && run ln -sfn "$src" "$dst" && ok "$dst -> $src"
}

step_links() {
	log "links"
	local src dst
	while read -r src dst <&3; do
		[[ -z "$src" || "$src" == \#* ]] && continue
		link "$DOTFILES/$src" "${dst/#\~/$HOME}"
	done 3<"$DOTFILES/links.txt"
	# ~/.config/shell/local.d is left alone: a private repo may link it as a whole directory
	# `git config --global` writes to ~/.gitconfig when it exists, else to ~/.config/git/config,
	# which is this repo's file; a real ~/.gitconfig keeps identity and tokens out of it
	if [[ ! -e "$HOME/.gitconfig" && ! -L "$HOME/.gitconfig" ]]; then
		if [[ -n "$DRY_RUN" ]]; then
			printf '    + create %s\n' "$HOME/.gitconfig"
		else
			printf '# Machine-local git settings (identity, credentials); shared ones: ~/.config/git/config\n' >"$HOME/.gitconfig" &&
				ok "$HOME/.gitconfig (empty, for user.name/user.email)"
		fi
	fi
}

# git clone, or skip when the directory is already there
clone() {
	[[ -d "$2" ]] && {
		skip "$2"
		return 0
	}
	run git clone --depth 1 --quiet "$1" "$2" && ok "$2" || fail "git clone $1"
}

step_zsh() {
	log "oh-my-zsh, powerlevel10k, fzf-tab"
	command -v zsh >/dev/null || fail "zsh is not installed (apt install zsh / brew install zsh)"
	local zsh_dir="${ZSH:-$HOME/.oh-my-zsh}"
	if [[ -f "$zsh_dir/oh-my-zsh.sh" ]]; then
		skip "$zsh_dir"
	else
		# The links step may already have made $zsh_dir/custom (for config.zsh), so merge into it
		local tmp="$zsh_dir.install.$$"
		run git clone --depth 1 --quiet https://github.com/ohmyzsh/ohmyzsh.git "$tmp" &&
			run mkdir -p "$zsh_dir" && run cp -R "$tmp/." "$zsh_dir/" && run rm -rf "$tmp" && ok "$zsh_dir" ||
			fail "install oh-my-zsh into $zsh_dir"
	fi
	local custom="${ZSH_CUSTOM:-$zsh_dir/custom}"
	clone https://github.com/romkatv/powerlevel10k.git "$custom/themes/powerlevel10k"
	clone https://github.com/Aloxaf/fzf-tab.git "$custom/plugins/fzf-tab"
	command -v fzf >/dev/null || printf '    note fzf and zoxide are optional; .zshrc skips what is missing\n'
}

steps=("$@")
[[ ${#steps[@]} -eq 0 ]] && steps=(links)
[[ " ${steps[*]} " == *" all "* ]] && steps=(zsh links)
for s in "${steps[@]}"; do
	case "$s" in
		links | zsh) "step_$s" ;;
		-h | --help)
			sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'
			exit 0
			;;
		*)
			echo "Unknown step: $s (links, zsh, all)" >&2
			exit 2
			;;
	esac
done

if [[ ${#failed[@]} -gt 0 ]]; then
	printf '\n%d problem(s):\n' "${#failed[@]}" >&2
	printf '  - %s\n' "${failed[@]}" >&2
	exit 1
fi
