#!/bin/bash
# Codespace runtime: keeps a fresh CachyOS VM reachable at :6080 (noVNC).
# A tab counts as open while websockify holds a VNC session (dport 5900); HTTP keep-alives on 6080 linger.
# -snapshot discards every disk write when QEMU exits; QEMU is restarted GRACE s after the last tab closes.
GRACE=${GRACE:-120}
chmod 666 /dev/kvm
websockify --web /vm/web 6080 127.0.0.1:5900 >/tmp/websockify.log 2>&1 &
while true; do
  cp /usr/share/OVMF/OVMF_VARS_4M.fd /tmp/vars.fd
  qemu-system-x86_64 -enable-kvm -machine q35 -cpu host -smp "$(nproc)" -m 10G \
    -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd \
    -drive if=pflash,format=raw,file=/tmp/vars.fd \
    -drive file=/vm/cachyos.qcow2,if=virtio,snapshot=on \
    -device virtio-vga -device qemu-xhci -device usb-tablet -nic user,model=virtio-net-pci \
    -fw_cfg name=opt/cachy.lang,string="${CACHY_LANG:-en_US}" \
    -display none -vnc 127.0.0.1:0 &
  Q=$! seen=0 idle=0
  while kill -0 $Q 2>/dev/null; do
    sleep 5
    if [ -n "$(ss -Htn state established '( dport = :5900 )')" ]; then seen=1 idle=0
    elif [ $seen = 1 ]; then idle=$((idle + 5)); [ $idle -ge "$GRACE" ] && { echo "tab closed, resetting VM"; kill $Q 2>/dev/null; }
    fi
  done
  wait $Q
done
