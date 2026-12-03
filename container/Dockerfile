FROM cachyos/cachyos-v3:latest

# The base image strips translations/docs; we want every language available.
RUN sed -i '/^NoExtract/d' /etc/pacman.conf \
 && pacman -Syu --noconfirm \
 && pacman -S --noconfirm glibc \
      plasma-desktop konsole dolphin kate ark spectacle gwenview plasma-systemmonitor \
      kde-gtk-config breeze-gtk xdg-desktop-portal-kde polkit-kde-agent \
      cachyos-kde-settings cachyos-packageinstaller firefox \
      noto-fonts noto-fonts-emoji \
      tigervnc python xorg-xwayland xorg-xwd xorg-xwininfo gsettings-desktop-schemas iproute2 sudo polkit dbus \
 && pacman -Scc --noconfirm \
 && systemd-sysusers && systemd-tmpfiles --create 2>/dev/null; glib-compile-schemas /usr/share/glib-2.0/schemas \
 && python -m venv /opt/ws && /opt/ws/bin/pip install --no-cache-dir websockify

RUN for l in en_US pl_PL de_DE es_ES fr_FR it_IT pt_BR uk_UA; do \
      sed -i "s/^#$l.UTF-8/$l.UTF-8/" /etc/locale.gen; done \
 && locale-gen

# Passwordless user with passwordless sudo/pkexec.
RUN useradd -m -G wheel -s /bin/bash cachy && passwd -d cachy \
 && echo '%wheel ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/nopasswd \
 && mkdir -p /etc/polkit-1/rules.d \
 && echo 'polkit.addRule(function(){ return polkit.Result.YES; });' > /etc/polkit-1/rules.d/00-allow-all.rules

# Containers lack CAP_SYS_NICE; the file capability would make exec fail with EPERM.
RUN setcap -r /usr/bin/kwin_wayland

# KWin's windowed (X11) backend opens 1024x768 by default; size it to the VNC screen.
RUN mv /usr/bin/kwin_wayland_wrapper /usr/bin/kwin_wayland_wrapper.real \
 && printf '#!/bin/sh\nexec /usr/bin/kwin_wayland_wrapper.real "$@" --width "${SCREEN_W:-1600}" --height "${SCREEN_H:-900}"\n' > /usr/bin/kwin_wayland_wrapper \
 && chmod +x /usr/bin/kwin_wayland_wrapper

COPY novnc /opt/novnc
COPY start.sh /start.sh
EXPOSE 6080
CMD ["/start.sh"]
