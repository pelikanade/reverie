# greetd starts COSMIC on a Linux VT. Fedora's profile.d/lang.sh falls
# back to English there, including in start-cosmic's Bash login shell.
# Restore the system locale for that shell only, leaving text logins alone.
if [[ ${TERM-} == linux && ${LANG-} == en_US.UTF-8 &&
      ${BASH_EXECUTION_STRING-} == '/usr/bin/start-cosmic --in-login-shell' &&
      -r /etc/locale.conf ]]; then
    source /etc/locale.conf
fi
