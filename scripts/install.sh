#!/usr/bin/env bash
# Instala la barra/escritorio tipo Windows 11 sobre XFCE (nivel usuario, sin sudo).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CFG="$HOME/.config/xfce4/xfconf/xfce-perchannel-xml"
PANELDIR="$HOME/.config/xfce4/panel"
STAMP="$(date +%Y%m%d-%H%M%S)"

# 1) Copias de los canales que se van a tocar
mkdir -p "$CFG"
for ch in xfce4-panel xfce4-desktop; do
  if [ -f "$CFG/$ch.xml" ]; then
    cp -a "$CFG/$ch.xml" "$CFG/$ch.xml.bak-$STAMP"
  fi
done

# 2) Plugin docklike a nivel usuario (extraido del .deb de Debian trixie)
mkdir -p "$HOME/.local/share/xfce4/panel/plugins" \
         "$HOME/.local/lib/x86_64-linux-gnu/xfce4/panel/plugins"
install -m 644 "$REPO/vendor/docklike/docklike.desktop" \
  "$HOME/.local/share/xfce4/panel/plugins/docklike.desktop"
install -m 644 "$REPO/vendor/docklike/libdocklike.so" \
  "$HOME/.local/lib/x86_64-linux-gnu/xfce4/panel/plugins/libdocklike.so"

# 3) Icono de inicio, rc de docklike y lanzador del panel
mkdir -p "$HOME/.local/share/icons" "$PANELDIR"
install -m 644 "$REPO/config/win11-start.svg" "$HOME/.local/share/icons/win11-start.svg"
install -m 644 "$REPO/config/docklike-14.rc" "$PANELDIR/docklike-14.rc"
mkdir -p "$HOME/.config/xfce4-docklike-plugin" "$HOME/.config/gtk-3.0"
for f in "$HOME/.config/xfce4-docklike-plugin/gtk.css" "$HOME/.config/gtk-3.0/gtk.css"; do
  if [ -f "$f" ]; then cp -a "$f" "$f.bak-$STAMP"; fi
done
install -m 644 "$REPO/config/docklike-gtk.css" "$HOME/.config/xfce4-docklike-plugin/gtk.css"
install -m 644 "$REPO/config/whisker-gtk.css" "$HOME/.config/gtk-3.0/gtk.css"

# 4) Canales xfconf: panel y escritorio
python3 "$REPO/scripts/xfconf_import.py" xfce4-panel "$REPO/config/xfce4-panel.xml"
python3 "$REPO/scripts/xfconf_import.py" xfce4-desktop "$REPO/config/xfce4-desktop.xml"

# 5) Recargar la barra
xfce4-panel -r
echo "Instalado. Copias previas: $CFG/*.bak-$STAMP"
