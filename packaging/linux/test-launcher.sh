#!/bin/bash
# Runs the launcher as on a Wayland-only session, with stand-ins for Xwayland, xdotool and the
# application: the main window must be found (by its title, whatever its class) and sized to the display.
set -u
here=$(cd "$(dirname "$0")" && pwd)
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
cat >"$t/Xwayland" <<'S'
#!/bin/sh
echo 7 >&3
exec sleep 30
S
cat >"$t/xdotool" <<'S'
#!/bin/sh
case "$1" in
search) case "$*" in *--name*trolCommander*) echo 42 ;; *) exit 1 ;; esac ;;
getdisplaygeometry) echo "1600 1000" ;;
windowmove) echo "$*" >>"$LOG" ;;
esac
S
printf '#!/bin/sh\nsleep 2\n' >"$t/app"
chmod +x "$t/Xwayland" "$t/xdotool" "$t/app"
env -u DISPLAY PATH="$t:$PATH" LOG="$t/log" WAYLAND_DISPLAY=test XDG_RUNTIME_DIR="$t" \
    TROLCOMMANDER_APP="$t/app" bash "$here/trolcommander"
if grep -qx 'windowmove 42 0 0 windowsize 42 1600 1000' "$t/log" 2>/dev/null; then
    echo "launcher: window fitted to the display"
else
    echo "launcher: FAILED, the window was not fitted" >&2
    exit 1
fi
