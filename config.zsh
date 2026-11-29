# The terminal exports LANG from the macOS region setting (en_IN here), but macOS
# ships no en_IN locale — libc then falls back to C for every category and `less`
# renders UTF-8 (e.g. → in commit messages) as <E2><86><92>. Pin a locale that
# actually exists. Matches .bash_profile:4-5.
export LANG=en_US.UTF-8

export PAGER=""
# oh-my-zsh (lib/misc.zsh) sets LESS=-R, which suppresses git's own FRX default
# and makes short output (git branch, git log -1) take over the whole screen.
# - F — exits less immediately if content fits on one screen (fixes your issue)
# - R — preserves ANSI color codes (keeps git log --oneline colors)
# - X — prevents clearing the screen on exit
export LESS="-F -X -R"

