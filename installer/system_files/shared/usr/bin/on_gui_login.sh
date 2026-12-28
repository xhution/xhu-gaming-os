#!/usr/bin/bash
# xhu gaming OS Live – kontroller och välkomstruta när live-skrivbordet startar
conky -c /usr/share/conky/conky.conf &

sv() { [[ "${LC_MESSAGES:-${LANG:-C}}" == sv* ]]; }
ICON=/usr/share/pixmaps/xhu-gaming-os.png
PRODUCT="xhu gaming OS"; [[ -f /etc/xhu-server-iso ]] && PRODUCT="xhu gaming server"

# 1. Gammalt BIOS-läge (CSM/Legacy) stöds inte
if [[ ! -d /sys/firmware/efi ]]; then
    if sv; then
        msg="$PRODUCT kräver UEFI.\n\nGå in i datorns UEFI/BIOS-inställningar, stäng av CSM/Legacy-läget och starta om."
        btn="Stäng av"
    else
        msg="$PRODUCT requires UEFI.\n\nOpen your UEFI/BIOS settings, disable CSM/Legacy mode and restart."
        btn="Shut down"
    fi
    yad --undecorated --on-top --timeout=0 --image="$ICON" --button="$btn:0" --text="$msg" || true
    systemctl poweroff || shutdown -h now || true
fi

# 2. För lite minne
mem_kb=$(awk '/^MemTotal/{print $2}' /proc/meminfo)
if [[ -n "$mem_kb" && "$mem_kb" -lt 5000000 ]]; then
    gb=$(awk '/^MemTotal/{printf "%.0f", $2/1024/1024}' /proc/meminfo)
    if sv; then
        msg="Du behöver <b>minst 8 GB minne</b> för att installera $PRODUCT.\n\nDatorn har ungefär $gb GB, så installationen misslyckas troligen."
        title="För lite minne"; b1="Fortsätt ändå"; b2="Stäng av"
    else
        msg="You need <b>at least 8 GB of memory</b> to install $PRODUCT.\n\nThis computer has about $gb GB, so the installation will probably fail."
        title="Not enough memory"; b1="Continue anyway"; b2="Shut down"
    fi
    yad --on-top --warning --image="$ICON" --title="$title" --text="$msg" --button="$b1:0" --button="$b2:1"
    [[ $? -eq 1 ]] && { systemctl poweroff || shutdown -h now; }
fi

# 3. En annan Linux-starthanterare finns på disken
efi="c12a7328-f81f-11d2-ba4b-00a0c93ec93b"
for device in $(lsblk -o PATH -nQ 'PARTTYPE=="'$efi'"' 2>/dev/null || true); do
    found=$(sudo unshare -m sh -c '
        mnt=$(mktemp -d)
        mount -o ro "'"$device"'" "$mnt" 2>/dev/null || exit 0
        for dir in "$mnt"/EFI/*; do
            [ -d "$dir" ] || continue
            base=$(basename "$dir" | tr "[:upper:]" "[:lower:]")
            case "$base" in fedora|boot|microsoft) continue ;; esac
            ls "$dir"/grub*.efi >/dev/null 2>&1 && echo "${dir#$mnt}"
        done
        umount "$mnt"; rmdir "$mnt"' 2>/dev/null || true)
    [[ -n "$found" ]] || continue
    if sv; then
        msg="En annan Linux-starthanterare finns på <b>$device</b> ($found).\n\nxhu gaming OS kan inte dela starthanterare med en annan Linux.\nInstallera på en annan disk, eller låt installationen radera hela disken."
        title="Annan Linux hittad"
    else
        msg="Another Linux boot loader was found on <b>$device</b> ($found).\n\nxhu gaming OS cannot share a boot loader with another Linux.\nInstall to another disk, or let the installer erase the whole disk."
        title="Other Linux found"
    fi
    yad --image=dialog-warning --button=OK --title="$title" --text="$msg"
done

# 4. Rätt version för grafikkortet
image_name=$(sudo podman images --format '{{ index .Names 0 }}' 'xhu-gaming-os*' 2>/dev/null | head -n1)
if [[ ! -f /etc/xhu-server-iso ]] && lspci -nn | grep -E '\[03' | grep -qi nvidia && [[ "$image_name" != *-nvidia* ]]; then
    if sv; then
        msg="Datorn har ett <b>Nvidia-grafikkort</b>, men det här är AMD/Intel-versionen av xhu gaming OS.\n\nLadda hellre ner <b>xhu-gaming-os-nvidia</b>, annars får du sämre prestanda i spel."
        b1="Installera ändå"; b2="Stäng av"
    else
        msg="This computer has an <b>Nvidia graphics card</b>, but this is the AMD/Intel version of xhu gaming OS.\n\nPlease download <b>xhu-gaming-os-nvidia</b> instead for proper gaming performance."
        b1="Install anyway"; b2="Shut down"
    fi
    yad --on-top --warning --image="$ICON" --title="$PRODUCT" --text="$msg" --button="$b1:0" --button="$b2:1"
    [[ $? -eq 1 ]] && { systemctl poweroff || shutdown -h now; }
fi

# 5. Välkommen
if [[ -f /etc/xhu-server-iso ]]; then
    # server-USB:n: installerar xhu gaming server
    if sv; then
        text="<span size='x-large'><b>Välkommen till xhu gaming server</b></span>\n\nDen här USB-stickan gör datorn till en <b>xhu gaming server</b>.\nServern finns redan på stickan – inget internet behövs.\n"
        t="Välkommen"; bi="Installera xhu gaming server"; br="Återställ starthanteraren"; bc="Stäng"
    else
        text="<span size='x-large'><b>Welcome to xhu gaming server</b></span>\n\nThis USB stick turns the computer into an <b>xhu gaming server</b>.\nThe server is already on the stick – no internet needed.\n"
        t="Welcome"; bi="Install xhu gaming server"; br="Restore boot loader"; bc="Close"
    fi
    while true; do
        yad --no-escape --on-top --center --image="$ICON" --text-align=center --buttons-layout=center \
            --title="$t" --text="$text" \
            --button="$bi:10" --button="$br:20" --button="$bc:0"
        case $? in
            10) /usr/bin/xhu-server-install & disown $!; break ;;
            20) /usr/bin/bootloader_restore & disown $!; break ;;
            0) break ;;
        esac
    done
    exit 0
fi
if sv; then
    text="<span size='x-large'><b>Välkommen till xhu gaming OS</b></span>\n\nDet här är live-versionen. Den är till för att <b>installera</b> och felsöka –\nspel körs inte här, och prestandan är inte den riktiga.\n"
    t="Välkommen"; bi="Installera xhu gaming OS"; br="Återställ starthanteraren"; bc="Stäng"
else
    text="<span size='x-large'><b>Welcome to xhu gaming OS</b></span>\n\nThis is the live version. It is for <b>installing</b> and troubleshooting –\ngames do not run here, and performance is not representative.\n"
    t="Welcome"; bi="Install xhu gaming OS"; br="Restore boot loader"; bc="Close"
fi
while true; do
    yad --no-escape --on-top --center --image="$ICON" --text-align=center --buttons-layout=center \
        --title="$t" --text="$text" \
        --button="$bi:10" --button="$br:20" --button="$bc:0"
    case $? in
        10) liveinst & disown $!; break ;;
        20) /usr/bin/bootloader_restore & disown $!; break ;;
        0) break ;;
    esac
done
