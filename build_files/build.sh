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

# --- Lokal AI: verktyg och ujust-kommandon ---
chmod 0755 /usr/bin/xhu-ai-setup /usr/bin/xhu-claude-code-setup /usr/bin/xhu-firstrun /usr/bin/xhu-ollama /usr/bin/xhu-ai-installer
# Den grafiska installationsguiden (Qt) + typsnittet Inter
dnf5 install -y python3-pyqt6
dnf5 install -y rsms-inter-fonts || echo "VARNING: Inter-typsnittet kunde inte installeras – guiden använder systemets typsnitt" 
mkdir -p /usr/share/ublue-os/just
cat /usr/share/xhu-gaming-os/xhu.just >> /usr/share/ublue-os/just/60-custom.just

# --- Extra program ---
dnf5 install -y htop

# Fler exempel (ta bort # för att aktivera):
# dnf5 install -y goverlay
# dnf5 remove -y firefox
# systemctl enable podman.socket
