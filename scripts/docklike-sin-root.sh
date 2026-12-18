#!/usr/bin/env bash
# xfce-w11 :: docklike-sin-root.sh — instala el plugin docklike en ~/.local, sin sudo.
# Uso: ./scripts/docklike-sin-root.sh [--simular] [--quitar] [--forzar] [--sin-reiniciar] [--deb FICHERO]
#   --simular        enseña lo que haría, sin ejecutarlo
#   --quitar         borra la copia de usuario (no toca la del sistema)
#   --forzar         instala la copia de usuario aunque el sistema ya tenga el plugin
#   --sin-reiniciar  no reinicia el panel al terminar
#   --deb FICHERO    usa un .deb ya descargado en vez de bajarlo con apt-get
#
# El .deb se saca del repo de la distro instalada, así que la versión y las
# dependencias son las que corresponden a ese sistema. Si el plugin ya está
# instalado por el sistema (apt), no hace falta la copia de usuario.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DRY=0; QUITAR=0; FORZAR=0; REINICIAR=1; DEB=""
. "$ROOT/scripts/_comun.sh"

while [ $# -gt 0 ]; do
  case "$1" in
    --simular)       DRY=1 ;;
    --quitar)        QUITAR=1 ;;
    --forzar)        FORZAR=1 ;;
    --sin-reiniciar) REINICIAR=0 ;;
    --deb)           shift; DEB="${1:?falta la ruta del .deb}" ;;
    -h|--help)       sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *)               die "opción desconocida: $1" ;;
  esac
  shift
done

HOME_REAL="$(getent passwd "$(id -un)" | cut -d: -f6)"
PRUEBA=0
[ "$HOME" = "$HOME_REAL" ] || PRUEBA=1

DEST_DSK="$HOME/.local/share/xfce4/panel/plugins"

reiniciar_panel() {
  if [ "$PRUEBA" = 1 ]; then
    aviso "HOME distinto del real ($HOME): no se reinicia el panel (modo prueba)"
    return 0
  fi
  [ "$REINICIAR" = 1 ] || { aviso "panel sin reiniciar (--sin-reiniciar)"; return 0; }
  run xfce4-panel -r
  if [ "$DRY" = 1 ]; then return 0; fi
  sleep 2
  pgrep -x xfce4-panel >/dev/null && ok "panel en marcha" || die "el panel no ha arrancado"
}

# ------------------------------------------------------------------- quitar
if [ "$QUITAR" = 1 ]; then
  msg "Quitando la copia de usuario de docklike"
  run rm -f "$DEST_DSK/docklike.desktop"
  for f in "$HOME"/.local/lib/*/xfce4/panel/plugins/libdocklike.so; do
    [ -e "$f" ] && run rm -f "$f" && ok "borrado $f"
  done
  reiniciar_panel
  exit 0
fi

# ---------------------------------------------------- ¿ya está en el sistema?
if ls /usr/lib/*/xfce4/panel/plugins/libdocklike.so >/dev/null 2>&1 && [ "$FORZAR" = 0 ]; then
  ok "el plugin ya está instalado por el sistema (no hace falta la copia de usuario)"
  printf '    para forzarla igualmente: %s --forzar\n' "$(basename "$0")"
  exit 0
fi

# ------------------------------------------------------------ conseguir .deb
TRABAJO="$CACHE/deb"
if [ -n "$DEB" ]; then
  [ -f "$DEB" ] || die "no existe el .deb: $DEB"
  PAQUETE="$DEB"
  ok "usando el .deb indicado: $PAQUETE"
else
  command -v apt-get >/dev/null || die "no hay apt-get; pasa --deb <fichero.deb>"
  msg "Descargando xfce4-docklike-plugin de apt (sin root, a $TRABAJO)"
  run mkdir -p "$TRABAJO"
  if [ "$DRY" = 0 ]; then
    ( cd "$TRABAJO" && apt-get download xfce4-docklike-plugin >/dev/null )
    PAQUETE="$(ls -t "$TRABAJO"/xfce4-docklike-plugin*.deb 2>/dev/null | head -1)"
    [ -n "$PAQUETE" ] || die "apt-get download no dejó ningún .deb en $TRABAJO"
  else
    PAQUETE="$TRABAJO/xfce4-docklike-plugin_<versión>_<arco>.deb"
  fi
  ok "paquete: $PAQUETE"
fi

# ------------------------------------------------------------------ extraer
msg "Extrayendo el plugin"
EXTRA="$TRABAJO/extraido"
run rm -rf "$EXTRA"
run mkdir -p "$EXTRA"
[ "$DRY" = 0 ] && dpkg-deb -x "$PAQUETE" "$EXTRA"

if [ "$DRY" = 1 ]; then
  MULTI="$(dpkg-architecture -qDEB_HOST_MULTIARCH 2>/dev/null || echo "$(uname -m)-linux-gnu")"
  SO="$EXTRA/usr/lib/$MULTI/xfce4/panel/plugins/libdocklike.so"
  DSK="$EXTRA/usr/share/xfce4/panel/plugins/docklike.desktop"
  ARCO="$MULTI"
else
  SO="$(find "$EXTRA" -path '*xfce4/panel/plugins/libdocklike.so' 2>/dev/null | head -1)"
  DSK="$(find "$EXTRA" -path '*xfce4/panel/plugins/docklike.desktop' 2>/dev/null | head -1)"
  [ -n "$SO" ]  || die "el .deb no trae libdocklike.so"
  [ -n "$DSK" ] || die "el .deb no trae docklike.desktop"
  ARCO="$(printf '%s' "$SO" | sed -e "s|^$EXTRA/usr/lib/||" -e 's|/xfce4/panel/plugins/libdocklike.so$||')"
fi
DEST_LIB="$HOME/.local/lib/$ARCO/xfce4/panel/plugins"
ok "multiarch: $ARCO"

# ----------------------------------------------------------------- instalar
msg "Instalando en ~/.local (sin root)"
run mkdir -p "$DEST_LIB" "$DEST_DSK"
if [ "$DRY" = 0 ]; then
  install -m 644 "$SO"  "$DEST_LIB/libdocklike.so"
  install -m 644 "$DSK" "$DEST_DSK/docklike.desktop"
  ok "$DEST_LIB/libdocklike.so"
  ok "$DEST_DSK/docklike.desktop"
else
  printf '    [dry-run] install -m 644 %s %s/libdocklike.so\n' "$SO" "$DEST_LIB"
  printf '    [dry-run] install -m 644 %s %s/docklike.desktop\n' "$DSK" "$DEST_DSK"
fi

# --------------------------------------------------------------- comprobar
if [ "$DRY" = 0 ]; then
  msg "Comprobando dependencias de la copia de usuario"
  FALTAN="$(ldd "$DEST_LIB/libdocklike.so" 2>/dev/null | grep 'not found' || true)"
  if [ -n "$FALTAN" ]; then
    aviso "faltan bibliotecas:"; printf '%s\n' "$FALTAN" | sed 's/^/        /'
    die "el plugin no cargará hasta resolverlas"
  fi
  ok "todas las bibliotecas presentes"
fi

reiniciar_panel
printf '\nHecho. Si el panel no ofrece «docklike» en Añadir nuevos elementos, cierra sesión y vuelve a entrar.\n'
