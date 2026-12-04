# Codespace image: QEMU + noVNC + the prebuilt CachyOS disk.
FROM ubuntu:26.04
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      qemu-system-x86 ovmf websockify iproute2 ca-certificates git \
 && rm -rf /var/lib/apt/lists/*
COPY cachyos.qcow2 /vm/cachyos.qcow2
COPY web /vm/web
COPY run.sh /vm/run.sh
CMD ["/vm/run.sh"]
