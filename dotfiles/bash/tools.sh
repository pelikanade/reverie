# Fedora's ~/.bashrc sources every file in ~/.bashrc.d.
[[ $- == *i* ]] || return 0

# atuin records commands through bash-preexec, so it is loaded first.
[[ -f /usr/libexec/bash-preexec/bash-preexec.sh ]] &&
    source /usr/libexec/bash-preexec/bash-preexec.sh

command -v starship >/dev/null && eval "$(starship init bash)"
command -v atuin >/dev/null && eval "$(atuin init bash --disable-up-arrow)"
command -v direnv >/dev/null && eval "$(direnv hook bash)"
command -v zoxide >/dev/null && eval "$(zoxide init bash)"
