# aliases.sh — PATH, base exports, editor aliases and small utilities shared by every machine.
# Sourced by .bashrc (bash and zsh). Personal or work aliases belong in ~/.config/shell/local.d.
# shellcheck shell=bash

# Once per shell: a private layer may source this again for scripts that run without .bashrc
[ -n "${_DOTFILES_ALIASES_LOADED:-}" ] && return 0
_DOTFILES_ALIASES_LOADED=1

export PATH=/usr/local/bin:/usr/local/opt/coreutils/libexec/gnubin:$PATH
export PATH=~/Library/Python/3.13/bin:$PATH
# Mac python as had to use for installing aider-chat as didn't work with Python 3.13 as numpy pinned version failed to install
export PATH=~/Library/Python/3.9/bin:$PATH
export EDITOR=nvim
# Every ~/.kube/*.yaml merged with the default config
export KUBECONFIG="$HOME/.kube/config$(find "$HOME/.kube" -maxdepth 1 -name "*.yaml" 2>/dev/null | sort | sed "s/^/:/" | tr -d "\n")"
[ -n "$BASH" ] && shopt -s expand_aliases

command_exists () {
	command -v "$1" &> /dev/null ;
}

# Only set the MacVim alias if the executable exists
if [ -x "/Applications/MacVim.app/Contents/bin/mvim" ]; then
    alias mvim='/Applications/MacVim.app/Contents/bin/mvim'
fi
# Huge Vim
# Only set alias if MacVim executable exists
if [ -x "/Applications/MacVim.app/Contents/bin/vim" ]; then
    alias vimx='/Applications/MacVim.app/Contents/bin/vim'
fi

# To load functions from ~/.bcrc
alias bcc='bc -l ~/.bcrc  <<<'

alias sleeptime="sysctl -a |grep sleeptime"
alias waketime="sysctl -a |grep waketime"
alias boottime="sysctl -a |grep kern.boottime"

function escli { curl -X"$1" "localhost:9200$2" -d "${@:3}" -H "Content-Type: application/json" -s | jq .; }

# Skip DNS lookups in w command to avoid 5-second timeout on IPv6 link-local addresses
alias w='w -n'
alias gitlog="git log --all --oneline --graph --pretty=format:'%h %d %ad %s' --date=short"
