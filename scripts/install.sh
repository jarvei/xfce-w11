#!/usr/bin/env bash
# xfce-w11 :: install.sh — instala la barra/escritorio tipo Windows 11 sobre XFCE (sin sudo).
# Uso: ./scripts/install.sh [--check] [--dry-run]
#   --check    sólo comprueba dependencias y configuración, sin tocar nada
#   --dry-run  enseña lo que haría, sin ejecutarlo
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DRY=0
CHECK=0
STAMP="$(date +%Y%m%d-%H%M%S)"
. "$ROOT/scripts/_comun.sh"

while [ $# -gt 0 ]; do
  case "$1" in
    --check)   CHECK=1 ;;
    --dry-run) DRY=1 ;;
    -h|--help) sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *)         die "opción desconocida: $1" ;;
  esac
  shift
done

CFG="$HOME/.config/xfce4/xfconf/xfce-perchannel-xml"
PANELDIR="$HOME/.config/xfce4/panel"
BAK="$CACHE/escritorio-antes-$STAMP.tar.gz"

comprobar() {
  msg "Comprobando el sistema"
  local faltan=() c
  for c in xfce4-panel xfconf-query python3 install tar; do
    command -v "$c" >/dev/null 2>&1 || faltan+=("$c")
  done
  [ ${#faltan[@]} -eq 0 ] || die "faltan comandos: ${faltan[*]}"
  ok "xfce4-panel: $(xfce4-panel --version | head -1)"

  case "${XDG_CURRENT_DESKTOP:-}" in
    *XFCE*) ok "sesión XFCE detectada" ;;
    *) aviso "no parece una sesión XFCE (XDG_CURRENT_DESKTOP=${XDG_CURRENT_DESKTOP:-vacío})" ;;
  esac

  if [ -z "${DISPLAY:-}" ]; then
    aviso "DISPLAY vacío: xfce4-panel -r necesita la sesión gráfica (DISPLAY=:0)"
  fi

  command -v xfce4-screenshooter >/dev/null 2>&1 \
    && ok "xfce4-screenshooter disponible (verificar.sh)" \
    || aviso "falta xfce4-screenshooter: verificar.sh usará ImageMagick import si está"

  if ls /usr/lib/*/xfce4/panel/plugins/libdocklike.so >/dev/null 2>&1; then
    ok "plugin docklike del sistema presente"
  elif command -v apt-get >/dev/null 2>&1; then
    ok "docklike se instalará en ~/.local desde el .deb de apt (docklike-sin-root.sh)"
  else
    aviso "sin docklike del sistema ni apt-get: pasa un .deb a scripts/docklike-sin-root.sh --deb"
  fi

  if [ "$CHECK" = 1 ]; then
    msg "Sólo comprobación (--check): no se ha tocado nada"
    exit 0
  fi
}

# 1) Copia completa de la configuración que se va a tocar
backup() {
  msg "Guardando copia previa"
  local rutas=() r
  for r in .config/xfce4 .config/xfce4-docklike-plugin .config/gtk-3.0; do
    [ -e "$HOME/$r" ] && rutas+=("$r")
  done
  run mkdir -p "$CACHE" "$CFG"
  if [ "$DRY" = 0 ] && [ ${#rutas[@]} -gt 0 ]; then
    tar czf "$BAK" -C "$HOME" "${rutas[@]}"
    ok "archivo completo: $BAK"
  elif [ "$DRY" = 1 ]; then
    printf '    [dry-run] tar czf %s -C %s %s\n' "$BAK" "$HOME" "${rutas[*]:-}"
  fi
  for ch in xfce4-panel xfce4-desktop; do
    if [ -f "$CFG/$ch.xml" ]; then
      run cp -a "$CFG/$ch.xml" "$CFG/$ch.xml.bak-$STAMP"
    fi
  done
  ok "copias .bak de los canales xfce4-panel y xfce4-desktop"
}

# 2) Plugin docklike: del sistema si existe; si no, .deb de apt en ~/.local
docklike() {
  msg "Plugin docklike"
  local args=(--sin-reiniciar)
  [ "$DRY" = 1 ] && args+=(--simular)
  "$ROOT/scripts/docklike-sin-root.sh" "${args[@]}"
}

# 3) Icono de inicio, rc de docklike y CSS de lanzadores
ajustes() {
  msg "Copiando icono, rc de docklike y CSS"
  run mkdir -p "$HOME/.local/share/icons" "$PANELDIR" \
               "$HOME/.config/xfce4-docklike-plugin" "$HOME/.config/gtk-3.0"
  run install -m 644 "$ROOT/config/win11-start.svg" "$HOME/.local/share/icons/win11-start.svg"
  run install -m 644 "$ROOT/config/docklike-14.rc" "$PANELDIR/docklike-14.rc"
  for f in "$HOME/.config/xfce4-docklike-plugin/gtk.css" "$HOME/.config/gtk-3.0/gtk.css"; do
    if [ -f "$f" ]; then run cp -a "$f" "$f.bak-$STAMP"; fi
  done
  run install -m 644 "$ROOT/config/docklike-gtk.css" "$HOME/.config/xfce4-docklike-plugin/gtk.css"
  run install -m 644 "$ROOT/config/whisker-gtk.css" "$HOME/.config/gtk-3.0/gtk.css"
  ok "icono, docklike-14.rc y gtk.css instalados"
}

# 4) Canales xfconf: panel y escritorio
canales() {
  msg "Aplicando canales xfce4-panel y xfce4-desktop"
  local args=(--dry-run)
  [ "$DRY" = 0 ] && args=()
  python3 "$ROOT/scripts/xfconf_import.py" xfce4-panel "$ROOT/config/xfce4-panel.xml" "${args[@]}"
  python3 "$ROOT/scripts/xfconf_import.py" xfce4-desktop "$ROOT/config/xfce4-desktop.xml" "${args[@]}"
  ok "canales aplicados"
}

# 5) Recargar la barra
reiniciar() {
  msg "Reiniciando el panel"
  run xfce4-panel -r
  if [ "$DRY" = 0 ]; then
    sleep 2
    pgrep -x xfce4-panel >/dev/null && ok "panel en marcha" || die "el panel no ha arrancado"
  fi
}

comprobar
backup
docklike
ajustes
canales
reiniciar
printf '\nListo. Copia previa completa: %s\n' "$BAK"
