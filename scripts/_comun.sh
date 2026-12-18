#!/usr/bin/env bash
# xfce-w11 :: _comun.sh — funciones compartidas por los scripts.
# Se carga con:  . "$(dirname "$0")/_comun.sh"
# La script que la carga debe haber definido (o no) DRY y ROOT.

: "${DRY:=0}"
: "${CACHE:=${XDG_CACHE_HOME:-$HOME/.cache}/xfce-w11}"

msg()   { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
ok()    { printf '    \033[32mok\033[0m  %s\n' "$*"; }
aviso() { printf '    \033[33m! \033[0m  %s\n' "$*" >&2; }
die()   { printf '\n\033[31mERROR:\033[0m %s\n' "$*" >&2; exit 1; }
run()   { if [ "$DRY" = 1 ]; then printf '    [dry-run] %s\n' "$*"; else "$@"; fi; }

# id_plugin NOMBRE [PANEL=1] -> id del plugin dentro del panel
id_plugin() {
  local n=$1 panel=${2:-1} id v
  for id in $(xfconf-query -c xfce4-panel -p "/panels/panel-$panel/plugin-ids" 2>/dev/null | grep -E '^[0-9]+$'); do
    v="$(xfconf-query -c xfce4-panel -p "/plugins/plugin-$id" 2>/dev/null || true)"
    if [ "$v" = "$n" ]; then echo "$id"; return 0; fi
  done
  return 1
}
