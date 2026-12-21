#!/bin/bash
# Här sätter du din prägel på xhu gaming OS
set -ouex pipefail

# --- Namn på systemet ---
sed -i \
  -e 's/^NAME=.*/NAME="xhu gaming OS"/' \
  -e 's/^PRETTY_NAME=.*/PRETTY_NAME="xhu gaming OS"/' \
  -e 's|^HOME_URL=.*|HOME_URL="https://github.com/xhution/xhu-gaming-os"|' \
  /usr/lib/os-release
# Loggan i systeminfo (KDE Info Center, fastfetch m.fl.)
sed -i '/^LOGO=/d' /usr/lib/os-release
echo 'LOGO=xhu-gaming-os' >> /usr/lib/os-release

# --- Uppstartsskärm (Plymouth) ---
dnf5 install -y plymouth-plugin-script
plymouth-set-default-theme xhu
# Bygg om initramfs så att uppstartsskärmen syns direkt vid boot
KVER="$(ls /usr/lib/modules | sort -V | tail -n 1)"
dracut --no-hostonly --kver "$KVER" --reproducible --add ostree -f "/usr/lib/modules/$KVER/initramfs.img"
chmod 0600 "/usr/lib/modules/$KVER/initramfs.img"

# --- Extra program ---
dnf5 install -y htop

# Fler exempel (ta bort # för att aktivera):
# dnf5 install -y goverlay
# dnf5 remove -y firefox
# systemctl enable podman.socket
