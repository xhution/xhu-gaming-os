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
# xhu Server: hitta servern i hemnätverket (mDNS)
dnf5 install -y avahi-tools || echo "VARNING: avahi-tools saknas – xhu Server får skriva adressen själv"
# serverns delade mappar som en vanlig mapp (~/xhu-server) i alla program
dnf5 install -y fuse-sshfs || echo "VARNING: sshfs saknas – serverns mappar nås via sftp:// i Dolphin"
dnf5 install -y rsms-inter-fonts || echo "VARNING: Inter-typsnittet kunde inte installeras – guiden använder systemets typsnitt" 
mkdir -p /usr/share/ublue-os/just
cat /usr/share/xhu-gaming-os/xhu.just >> /usr/share/ublue-os/just/60-custom.just

# --- Utseende: färgschema, ikoner, inloggningsskärm ---
chmod 0755 /usr/bin/xhu-theme-apply /usr/bin/xhu-ai-ui /usr/bin/xhu-status /usr/bin/xhu-clipd /usr/bin/xhu-clip-mark /usr/bin/xhu-clip-session /usr/bin/xhu-youtube /usr/bin/xhu-toggle /usr/bin/xhu-coach /usr/bin/xhu-pt /usr/bin/xhu-klipp /usr/bin/xhu-overlay /usr/bin/xhu-tune /usr/bin/xhu-capture-stop /usr/bin/xhu-stream-brb /usr/bin/xhu-windows /usr/libexec/xhu-windows-boot /usr/bin/xhu-gaming-mode /usr/bin/xhu-game-profiles /usr/bin/xhu-cs2-server /usr/libexec/xhu-autologin /usr/libexec/xhu-chat-setup /usr/bin/xhu-theme /usr/bin/xhu-remote /usr/bin/xhu-disks /usr/libexec/xhu-disks-helper /usr/libexec/xhu-wallpaper-watch /usr/bin/xhu-server /usr/bin/xhu-server-install
gtk-update-icon-cache -f /usr/share/icons/hicolor 2>/dev/null || true
echo "Inloggning – installerat: $(rpm -q sddm plasma-login-manager 2>/dev/null | tr '\n' ' ')"
ls /usr/share/sddm/themes 2>/dev/null || true
grep -rh "^Current=" /etc/sddm.conf /etc/sddm.conf.d /usr/lib/sddm/sddm.conf.d 2>/dev/null || true
# Inloggningsskärmen: Plasma Login Manager (Bazzite på Plasma 6.6+), annars SDDM
LOGIN_BG="file:///usr/share/xhu-gaming-os/login/login-1920x1080.png"
if rpm -q plasma-login-manager >/dev/null 2>&1; then
  # Bakgrunden måste ligga i /etc/plasmalogin.conf (filer i plasmalogin.conf.d ignoreras för bakgrund)
  touch /etc/plasmalogin.conf
  if command -v kwriteconfig6 >/dev/null; then
    kwriteconfig6 --file /etc/plasmalogin.conf --group Greeter --key WallpaperPluginId org.kde.image
    kwriteconfig6 --file /etc/plasmalogin.conf --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "$LOGIN_BG"
  else
    printf '\n[Greeter]\nWallpaperPluginId=org.kde.image\n\n[Greeter][Wallpaper][org.kde.image][General]\nImage=%s\n' "$LOGIN_BG" >> /etc/plasmalogin.conf
  fi
  echo "Plasma Login Manager – /etc/plasmalogin.conf:"; cat /etc/plasmalogin.conf
  # Sätts även vid varje uppstart, ifall datorn har en egen äldre plasmalogin.conf
  chmod 0755 /usr/libexec/xhu-login-theme
  systemctl enable xhu-login-theme.service
elif [ -d /usr/share/sddm/themes/breeze ]; then
  mkdir -p /etc/sddm.conf.d
  printf '[Theme]\nCurrent=breeze\n' > /etc/sddm.conf.d/zz-xhu.conf
  printf '[General]\ntype=image\nbackground=/usr/share/xhu-gaming-os/login/login-1920x1080.png\n' \
    > /usr/share/sddm/themes/breeze/theme.conf.user
else
  echo "VARNING: okänd inloggningshanterare – inloggningsskärmen är oförändrad"
fi

# --- Inspelning och streaming: gpu-screen-recorder ---
if ! rpm -q gpu-screen-recorder >/dev/null 2>&1; then
  FV="$(rpm -E %fedora)"
  REPO=/etc/yum.repos.d/xhu-gsr.repo
  if curl -fsSL -o "$REPO" "https://copr.fedorainfracloud.org/coprs/brycensranch/gpu-screen-recorder-git/repo/fedora-${FV}/brycensranch-gpu-screen-recorder-git-fedora-${FV}.repo"; then
    dnf5 install -y gpu-screen-recorder || echo "VARNING: gpu-screen-recorder kunde inte installeras"
    rm -f "$REPO"
  else
    echo "VARNING: hittade inget gpu-screen-recorder-förråd för Fedora ${FV}"
  fi
fi
if [ -x /usr/bin/gsr-kms-server ]; then
  setcap cap_sys_admin+ep /usr/bin/gsr-kms-server || echo "VARNING: setcap på gsr-kms-server misslyckades"
fi
rpm -q gpu-screen-recorder || true

# --- Spelvakten (pausar AI, startar inspelning/streaming när ett spel startar) ---
chmod 0755 /usr/bin/xhu-ai /usr/bin/xhu-gamewatch /usr/bin/xhu-ai-start /usr/bin/xhu-ai-stop /usr/bin/xhu-capture-setup /usr/bin/xhu-desktop-icons
systemctl --global enable xhu-gamewatch.service
# Autoklipp: tar emot kills från CS2 och klipper efter spelet (behöver ffmpeg)
systemctl --global enable xhu-clipd.service
systemctl --global enable xhu-pt.service
systemctl --global enable xhu-chat-setup.service
systemctl --global enable xhu-wallpaper-watch.service
systemctl --global enable xhu-server-link.service
# xhu Server hittar servern direkt via mDNS (xhu-server.local)
systemctl enable avahi-daemon.service || true
dnf5 install -y python3-qrcode || true   # QR-koden i xhu Mobil
# Startmenyn (GRUB) i xhu-stil + Windows i listan
chmod 0755 /usr/libexec/xhu-grub-theme
rpm -q os-prober >/dev/null 2>&1 || dnf5 install -y os-prober || true
rpm -q efibootmgr >/dev/null 2>&1 || dnf5 install -y efibootmgr || true   # Windows-bryggan
systemctl enable xhu-grub-theme.service
command -v ffmpeg >/dev/null || dnf5 install -y ffmpeg || dnf5 install -y ffmpeg-free || true
echo "ffmpeg: $(command -v ffmpeg || echo saknas)"

# --- xhu Updater ersätter Bazzites uppdaterare i menyn ---
chmod 0755 /usr/bin/xhu-updater
for f in /usr/share/applications/*.desktop; do
  case "$(basename "$f")" in xhu-*) continue ;; esac
  if grep -qiE '^Exec=.*(ujust update|uupd|topgrade|ublue-update|bazzite-update)' "$f" || \
     grep -qiE '^Name=.*(Bazzite.*Update|System Update|Systemuppdatering)' "$f"; then
    echo "  döljer Bazzites uppdaterare: $(basename "$f")"
    sed -i '/^NoDisplay=/d' "$f"
    sed -i '0,/^\[Desktop Entry\]/s//[Desktop Entry]\nNoDisplay=true/' "$f"
  fi
done

# --- xhu Portal ersätter Bazzite Portal ---
chmod 0755 /usr/bin/xhu-portal
dnf5 install -y python3-pyyaml || true

# --- Hård rensning ---
bash "$(dirname "$0")/debloat.sh"

# --- Inga spår av Bazzite: bara xhu ---
bash "$(dirname "$0")/debrand.sh"

# --- Extra program ---
dnf5 install -y htop

# Fler exempel (ta bort # för att aktivera):
# dnf5 install -y goverlay
# dnf5 remove -y firefox
# systemctl enable podman.socket
