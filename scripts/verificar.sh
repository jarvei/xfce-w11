#!/usr/bin/env bash
# xfce-w11 :: verificar.sh — comprueba la configuración activa y MIDE la barra en una captura.
# Uso: ./scripts/verificar.sh [--directorio DIR] [--sin-fallar]
#   --directorio DIR  dónde dejar la captura y el recorte (por defecto ~/.cache/xfce-w11)
#   --sin-fallar      informa de los fallos pero sale con código 0
# No cambia nada: sólo lee xfconf y saca una captura + medidas.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DRY=0
FALLAR=1
. "$ROOT/scripts/_comun.sh"
SALIDA="$CACHE"

while [ $# -gt 0 ]; do
  case "$1" in
    --directorio) shift; SALIDA="${1:?falta la ruta}" ;;
    --sin-fallar) FALLAR=0 ;;
    -h|--help)    sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *)            die "opción desconocida: $1" ;;
  esac
  shift
done
mkdir -p "$SALIDA"

command -v xfconf-query >/dev/null || die "falta xfconf-query"
command -v python3 >/dev/null || die "falta python3"

msg "Configuración activa"
PANEL1_SIZE="$(xfconf-query -c xfce4-panel -p /panels/panel-1/size 2>/dev/null || echo '?')"
PANEL2_SIZE="$(xfconf-query -c xfce4-panel -p /panels/panel-2/size 2>/dev/null || echo '?')"
ICON1="$(xfconf-query -c xfce4-panel -p /panels/panel-1/icon-size 2>/dev/null || echo '?')"
ICON2="$(xfconf-query -c xfce4-panel -p /panels/panel-2/icon-size 2>/dev/null || echo '?')"
BG1="$(xfconf-query -c xfce4-panel -p /panels/panel-1/background-rgba 2>/dev/null | grep -E '^[0-9]' | tr '\n' ' ' || true)"
BG2="$(xfconf-query -c xfce4-panel -p /panels/panel-2/background-rgba 2>/dev/null | grep -E '^[0-9]' | tr '\n' ' ' || true)"
printf '    barra         panel-1 size=%s icon-size=%s | panel-2 size=%s icon-size=%s\n' \
  "$PANEL1_SIZE" "$ICON1" "$PANEL2_SIZE" "$ICON2"
printf '    barra RGBA    panel-1 [%s] panel-2 [%s]\n' "$BG1" "$BG2"

MON="$(xrandr 2>/dev/null | awk '/ connected/{print $1; exit}' || true)"
[ -n "$MON" ] || MON="HDMI-A-0"
FONDO="$(xfconf-query -c xfce4-desktop -p "/backdrop/screen0/monitor$MON/workspace0/rgba1" 2>/dev/null | grep -E '^[0-9]' | tr '\n' ' ' || true)"
printf '    fondo (%s) rgba1 [%s]\n' "$MON" "$FONDO"
printf '    iconos escritorio: filesystem=%s removable=%s trash=%s home=%s\n' \
  "$(xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-filesystem 2>/dev/null || echo '?')" \
  "$(xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-removable 2>/dev/null || echo '?')" \
  "$(xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-trash 2>/dev/null || echo '?')" \
  "$(xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-home 2>/dev/null || echo '?')"

if pgrep -x xfdesktop >/dev/null; then
  VENT="$(xprop -root XFCE_DESKTOP_WINDOW 2>/dev/null | grep -oE '0x[0-9a-f]+' | head -1 || true)"
  if [ -n "$VENT" ] && xwininfo -id "$VENT" 2>/dev/null | grep -q 'Map State: IsViewable'; then
    printf '    xfdesktop     pid %s, escritorio %s (IsViewable)\n' "$(pgrep -x xfdesktop | tr '\n' ' ')" "$VENT"
  else
    aviso "XFCE_DESKTOP_WINDOW no apunta a una ventana visible: el fondo no se pinta"
  fi
else
  aviso "xfdesktop NO corre: al cerrar o redimensionar ventanas quedan estelas (ver docs/TRAMPAS.md)"
fi

DOCK="$(id_plugin docklike 1 || true)"
if [ -n "$DOCK" ] && [ -f "$HOME/.config/xfce4/panel/docklike-$DOCK.rc" ]; then
  printf '    docklike      id=%s rc=%s\n' "$DOCK" "$HOME/.config/xfce4/panel/docklike-$DOCK.rc"
  grep -E '^(iconSize|forceIconSize|pinned)=' "$HOME/.config/xfce4/panel/docklike-$DOCK.rc" \
    | sed 's/^/                  /'
else
  aviso "no encuentro el plugin docklike o su .rc"
fi
printf '    panel-2 ids   %s\n' "$(xfconf-query -c xfce4-panel -p /panels/panel-2/plugin-ids 2>/dev/null | grep -E '^[0-9]+$' | tr '\n' ' ' || true)"
for f in "$HOME/.config/xfce4-docklike-plugin/gtk.css" "$HOME/.config/gtk-3.0/gtk.css"; do
  [ -f "$f" ] && ok "CSS presente: $f" || aviso "falta $f"
done

msg "Captura y medidas"
CAP="$SALIDA/xfce-w11-verificacion.png"
BARRA="$SALIDA/xfce-w11-barra.png"
if command -v xfce4-screenshooter >/dev/null 2>&1; then
  xfce4-screenshooter -f -s "$CAP" >/dev/null 2>&1 || die "xfce4-screenshooter falló"
elif command -v import >/dev/null 2>&1; then
  import -window root "$CAP"
else
  die "falta xfce4-screenshooter e ImageMagick (import)"
fi
ok "captura: $CAP"

ESTADO=0
python3 - "$CAP" "$BARRA" "$PANEL1_SIZE" "$PANEL2_SIZE" "$ICON1" "$FONDO" <<'PY' || ESTADO=$?
import sys
try:
    from PIL import Image
except ImportError:
    print("    (sin Pillow: no se miden iconos)")
    raise SystemExit(0)

cap_path, bar_path, p1s, p2s, icon1, fondo = sys.argv[1:7]
try:
    p1s, p2s, icon1 = int(float(p1s)), int(float(p2s)), int(float(icon1))
except ValueError:
    print("    (no se pudo leer el tamaño del panel; no se mide)")
    raise SystemExit(0)

im = Image.open(cap_path).convert("RGB")
w, h = im.size
bar = im.crop((0, h - p1s, w, h))
bar.save(bar_path)
px = bar.load()
bg = px[5, p1s // 2]

fallos = []
def check(cond, txt):
    print(("    ok   " if cond else "    FALLO ") + txt)
    if not cond:
        fallos.append(txt)

print("    barra: alto=%d  color_fondo=%s  esquina_escritorio=%s" % (p1s, bg, im.getpixel((5, max(0, h - p1s - 20)))))
check(p2s == p1s == 44, "altura de barra 44 px en panel-1 y panel-2 (leido %s/%s)" % (p1s, p2s))
check(all(abs(c - 32) <= 1 for c in bg), "color de barra #202020 = rgb(32,32,32) (leido %s)" % (bg,))
try:
    fv = [float(x.replace(",", ".")) for x in fondo.split()]
except ValueError:
    fv = []
check(len(fv) >= 4 and all(abs(v) <= 0.001 for v in fv[:3]) and abs(fv[3] - 1) <= 0.001,
      "escritorio negro #000000 en xfconf (rgba1 leido %s)" % (fv,))

def is_fg(c):
    return max(abs(c[i] - bg[i]) for i in range(3)) > 25

cols = [any(is_fg(px[x, y]) for y in range(p1s)) for x in range(w)]
runs, ini = [], None
for x, on in enumerate(cols):
    if on and ini is None:
        ini = x
    elif not on and ini is not None:
        if x - ini > 2:
            runs.append((ini, x - 1))
        ini = None
if ini is not None:
    runs.append((ini, w - 1))

# panel-2 empieza en W - ancho(panel-2); el grupo centrado esta a su izquierda
len2 = 21.742313323572475
x_panel2 = w - round(w * len2 / 100.0)
grupo = []
print("    bloques del grupo central (x, ancho, alto, y):")
for a, b in runs:
    ys = [y for y in range(p1s) if any(is_fg(px[x, y]) for x in range(a, b + 1))]
    if not ys:
        continue
    if a < x_panel2:
        grupo.append((a, b))
        print("      x=%4d  ancho=%2d  alto=%2d  y=%2d-%2d" % (a, b - a + 1, ys[-1] - ys[0] + 1, ys[0], ys[-1]))

centros = [(a + b) / 2.0 for a, b in grupo]
pasos = [round(centros[i + 1] - centros[i], 1) for i in range(len(centros) - 1)]
print("    centros: %s" % ", ".join("%.1f" % c for c in centros))
print("    paso entre centros: %s" % ", ".join("%.1f" % p for p in pasos))
check(len(grupo) >= 7, "grupo central con al menos 7 iconos (leidos %d)" % len(grupo))
if pasos:
    check(all(abs(p - 44.0) <= 1.0 for p in pasos), "paso entre centros 44 px (leido %s)" % pasos)
      # tamano visual del icono (sin contar el indicador inferior): 18-24 px segun el glifo
    altos = []
    for a, b in grupo:
        ys = [y for y in range(max(0, p1s - 8)) if any(is_fg(px[x, y]) for x in range(a, b + 1))]
        if ys:
            altos.append(ys[-1] - ys[0] + 1)
    check(altos and max(altos) <= 26 and max(altos) >= 22, "altura visual de iconos <=26 px (leido max %s)" % (max(altos) if altos else None))

print("    bloque derecho (bandeja+reloj):")
for a, b in runs:
    if a >= x_panel2:
        ys = [y for y in range(p1s) if any(is_fg(px[x, y]) for x in range(a, b + 1))]
        if ys:
            print("      x=%4d  ancho=%2d  alto=%2d  y=%2d-%2d" % (a, b - a + 1, ys[-1] - ys[0] + 1, ys[0], ys[-1]))

print("\n    %s" % ("TODO OK" if not fallos else "FALLOS: " + "; ".join(fallos)))
raise SystemExit(1 if fallos else 0)
PY
if [ "$ESTADO" != 0 ] && [ "$FALLAR" = 0 ]; then exit 0; fi
exit "$ESTADO"
