#!/bin/bash
# Runs inside a privileged cachyos/cachyos-v3 container with the target disk mounted at /mnt (ESP at /mnt/boot).
# Installs CachyOS + KDE Plasma: passwordless autologin user, language picked at boot via QEMU fw_cfg.
set -euxo pipefail

sed -i '/^NoExtract/d' /etc/pacman.conf
pacman -Sy --noconfirm arch-install-scripts

# Host keyring (has CachyOS keys) verifies packages; no -K so it's reused.
pacstrap -C /etc/pacman.conf /mnt \
  base linux-cachyos mkinitcpio sudo nano \
  cachyos-keyring cachyos-mirrorlist cachyos-v3-mirrorlist archlinux-keyring \
  cachyos-settings cachyos-hello cachyos-kde-settings cachyos-packageinstaller cachyos-fish-config fish paru \
  plasma-desktop sddm sddm-kcm kscreen kinfocenter plasma-systemmonitor plasma-nm plasma-pa \
  konsole dolphin kate ark spectacle gwenview breeze-gtk kde-gtk-config xdg-desktop-portal-kde \
  networkmanager pipewire pipewire-pulse wireplumber mesa \
  firefox noto-fonts noto-fonts-emoji
cp /etc/pacman.conf /mnt/etc/pacman.conf
# Labels, not genfstab: it would record the build host's loop device and swapfile.
printf 'LABEL=cachyos / ext4 rw,relatime 0 1\nLABEL=ESP /boot vfat rw,relatime,fmask=0077,dmask=0077 0 2\n' > /mnt/etc/fstab

install -m755 /vm/cachy-lang /mnt/usr/local/bin/cachy-lang
install -m644 /vm/cachy-lang.service /mnt/etc/systemd/system/cachy-lang.service

arch-chroot /mnt /bin/bash -euxo pipefail <<'EOF'
pacman-key --init && pacman-key --populate archlinux cachyos
for l in en_US pl_PL de_DE es_ES fr_FR it_IT pt_BR uk_UA; do sed -i "s/^#$l.UTF-8/$l.UTF-8/" /etc/locale.gen; done
locale-gen
echo LANG=en_US.UTF-8 > /etc/locale.conf
ln -sf /usr/share/zoneinfo/UTC /etc/localtime
echo cachyos > /etc/hostname
echo qemu_fw_cfg > /etc/modules-load.d/fw_cfg.conf

useradd -m -G wheel -s /usr/bin/fish cachy
passwd -d cachy
echo '%wheel ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/nopasswd
echo 'polkit.addRule(function(a, s){ if (s.isInGroup("wheel")) return polkit.Result.YES; });' > /etc/polkit-1/rules.d/00-wheel-nopasswd.rules
mkdir -p /etc/sddm.conf.d
printf '[Autologin]\nUser=cachy\nSession=plasma\nRelogin=true\n' > /etc/sddm.conf.d/autologin.conf
mkdir -p /home/cachy/.config
printf '[Daemon]\nAutolock=false\nLockOnResume=false\n' > /home/cachy/.config/kscreenlockerrc
chown -R cachy:cachy /home/cachy
systemctl enable NetworkManager sddm cachy-lang

# Generic initramfs (the build host's hardware is irrelevant).
sed -i 's/^HOOKS=.*/HOOKS=(base udev modconf kms keyboard keymap block filesystems fsck)/; s/^MODULES=.*/MODULES=(virtio_pci virtio_blk virtio_gpu)/' /etc/mkinitcpio.conf
mkinitcpio -P

bootctl --esp-path=/boot --no-variables install
printf 'default cachyos.conf\ntimeout 0\n' > /boot/loader/loader.conf
printf 'title CachyOS\nlinux /vmlinuz-linux-cachyos\ninitrd /initramfs-linux-cachyos.img\noptions root=LABEL=cachyos rw quiet splash video=Virtual-1:1600x900\n' > /boot/loader/entries/cachyos.conf
pacman -Scc --noconfirm
EOF
