# Fedora's ~/.bashrc sources every file in ~/.bashrc.d.
if [[ $- == *i* ]] && command -v starship >/dev/null; then
    eval "$(starship init bash)"
fi
