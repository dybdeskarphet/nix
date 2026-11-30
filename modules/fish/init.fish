if test -z "$WAYLAND_DISPLAY" -a "$XDG_VTNR" = 1; and not systemctl --user -q is-active niri.service
    systemctl --user --wait start niri.service
    set -l niri_status $status
    systemctl --user start --job-mode=replace-irreversibly niri-shutdown.target
    systemctl --user unset-environment WAYLAND_DISPLAY DISPLAY XDG_SESSION_TYPE XDG_CURRENT_DESKTOP NIRI_SOCKET
    test $niri_status -eq 0; and exit
end
