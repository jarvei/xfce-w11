#!/usr/bin/env bash
# xfce-w11 :: desinstalar.sh — quita el entorno y deja XFCE como estaba.
# Uso: ./scripts/desinstalar.sh [--panel] [--si] [--dry-run]
#   (sin opciones) restaura la última copia completa de ~/.cache/xfce-w11
#                  (escritorio-antes-*.tar.gz, creada por install.sh)
#   --panel        si no hay copia: borra el canal xfce4-panel y deja el panel
#                  por defecto de XFCE
#   --si           no pregunta
#   --dry-run      enseña lo que haría, sin ejecutarlo
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PANEL=0
SI=0
DRY=0
. "$ROOT/scripts/_comun.sh"

while [ $# -gt 0 ]; do
  case "$1" in
    --panel)   PANEL=1 ;;
    --si)      SI=1 ;;
    --dry-run) DRY=1 ;;
    -h|--help) sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *)         die "opción desconocida: $1" ;;
  esac
  shift
done

confirmar() {
  if [ "$SI" = 0 ] && [ "$DRY" = 0 ]; then
    read -r -p "    ¿Continuar? [s/N] " r
    case "$r" in s|S|si|sí|SI) ;; *) echo "    cancelado"; exit 1 ;; esac
  fi
}

quitar_restos() {
  run rm -f "$HOME/.config/xfce4-docklike-plugin/gtk.css" "$HOME/.config/gtk-3.0/gtk.css"
  run rm -f "$HOME/.local/share/icons/win11-start.svg"
  local args=(--quitar --sin-reiniciar)
  [ "$DRY" = 1 ] && args+=(--simular)
  "$ROOT/scripts/docklike-sin-root.sh" "${args[@]}" >/dev/null
  ok "CSS, icono w11 y plugin docklike de usuario retirados"
}

if [ "$PANEL" = 1 ]; then
  msg "Dejando el panel de XFCE por defecto (se borra el canal xfce4-panel)"
  confirmar
  run xfce4-panel --quit 2>/dev/null || true
  run xfconf-query -c xfce4-panel -p / -r -R
  quitar_restos
  if [ "$DRY" = 1 ]; then
    printf '    [dry-run] (xfce4-panel &)\n'
  else
    (xfce4-panel >/dev/null 2>&1 &)
  fi
  if [ "$DRY" = 0 ]; then
    sleep 2
    pgrep -x xfce4-panel >/dev/null && ok "panel por defecto en marcha" || die "el panel no ha arrancado"
  fi
  printf '\nHecho. El escritorio (fondo e iconos) no se toca con --panel.\n'
  exit 0
fi

BAK="$(ls -t "$CACHE"/escritorio-antes-*.tar.gz 2>/dev/null | head -1 || true)"
[ -n "$BAK" ] || die "no hay copia completa en $CACHE (usa --panel para dejar el panel por defecto)"
msg "Restaurando la copia previa: $BAK"
confirmar
run tar xzf "$BAK" -C "$HOME"
quitar_restos
run xfce4-panel -r
if [ "$DRY" = 0 ]; then
  sleep 2
  pgrep -x xfce4-panel >/dev/null && ok "panel en marcha" || die "el panel no ha arrancado"
fi
printf '\nHecho. Configuración de XFCE restaurada desde %s\n' "$BAK"
