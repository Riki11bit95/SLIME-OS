#!/bin/bash
# Costruisce la ISO della tua distribuzione basata su Arch. Esegui su Arch: sudo ./build-iso.sh
# Per cambiare nome:  sudo NAME=AltroNome ./build-iso.sh
set -euo pipefail
[ "$EUID" -eq 0 ] || { echo "Servono i privilegi di root (sudo)"; exit 1; }
NAME="${NAME:-SlimeOS}"; ID="$(echo "$NAME" | tr 'A-Z ' 'a-z-')"
HERE="$(cd "$(dirname "$0")" && pwd)"; P=/var/tmp/${ID}-profile; W=/var/tmp/${ID}-work
pacman -S --needed --noconfirm archiso
rm -rf "$P" "$W"; cp -r /usr/share/archiso/configs/releng "$P"
for pkg in caddy nftables wireguard-tools fail2ban python nano gptfdisk; do
  grep -qx "$pkg" "$P/packages.x86_64" || echo "$pkg" >> "$P/packages.x86_64"
done
A="$P/airootfs"
chmod +x "$HERE"/airootfs/usr/local/bin/* "$HERE"/airootfs/etc/skel/Desktop/* "$HERE"/airootfs/usr/share/applications/*.desktop
cp -a "$HERE/airootfs/." "$A/"                       # sistema (live + installato)
mkdir -p "$A/etc/systemd/system/multi-user.target.wants"   # servizi attivi al boot della ISO
for s in nftables caddy; do ln -sf /usr/lib/systemd/system/$s.service "$A/etc/systemd/system/multi-user.target.wants/$s.service"; done
ln -sf /etc/systemd/system/hostctl-gui.service "$A/etc/systemd/system/multi-user.target.wants/hostctl-gui.service"
install -Dm755 "$HERE/live/slimeos-install" "$A/usr/local/bin/slimeos-install"
mkdir -p "$A/opt/os-overlay"; cp -a "$HERE/airootfs/." "$A/opt/os-overlay/"   # copiato sul disco dall'installatore
# --- identità della distribuzione ---
for R in "$A" "$A/opt/os-overlay"; do
  mkdir -p "$R/etc"; rm -f "$R/etc/os-release"
  cat > "$R/etc/os-release" <<EOT
NAME="$NAME"
PRETTY_NAME="$NAME (basato su Arch Linux)"
ID=$ID
ID_LIKE=arch
BUILD_ID=rolling
ANSI_COLOR="38;2;76;199;154"
EOT
  printf '%s\n' "$NAME" > "$R/etc/hostname"
  printf '%s - \\n \\l\n\n' "$NAME" > "$R/etc/issue"
  printf 'Benvenuto in %s. Desktop con SlimeHost dopo l installazione\n' "$NAME" > "$R/etc/motd"
done
printf 'Per installare su disco: slimeos-install\n' >> "$A/etc/motd"
sed -i "s/^iso_name=.*/iso_name=\"$ID\"/; s/^iso_label=.*/iso_label=\"${ID^^}_\$(date +%Y%m)\"/; s/^iso_publisher=.*/iso_publisher=\"$NAME\"/; s/^iso_application=.*/iso_application=\"$NAME live\/installer\"/" "$P/profiledef.sh"
grep -rl "Arch Linux" "$P/syslinux" "$P/grub" "$P/efiboot" 2>/dev/null | xargs -r sed -i "s/Arch Linux/$NAME/g"
cat >> "$P/profiledef.sh" <<'EOT'
file_permissions+=(["/usr/local/bin/hostctl"]="0:0:755" ["/usr/local/bin/slimeos-install"]="0:0:755" ["/etc/hostctl"]="0:0:755")
EOT
mkarchiso -v -w "$W" -o "$HERE/out" "$P"
echo "ISO pronta:"; ls -lh "$HERE"/out/*.iso
