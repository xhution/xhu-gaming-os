#!/bin/bash
# xhu gaming OS – hård rensning: bort med allt som inte behövs för spel.
# Bluetooth behålls (handkontroller och hörlurar).
# Ångra en tjänst på en installerad dator: sudo systemctl unmask <tjänst>
set -uo pipefail

echo "==> Tar bort program som inte behövs för spel"
REMOVE_PKGS=(
  # Skrivare
  cups cups-filters cups-browsed cups-pk-helper hplip hplip-libs system-config-printer-udev print-manager
  # Android-appar
  waydroid waydroid-selinux
  # SSH-server (klienten ssh finns kvar)
  openssh-server
  # Mobilt bredband
  ModemManager
  # KDE Connect, skrivbordsdelning, fjärrskrivbord
  kdeconnectd kde-connect kde-connect-libs krfb krdp
  # Felrapportering och supportverktyg
  abrt abrt-cli abrt-desktop sos
  # iSCSI, NFS (smartkortsstödet pcsc-lite behövs av startsystemet – bara tjänsten stängs av)
  iscsi-initiator-utils nfs-utils
  # Diskövervakning och RAID-övervakning
  smartmontools mdadm
)
for p in "${REMOVE_PKGS[@]}"; do
  if rpm -q "$p" >/dev/null 2>&1; then
    if rpm -e --nodeps --noscripts "$p" >/dev/null 2>&1; then
      echo "  borttaget: $p"
    else
      echo "  VARNING: kunde inte ta bort $p"
    fi
  fi
done

echo "==> Stänger av bakgrundstjänster som inte behövs för spel"
MASK_UNITS=(
  cups.service cups.socket cups.path cups-browsed.service
  avahi-daemon.service avahi-daemon.socket
  ModemManager.service
  sshd.service sshd.socket
  waydroid-container.service
  geoclue.service
  iscsid.service iscsid.socket iscsi.service iscsi-onboot.service iscsi-starter.service
  nfs-client.target rpcbind.service rpcbind.socket
  pcscd.service pcscd.socket
  smartd.service mdmonitor.service raid-check.timer
  abrtd.service abrt-journal-core.service abrt-oops.service abrt-xorg.service
)
# tailscaled maskas inte längre – xhu Server slår på den för fjärråtkomst till servern
systemctl disable tailscaled.service >/dev/null 2>&1 || true
for u in "${MASK_UNITS[@]}"; do
  if [ -e "/usr/lib/systemd/system/$u" ] || [ -e "/etc/systemd/system/$u" ]; then
    systemctl mask "$u" >/dev/null 2>&1 && echo "  avstängd: $u"
  fi
done

# Ta bort menyposter som blivit kvar efter borttagna program
rm -f /usr/share/applications/*waydroid*.desktop /usr/share/applications/Waydroid.desktop 2>/dev/null || true
rm -f /etc/xdg/autostart/org.kde.kdeconnect.daemon.desktop 2>/dev/null || true
echo "==> Rensning klar"
exit 0
