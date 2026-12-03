#!/bin/bash
# Runs inside the Codespace: keeps a fresh CachyOS desktop container running on :6080.
# Every container is started from the clean image (--rm), so anything installed is gone after a reset.
IMG=ghcr.io/majeranximi/cachyos-try:latest
until docker info >/dev/null 2>&1; do sleep 1; done
docker rm -f cachy >/dev/null 2>&1
docker pull -q $IMG
pkill -f "cachy-loop" 2>/dev/null
nohup bash -c "exec -a cachy-loop bash -c 'while true; do docker run --rm --name cachy -p 6080:6080 --shm-size=2g -e CACHY_LANG=$CACHY_LANG $IMG; sleep 1; done'" >/tmp/cachy.log 2>&1 &
