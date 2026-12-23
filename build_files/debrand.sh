#!/bin/bash
# xhu gaming OS – tar bort synliga spår av Bazzite: namn, logotyper, bakgrunder,
# menyposter, terminalhälsning och systeminformation. Allt ska heta xhu.
set -uo pipefail
LOGO_PNG=/usr/share/icons/hicolor/256x256/apps/xhu-gaming-os.png
REPO_URL="https://github.com/xhution/xhu-gaming-os"

echo "==> Systemnamn (os-release)"
# shellcheck disable=SC1091
. /usr/lib/os-release
set_os() { # set_os NYCKEL VÄRDE
  if grep -q "^$1=" /usr/lib/os-release; then
    sed -i "s|^$1=.*|$1=\"$2\"|" /usr/lib/os-release
  else
    echo "$1=\"$2\"" >> /usr/lib/os-release
  fi
}
set_os NAME "xhu gaming OS"
set_os PRETTY_NAME "xhu gaming OS"
set_os ID "xhu-gaming-os"
set_os ID_LIKE "fedora"
set_os VARIANT "xhu gaming OS"
set_os VARIANT_ID "xhu-gaming-os"
set_os LOGO "xhu-gaming-os"
set_os ANSI_COLOR "0;38;2;191;255;0"
set_os CPE_NAME "cpe:/o:xhution:xhu-gaming-os:${VERSION_ID:-0}"
set_os DEFAULT_HOSTNAME "xhu"
set_os HOME_URL "$REPO_URL"
set_os DOCUMENTATION_URL "$REPO_URL#readme"
set_os SUPPORT_URL "$REPO_URL/issues"
set_os BUG_REPORT_URL "$REPO_URL/issues"
set_os BOOTLOADER_NAME "xhu gaming OS"
set_os IMAGE_ID "xhu-gaming-os-${OSTREE_VERSION:-${VERSION_ID:-0}}"
sed -i 's/Bazzite/xhu gaming OS/g; s/bazzite/xhu-gaming-os/g' /usr/lib/os-release
echo "xhu gaming OS release ${VERSION_ID:-} " > /etc/system-release
cat /usr/lib/os-release

echo "==> Avbildningsinfo"
INFO=/usr/share/ublue-os/image-info.json
if [ -f "$INFO" ]; then
  python3 - "$INFO" <<'EOF'
import json, sys
p = sys.argv[1]
d = json.load(open(p))
flavor = d.get("image-flavor", "")
name = "xhu-gaming-os" + ("-nvidia" if "nvidia" in (flavor or "") or "nvidia" in d.get("image-name", "") else "")
d["image-name"] = name
d["image-vendor"] = "xhution"
d["image-ref"] = f"ostree-unverified-registry:ghcr.io/xhution/{name}"
json.dump(d, open(p, "w"), indent=2)
print(d)
EOF
fi

echo "==> Terminalhälsning"
mkdir -p /usr/share/ublue-os/motd
cp /usr/share/xhu-gaming-os/motd/template.md /usr/share/ublue-os/motd/template.md
cp /usr/share/xhu-gaming-os/motd/template.md /usr/share/ublue-os/motd/template.sv.md
rm -rf /usr/share/ublue-os/motd/tips 2>/dev/null || true
# Status för xhu-apparna i hälsningen
if [ -f /usr/share/ublue-os/motd/env.sh ] && ! grep -q MOTD_XHU_STATUS /usr/share/ublue-os/motd/env.sh; then
  echo 'export MOTD_XHU_STATUS="$(/usr/bin/xhu-status --markdown 2>/dev/null)"' >> /usr/share/ublue-os/motd/env.sh
fi
python3 "$(dirname "$0")/motd-recolor.py" /usr/share/ublue-os/motd/themes || true

echo "==> fastfetch"
FF_DIR=/usr/share/ublue-os/bazzite
if [ -d "$FF_DIR" ]; then
  cat > "$FF_DIR/logo.txt" <<'EOF'
$1      ██╗  ██╗ ██████╗
$1      ╚██╗██╔╝██╔════╝
$1       ╚███╔╝ ██║  ███╗
$1       ██╔██╗ ██║   ██║
$1      ██╔╝ ██╗╚██████╔╝
$1      ╚═╝  ╚═╝ ╚═════╝
$2       X H U  G A M I N G
EOF
  sed -i 's/Bazzite/xhu gaming OS/g' "$FF_DIR"/*.jsonc 2>/dev/null || true
fi
[ -f /usr/libexec/bazzite-bling-fastfetch ] && printf '#!/bin/sh\necho "38;2;191;255;0"\n' > /usr/libexec/bazzite-bling-fastfetch

echo "==> Bazzites egna appar tas bort"
for f in /usr/share/applications/*.desktop; do
  b="$(basename "$f")"
  case "$b" in
    bazzite-documentation.desktop|discourse.desktop|bbrew.desktop|yafti.desktop|*bazzite-portal*|\
    *bazzite-updater*|*bazzite-buddy*|waydroid*.desktop|bazzite-announcement*|*ublue-discourse*)
      echo "  tar bort: $b"; rm -f "$f" ;;
  esac
done
rm -f /etc/xdg/autostart/*bazzite* /etc/skel/.config/autostart/*bazzite* 2>/dev/null || true
# xhu Portal bygger sina programlistor på Bazzite Portals lista – spara den innan paketet tas bort
mkdir -p /usr/share/xhu-gaming-os
[ -f /usr/share/yafti/yafti.yml ] && cp -f /usr/share/yafti/yafti.yml /usr/share/xhu-gaming-os/portal.yml
rm -rf /usr/share/ublue-os/docs 2>/dev/null || true
for pkg in yafti bazzite-updater bazzite-portal; do
  rpm -q "$pkg" >/dev/null 2>&1 && { rpm -e --nodeps --noscripts "$pkg" && echo "  avinstallerade $pkg"; } || true
done

echo "==> Om systemet (KDE Info Center / Välkomstcenter)"
mkdir -p /etc/xdg
cat > /etc/xdg/kcm-about-distrorc <<'EOF'
[General]
LogoPath=/usr/share/pixmaps/xhu-gaming-os.png
Name=xhu gaming OS
Website=https://github.com/xhution/xhu-gaming-os
Variant=Gaming Edition
EOF

echo "==> Texter: Bazzite/Universal Blue → xhu gaming OS"
# Menytexter (Name/Comment/GenericName/Keywords) i synliga program
for f in /usr/share/applications/*.desktop /etc/xdg/autostart/*.desktop; do
  [ -f "$f" ] && sed -i -E '/^(Name|GenericName|Comment|Keywords)(\[[^]]*\])?=/ { s/Bazzite/xhu gaming OS/g; s/Universal Blue/xhu gaming OS/g }' "$f"
done
# Lösenordsrutor (polkit) – bara text med stor bokstav, åtgärds-id:n (org.bazzite…) lämnas
for f in /usr/share/polkit-1/actions/*.policy; do
  [ -f "$f" ] && sed -i -E '/action id=/! s/Bazzite/xhu gaming OS/g' "$f"
done
# ujust-listan: beskrivningar och grupper
for f in /usr/share/ublue-os/just/*.just /usr/share/ublue-os/justfile; do
  [ -f "$f" ] && sed -i -E '/^\s*(#|\[group)/ { s/Bazzite/xhu/g; s/bazzite/xhu/g; s/Universal Blue/xhu/g }' "$f"
done

echo "==> Autostart och menyposter"
rm -f /etc/skel/.config/autostart/bazzite-portal.desktop \
      /etc/xdg/autostart/bazzite-announcement.desktop 2>/dev/null || true
for f in /usr/share/applications/*.desktop; do
  case "$(basename "$f")" in xhu-*|bazzite-steam-bpm.desktop) continue ;; esac
  if grep -qiE '^Name(\[[^]]*\])?=.*bazzite' "$f" || [[ "$(basename "$f")" == *bazzite* ]]; then
    echo "  döljer: $(basename "$f")"
    sed -i '/^NoDisplay=/d' "$f"
    sed -i '0,/^\[Desktop Entry\]/s//[Desktop Entry]\nNoDisplay=true/' "$f"
  fi
done
# Sessionsnamn på inloggningsskärmen
for f in /usr/share/wayland-sessions/*.desktop /usr/share/xsessions/*.desktop; do
  [ -f "$f" ] && sed -i -E '/^Name/ s/Bazzite/xhu gaming OS/g' "$f"
done

echo "==> Bakgrundsbilder"
find /usr/share/wallpapers /usr/share/backgrounds -maxdepth 1 \
  \( -iname '*bazzite*' -o -iname 'convergence*' -o -iname 'ublue*' \) -print -exec rm -rf {} + 2>/dev/null || true

echo "==> Logotyper"
python3 - "$LOGO_PNG" <<'EOF'
import base64, glob, os, sys
logo = sys.argv[1]
data = base64.b64encode(open(logo, "rb").read()).decode()
svg = ('<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" '
       'width="256" height="256" viewBox="0 0 256 256">'
       f'<image width="256" height="256" xlink:href="data:image/png;base64,{data}"/></svg>')
pats = ["*bazzite*", "distributor-logo*", "start-here*", "fedora-logo*", "fedora_logo*", "system-logo*",
        "ublue-logo*", "universal-blue*", "org.fedoraproject.AnacondaInstaller*", "watermark.png"]
done = 0
for root in ("/usr/share/icons", "/usr/share/pixmaps", "/usr/share/ublue-os/bazzite",
             "/usr/share/plymouth/themes/spinner", "/usr/share/plymouth/themes/bgrt"):
    for pat in pats:
        for f in glob.glob(f"{root}/**/{pat}", recursive=True):
            if os.path.islink(f) or not os.path.isfile(f):
                continue
            if f.endswith(".svg"):
                open(f, "w").write(svg); done += 1
            elif f.endswith(".png"):
                # skala om med Qt om det finns, annars kopiera rakt av
                try:
                    from PyQt6.QtGui import QImage
                    from PyQt6.QtCore import Qt
                    img = QImage(f)
                    size = img.size() if not img.isNull() else None
                    src = QImage(logo)
                    if size and size.width() > 0:
                        src = src.scaled(size.width(), size.height(), Qt.AspectRatioMode.KeepAspectRatio,
                                         Qt.TransformationMode.SmoothTransformation)
                    src.save(f, "PNG")
                except Exception:
                    open(f, "wb").write(open(logo, "rb").read())
                done += 1
print(f"  bytte {done} logotypfiler")
EOF
gtk-update-icon-cache -f /usr/share/icons/hicolor 2>/dev/null || true

echo "==> Kvar med 'Bazzite' i menynamn (ska vara tomt):"
grep -liE '^Name=.*bazzite' /usr/share/applications/*.desktop 2>/dev/null | while read -r f; do grep -q '^NoDisplay=true' "$f" || echo "  $f"; done
echo "==> GRANSKNING: synliga program i menyn"
for f in /usr/share/applications/*.desktop; do
  grep -q '^NoDisplay=true' "$f" && continue
  grep -q '^Hidden=true' "$f" && continue
  printf '  %-55s %s\n' "$(basename "$f")" "$(grep -m1 '^Name=' "$f" | cut -d= -f2-)"
done
echo "==> GRANSKNING: kvarvarande 'Bazzite' i användarsynliga filer"
grep -rIl 'Bazzite' /usr/share/applications /etc/xdg /usr/share/plasma /usr/share/polkit-1/actions \
  /usr/share/ublue-os/motd /etc/skel 2>/dev/null | head -40 | sed 's/^/  /'
echo "==> xhu Portal-lista: $(ls -la /usr/share/xhu-gaming-os/portal.yml 2>/dev/null || echo SAKNAS)"
echo "==> GRANSKNING: bildfiler med bazzite i namnet"
find /usr/share -iname '*bazzite*' \( -name '*.png' -o -name '*.svg' -o -name '*.jpg' \) 2>/dev/null | head -20 | sed 's/^/  /'
echo "==> Avbrandning klar"
exit 0
