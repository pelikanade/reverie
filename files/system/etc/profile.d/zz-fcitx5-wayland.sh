# Run after Fedora's fcitx5.sh. Keep its QT_IM_MODULE for Qt 5 and
# let GTK select the native Wayland backend or use settings.ini on X11.
if [ "${XDG_SESSION_TYPE:-}" = wayland ]; then
    unset GTK_IM_MODULE
    export QT_IM_MODULES='wayland;fcitx;ibus'
fi
