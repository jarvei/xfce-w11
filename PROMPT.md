# PROMPT — Escritorio tipo Windows 11 sobre cualquier Debian con XFCE

Eres un agente en una máquina Debian con sesión gráfica XFCE (X11). Tarea: dejar el
escritorio con una barra inferior tipo Windows 11 (grupo de iconos centrado, bandeja y
reloj a la derecha, escritorio sólido casi negro) usando el material de este repo.
Trabaja en el equipo real, aplica con `xfconf-query` en vivo y verifica con capturas.
No preguntes lo obvio; si falta un paquete, da el comando `apt` y sigue con lo demás.

## Resultado esperado

- Una sola barra inferior de 44 px, color `#202020` opaco (`background-rgba`
  [0.12549019607843137, 0.12549019607843137, 0.12549019607843137, 1.0] = rgb 32,32,32).
- Grupo centrado: botón de inicio Whisker con logo Windows 11 (4 cuadrados azules),
  iconos fijados/abiertos con docklike (Vivaldi, Firefox ESR, Thunar, Ghostty, Telegram
  + MATE Terminal) de 24 px, con paso de 44 px entre centros (20 px de hueco).
- Derecha: bandeja del sistema (red, bluetooth, hex) en una fila con iconos de ~18 px,
  indicador de micrófono, altavoz (pulseaudio) y reloj solo hora 24 h
  (`HH:MM`, Sans Bold 16). Sin indicador de idioma (plugin xkb 16 eliminado).
- Escritorio: color sólido negro puro `#000000` (0,0,0). Sin widget del tiempo, sin imagen
  de fondo.

## Material del repo

    config/xfce4-panel.xml        canal xfce4-panel completo (paneles, plugins, whisker)
    config/xfce4-desktop.xml      canal xfce4-desktop (fondo sólido #000000)
    config/docklike-14.rc         docklike: fijados, indicadores y tamaño de icono
    config/docklike-gtk.css       CSS de docklike: padding de botones (paso 44 px)
    config/whisker-gtk.css        CSS del botón Whisker: padding (paso 44 px)
    config/win11-start.svg        icono del botón de inicio
    vendor/docklike/              docklike.desktop + libdocklike.so (0.4.3-1+b1, Debian trixie)
    profiles/windows11-1366/      config.txt del perfil publicado original (base)
    scripts/install.sh            instalador completo (backups + copias + xfconf + panel -r)
    scripts/xfconf_import.py      vuelca un XML de canal con xfconf-query
    scripts/apply_panel_profile.py  convierte un config.txt de xfce4-panel-profiles

El XML trae rutas `/home/usuario/...`; `xfconf_import.py` las sustituye por el `$HOME`
real al aplicar.

## 1. Comprobaciones previas

    xfce4-panel --version                  # XFCE 4.18/4.20
    echo "$DISPLAY $XDG_RUNTIME_DIR $DBUS_SESSION_BUS_ADDRESS"
    xrandr | grep ' connected'             # nombre del monitor (p.ej. HDMI-A-0, HDMI-1, eDP-1)
    for p in xfce4-whiskermenu-plugin xfce4-pulseaudio-plugin xfce4-docklike-plugin xfce4-screenshooter; do
      dpkg -l "$p" 2>/dev/null | awk '/^ii/{print $2, $3}'
    done

Paquetes que falten (los instala el operador, o el agente si tiene sudo):

    sudo apt install xfce4-whiskermenu-plugin xfce4-pulseaudio-plugin xfce4-docklike-plugin

Si `xfce4-docklike-plugin` no está en los repos de esa Debian: instalar el de `vendor/`
a nivel usuario (sin sudo). La ruta de librerías usa el multiarch del sistema
(`dpkg-architecture -qDEB_HOST_MULTIARCH`, p.ej. `x86_64-linux-gnu`):

    mkdir -p ~/.local/share/xfce4/panel/plugins \
             ~/.local/lib/$(dpkg-architecture -qDEB_HOST_MULTIARCH)/xfce4/panel/plugins
    cp vendor/docklike/docklike.desktop ~/.local/share/xfce4/panel/plugins/
    cp vendor/docklike/libdocklike.so ~/.local/lib/$(dpkg-architecture -qDEB_HOST_MULTIARCH)/xfce4/panel/plugins/
    ldd ~/.local/lib/$(dpkg-architecture -qDEB_HOST_MULTIARCH)/xfce4/panel/plugins/libdocklike.so | grep 'not found'   # debe salir vacío

Ojo: el `.so` de vendor está compilado para x86_64 y libxfce4windowing >= 4.19
(XFCE 4.20 / Debian 13). En Debian 12 u otra arquitectura usa el paquete de su repo.

## 2. Backup

    CFG=~/.config/xfce4/xfconf/xfce-perchannel-xml
    cp -a $CFG/xfce4-panel.xml $CFG/xfce4-panel.xml.bak-$(date +%Y%m%d-%H%M%S)
    cp -a $CFG/xfce4-desktop.xml $CFG/xfce4-desktop.xml.bak-$(date +%Y%m%d-%H%M%S)

## 3. Aplicar

Camino corto: `bash scripts/install.sh` (hace backup, copia docklike/icono/rc/CSS,
importa los dos canales con `xfconf_import.py` y ejecuta `xfce4-panel -r`).

Pasos manuales equivalentes (si se prefiere):

    install -Dm644 config/win11-start.svg ~/.local/share/icons/win11-start.svg
    install -Dm644 config/docklike-14.rc ~/.config/xfce4/panel/docklike-14.rc
    install -Dm644 config/docklike-gtk.css ~/.config/xfce4-docklike-plugin/gtk.css
    install -Dm644 config/whisker-gtk.css ~/.config/gtk-3.0/gtk.css
    # docklike de vendor/ o del paquete apt (ver punto 1)
    python3 scripts/xfconf_import.py xfce4-panel config/xfce4-panel.xml
    python3 scripts/xfconf_import.py xfce4-desktop config/xfce4-desktop.xml
    xfce4-panel -r

**Monitor del fondo**: el XML usa `/backdrop/screen0/monitorHDMI-A-0/workspace0/...`. Si el
monitor activo en esta máquina tiene otro nombre (ver `xrandr`), renombra el bloque antes
de importar o crea las claves equivalentes:

    MON=$(xrandr | awk '/ connected/{print $1; exit}')
    D="xfconf-query -c xfce4-desktop -p /backdrop/screen0/monitor$MON/workspace0"
    $D/rgba1 -n -a -t double -s 0 -t double -s 0 -t double -s 0 -t double -s 1.0
    $D/color-style -n -t int -s 0

## 4. Configuración que aplica el repo (referencia)

Panel (`xfce4-panel`):
- `/panels` = [1, 2]; `/panels/dark-mode` = true.
- panel-1 (izquierda+centro): `position 'p=8;x=534;y=749'` (SW abajo-izq), `length 78.4`
  (%), `length-adjust true`, `size 44`, `icon-size 26`, `mode 0`, `position-locked true`,
  `background-style 1`, `background-rgba [0.12549019607843137 x3, 1]` (= `#202020` opaco),
  `autohide-behavior 0`, `nrows 1`.
  `plugin-ids`: 35 separators fijos (`style 0`) de relleno, `24` sep expand, `3` whiskermenu,
  `14` docklike, `35` sep expand. Sin separador `15` entre whiskermenu y docklike (sus 6 px
  rompían el paso de 44 px); MATE Terminal va dentro de docklike (`pinned`), sin lanzador 18.
- panel-2 (derecha): `position 'p=4;x=1217;y=749'` (SE abajo-der), `length 21.742313323572475`,
  `size 44`, `icon-size 18`, `length-adjust true`, `position-locked true`,
  `background-style 1`, `background-rgba [0.12549019607843137 x3, 1]`.
  `plugin-ids`: 4 sep, **1 systray**, **20 pulseaudio**, 21 sep, **22 clock**, 23 sep.
  Sin plugin 16 xkb (indicador de idioma eliminado). Sin separadores 6/17/19: eran
  3 x 8 = 24 px de hueco entre bluetooth y el altavoz (ahora quedan ~19 px, como en la
  captura de Windows; entre altavoz y reloj quedan ~26 px).
- El truco del centrado: dos `separator` con `expand=true` alrededor del grupo
  (24 antes de whisker, 35 tras docklike); el resto de seps con `style=0` son relleno fijo
  heredado del perfil publicado. El centro del grupo queda en `(ancho_panel1 + relleno)/2`.

Plugins (`/plugins/plugin-<id>/...`):
- **1 systray**: `single-row true`, `hide-new-items false`, `square-icons false`,
  `symbolic-icons false`. Resetear si vienen listas heredadas: `hidden-items`,
  `hidden-legacy-items`, `known-items`, `known-legacy-items` (`xfconf-query -r`).
- **3 whiskermenu**: `button-icon "$HOME/.local/share/icons/win11-start.svg"`,
  `show-button-title false`, `show-button-icon true`, `button-single-row false`,
  `launcher-show-name true`, `launcher-show-description false`, `launcher-show-tooltip true`,
  `launcher-icon-size 2`, `category-icon-size 1`, `category-show-name true`,
  `sort-categories true`, `hover-switch-category true`, `default-category 2`,
  `recent-items-max 10`, `favorites-in-recent true`, `menu-width 480`, `menu-height 520`,
  `favorites` = array de `.desktop` de apps instaladas (en este equipo: vivaldi-stable.desktop,
  firefox-esr.desktop, thunar.desktop, com.mitchellh.ghostty.desktop,
  org.telegram.desktop._4a60e51ec1f5c579853cc23414beea6b.desktop,
  xfce-settings-manager.desktop). Sustituir los que no existan por los del equipo
  (comprobar en `/usr/share/applications` y `~/.local/share/applications`).
- **14 docklike**: rc `~/.config/xfce4/panel/docklike-14.rc` sección `[user]`:
  `pinned=vivaldi-stable;firefox-esr;thunar;com.mitchellh.ghostty;org.telegram.desktop._4a60e51ec1f5c579853cc23414beea6b;mate-terminal;`
  (ids = nombre del .desktop sin extensión; adaptar a las apps del equipo),
  `forceIconSize=true`, `iconSize=24`,
  `indicatorStyle=0`, `inactiveIndicatorStyle=1`, `indicatorOrientation=0`,
  `indicatorColor=rgb(28,113,216)`, `inactiveColor=rgb(154,153,150)`,
  `showWindowCount=true`, `showPreviews=true`, `keyComboActive=true`.
  Sin `forceIconSize`, docklike calcula solo el tamaño según `size` del panel
  (`<=20: size-6`, `<=28: 16`, `<=38: 24`, `<=41: 32`, `>41: size*0.8` -> 35 px con 44).
- **CSS de los lanzadores (iconos de 24 px y paso de 44 px)**:
  - `~/.config/xfce4-docklike-plugin/gtk.css` (ojo: cuelga de `~/.config`, no de
    `~/.config/xfce4`; docklike lo busca con `xfce_resource_lookup(XFCE_RESOURCE_CONFIG,
    "xfce4-docklike-plugin/gtk.css")`). Regla:
    `#docklike-plugin button.group { padding-left: 8px; padding-right: 8px;
    padding-top: 0; padding-bottom: 0; margin: 0; min-width: 0; min-height: 0; }`.
    Cada botón mide 24 + 8 + 8 = 40 px y el box de docklike añade `mPanelSize/10 = 4` px de
    separación entre botones -> centros cada 44 px.
  - `~/.config/gtk-3.0/gtk.css`: `#whiskermenu-button { padding-left: 11px;
    padding-right: 11px; min-width: 0; }`. El icono del botón Whisker usa
    `panel-1/icon-size` (26 -> 24 px visuales del SVG); con este padding el botón mide
    48 px y el centro del logo queda a 44 px del primer icono de docklike.
- **20 pulseaudio**: `enable-keyboard-shortcuts true`. El micrófono rojo es el indicador de
  grabación activa (`pactl list short source-outputs`); es normal.
- **22 clock**: `digital-layout 3` (solo hora), `digital-time-format '%H:%M'`,
  `digital-time-font 'Sans Bold 16'` (el formato de fecha/fuente de fecha no se usa con
  layout 3; el XML los conserva).
- **18 launcher**: eliminado; MATE Terminal va fijado en docklike (`mate-terminal` en
  `pinned`). Si no existe mate-terminal, quitarlo de `pinned` y de `favorites`.
- No hay plugin de tiempo (weather) ni power-manager (en sobremesa sin batería sobra).

Escritorio (`xfce4-desktop`), en `/backdrop/screen0/monitor<MON>/workspace0/`:
`rgba1` [0, 0, 0, 1.0] (negro puro `#000000`), `color-style 0`, `image-style 0`, `last-image ''`
(cadena vacía; si se elimina la propiedad, xfdesktop vuelve al fondo por defecto de Debian).
`backdrop-cycle-enable false`.
Iconos del escritorio: ocultos los cuatro iconos especiales (`Sistema de archivos`,
`Volumen`, `Papelera` y `Carpeta personal`) con
`/desktop-icons/file-icons/show-filesystem false`, `show-removable false`,
`show-trash false` y `show-home false`; solo se verían los archivos reales de
`~/Escritorio`.

## 5. Ajustes según la máquina

- **Resolución distinta de 1360x768**: la geometría es en porcentajes (78.4 % + 21.7423 %
  = 100.14 %, solapa ~0.14 % ≈ 2 px, así no hay corte de 1 px entre paneles). El grupo
  central se coloca con relleno fijo + expand: medir en captura su centro `c` y el centro
  de pantalla `W/2`; corregir `panel-1/length` en `+2*(W/2 - c)/W*100` (cambia el centro del
  grupo la mitad de ese delta). Si sobra sitio a la derecha, no tocar panel-2.
- **Apps que no existan** (vivaldi, ghostty, telegram, firefox-esr, mate-terminal): quitar
  su `.desktop` de `favorites` (whisker) y de `pinned` (docklike rc) y sustituir por las
  instaladas. Para comprobar que un icono existe:
  `python3 -c "import gi; gi.require_version('Gtk','3.0'); from gi.repository import Gtk; print(Gtk.IconTheme.get_default().lookup_icon('vivaldi',48,0))"`
- **Tema/iconos**: no se cambia el tema GTK ni el de iconos; el layout funciona con el que
  haya (en el host original Newaita-reborn-mint-dark).
- **Compositor**: el fondo del panel es ahora opaco (`#202020`, alfa 1.0); el compositor de
  xfwm4 (`xfwm4 /general/use_compositing true`, por defecto) puede quedar activo sin afectar.

## 6. Verificación (obligatoria)

    pgrep -a -f wrapper-2.0 | sed 's/.*plugins\///' | cut -c1-60
    # deben verse: whiskermenu, docklike, systray, pulseaudio (y los que haya)

    xfce4-screenshooter -f -s /tmp/escritorio.png     # capturar y mirar con visión
    # (si la ventana del terminal tapa el escritorio: xdotool windowminimize <id>,
    #  capturar, y xdotool windowactivate <id>; NO clicar a ciegas en la barra)

Comprobar en la captura: barra inferior de 44 px (y=724..767 en 768 de alto) de color
`#202020` (rgb 32,32,32), fondo `#000000` (0,0,0), iconos centrales de 24 px con centros
cada 44 px y grupo a ±10 px del centro, iconos derecha ~18 px en una fila, reloj `HH:MM`
24 h grande y sin fecha, sin icono de widget en el extremo izquierdo. El panel-1 y el panel-2
se ven como una sola barra continua (sin línea vertical en el corte).
Comprobar persistencia:

    xfconf-query -c xfce4-panel -p /panels/panel-1/size          # 44
    xfconf-query -c xfce4-panel -p /panels/panel-1/icon-size     # 26
    xfconf-query -c xfce4-panel -p /panels/panel-2/icon-size     # 18
    xfconf-query -c xfce4-panel -p /panels/panel-1/background-rgba   # 0.12549 x3, 1
    xfconf-query -c xfce4-panel -p /plugins/plugin-22/digital-layout   # 3
    xfconf-query -c xfce4-desktop -p /backdrop/screen0/monitor${MON}/workspace0/rgba1  # 0,0,0,1

## 7. Problemas conocidos

- El plugin `xkb` (id 16) ya no forma parte de la barra (se eliminó a petición del
  operador). No recrearlo; si aparece, borrar el 16 de `panel-2/plugin-ids` y
  `/plugins/plugin-16`.
- Con `systray/single-row=false` y barra de 44 px los iconos se parten en dos filas: dejar
  `single-row=true`.
- Los iconos XEmbed (p. ej. nm-applet) y SNI (hex, blueman) tardan 2-4 s en reregistrarse
  tras `xfce4-panel -r`; esperar antes de capturar.
- Si se usó el fondo del perfil publicado original: no incluirlo; el operador quiere color
  sólido.
- Reversión: copiar `xfce4-panel.xml.bak-<fecha>` y `xfce4-desktop.xml.bak-<fecha>` sobre
  los `.xml` en `~/.config/xfce4/xfconf/xfce-perchannel-xml/` y `xfce4-panel -r`.

## 8. Origen

Base: perfil `xfce4-panel-profiles` "Windows 11" publicado en Reddit r/xfce `wc77ve`
(espejo en foro Zorin, hilo 51780; `profiles/windows11-1366/config.txt`), adaptado al
host original (mini, 1360x768): sin widget del tiempo ni power-manager, barra 44 px
`#202020`, iconos 24 px con paso 44 px (26/18 en panel), reloj solo hora Sans Bold 16,
fondo sólido `#000000`, panel-1 al 78.4 %.
