#!/bin/bash

set -euo pipefail

ICPC_IMAGE="${1:-unset}"

# Usage: https://github.com/DOMjudge/domjudge/blob/main/misc-tools/dj_make_chroot.in#L58-L87
if [ "$ICPC_IMAGE" != "" ]; then
  /opt/domjudge/judgehost/bin/dj_make_chroot
else
  /opt/domjudge/judgehost/bin/dj_make_chroot -m "https://sysopspackages.icpc.global/ubuntu/resolute" -D ubuntu -R resolute
  for image in $(curl https://image.icpc.global/icpc2027/ImageBuildInstructions.html | grep img.gz); do
    if wget "https://image.icpc.global/icpc2027/$image" -eq 0; then
      gzip -d < "$image" > icpc.img
      offset=$(fdisk -l icpc.img | awk '$1 == "icpc.img4" {print $2 * 512}')
      sudo mount icpc.img /mnt/ -o loop,offset="$offset"
      for i in kotlinc pypy3.11-v7.3.23-linux64; do
        cp -R "/mnt/opt/$i" /chroot/domjudge/usr/lib/
      done
      for i in kotlin kotlinc; do
        ln -s "/usr/lib/kotlinc/bin/$i" "/chroot/domjudge/usr/local/bin/$i"
      done
      ln -s /usr/lib/pypy3.11-v7.3.23-linux64/bin/pypy3 "/chroot/domjudge/usr/local/bin/$i"
    fi
  done
fi

cd /
echo "[..] Compressing chroot"
tar -czpf /chroot.tar.gz --exclude=/chroot/tmp --exclude=/chroot/proc --exclude=/chroot/sys --exclude=/chroot/mnt --exclude=/chroot/media --exclude=/chroot/dev --one-file-system /chroot
echo "[..] Compressing judge"
tar -czpf /judgehost.tar.gz /opt/domjudge/judgehost
