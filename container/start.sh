#!/bin/bash
# Container entrypoint: Xvnc + noVNC on :6080 + Plasma (Wayland, nested in Xvnc) as user "cachy".
# Exits once the browser tab has been closed for GRACE seconds, so the outer loop starts a clean container.
L=${CACHY_LANG:-en_US}
export SCREEN_W=${SCREEN_W:-1600} SCREEN_H=${SCREEN_H:-900}
GRACE=${GRACE:-120}

mkdir -p /run/dbus && dbus-daemon --system --fork
/usr/lib/polkit-1/polkitd --no-debug >/tmp/polkit.log 2>&1 &

Xvnc :1 -geometry ${SCREEN_W}x${SCREEN_H} -depth 24 -SecurityTypes None -localhost -AlwaysShared >/tmp/xvnc.log 2>&1 &
/opt/ws/bin/websockify --web /opt/novnc 6080 localhost:5901 >/tmp/websockify.log 2>&1 &

# Per-session language for Plasma (formats + translations).
H=/home/cachy
mkdir -p $H/.config /run/user/1000
printf '[Formats]\nLANG=%s.UTF-8\n\n[Translations]\nLANGUAGE=%s\n' "$L" "${L%%_*}:en_US" > $H/.config/plasma-localerc
printf '[Daemon]\nAutolock=false\nLockOnResume=false\n' > $H/.config/kscreenlockerrc
chown -R cachy:cachy $H/.config /run/user/1000 && chmod 700 /run/user/1000

until [ -e /tmp/.X11-unix/X1 ]; do sleep 0.2; done
runuser -u cachy -- env -i HOME=$H USER=cachy SHELL=/bin/bash PATH=/usr/local/bin:/usr/bin \
  LANG=$L.UTF-8 LANGUAGE="${L%%_*}:en_US" DISPLAY=:1 XDG_RUNTIME_DIR=/run/user/1000 \
  XDG_SESSION_TYPE=wayland SCREEN_W=$SCREEN_W SCREEN_H=$SCREEN_H \
  dbus-run-session startplasma-wayland >/tmp/plasma.log 2>&1 &
PLASMA=$!

# Reset watchdog: count seconds with no browser connected (after the first one).
seen=0 idle=0
while kill -0 $PLASMA 2>/dev/null; do
  sleep 5
  if [ -n "$(ss -Htn state established '( sport = :6080 )')" ]; then seen=1 idle=0
  elif [ $seen = 1 ]; then idle=$((idle + 5)); [ $idle -ge $GRACE ] && { echo "tab closed, resetting"; exit 0; }
  fi
done
echo "plasma exited"; tail -50 /tmp/plasma.log
