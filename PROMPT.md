# PROMPT — Escritorio tipo Windows 11 sobre cualquier Debian con XFCE

Eres un agente en una máquina Debian con sesión gráfica XFCE (X11). Tarea: dejar el
escritorio con una barra inferior tipo Windows 11 (grupo de iconos centrado, bandeja y
reloj a la derecha, escritorio sólido negro) usando el material de este repo.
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
    profiles/windows11-1366/      config.txt del perfil publicado original (base)
    scripts/install.sh            instalador (--check, --dry-run, backup completo + .bak)
    scripts/desinstalar.sh        restaura la última copia o deja el panel por defecto
    scripts/verificar.sh          comprueba xfconf y MIDE la barra en una captura
    scripts/docklike-sin-root.sh  instala docklike en ~/.local desde el .deb de apt
    scripts/_comun.sh             funciones compartidas por los scripts
    scripts/xfconf_import.py      vuelca un XML de canal con xfconf-query (--dry-run)
    scripts/apply_panel_profile.py  convierte un config.txt de xfce4-panel-profiles
    docs/TRAMPAS.md               trampas conocidas y cómo se resuelven
    docs/REVERTIR.md              restaurar copia, panel por defecto y .bak
    docs/MEDIDAS.md               medidas reales de la barra
    LICENSE / NOTICE              MIT para scripts/docs; créditos de terceros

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

Si `xfce4-docklike-plugin` no está en los repos de esa Debian, o no se puede usar sudo,
instalarlo a nivel usuario (sin root) con el `.deb` de la suite instalada:

    ./scripts/docklike-sin-root.sh            # baja el .deb de apt, extrae y comprueba ldd
    ./scripts/docklike-sin-root.sh --simular  # enseña lo que haría
    ./scripts/docklike-sin-root.sh --deb /ruta/xfce4-docklike-plugin_*.deb

El repo NO vendoriza `libdocklike.so` (ataba el repo a una versión/arquitectura de
Debian). El script detecta el multiarch dentro del `.deb`, instala en
`~/.local/share/xfce4/panel/plugins/docklike.desktop` y
`~/.local/lib/<multiarch>/xfce4/panel/plugins/libdocklike.so`, y comprueba `ldd`. Si el
paquete del sistema ya está instalado por apt, no hace falta copia de usuario.

## 2. Backup

    CFG=~/.config/xfce4/xfconf/xfce-perchannel-xml
    cp -a $CFG/xfce4-panel.xml $CFG/xfce4-panel.xml.bak-$(date +%Y%m%d-%H%M%S)
    cp -a $CFG/xfce4-desktop.xml $CFG/xfce4-desktop.xml.bak-$(date +%Y%m%d-%H%M%S)

`install.sh` además guarda una copia completa previa de `.config/xfce4`,
`.config/xfce4-docklike-plugin` y `.config/gtk-3.0` en
`~/.cache/xfce-w11/escritorio-antes-<fecha>.tar.gz` (restaurable con
`./scripts/desinstalar.sh`; ver `docs/REVERTIR.md`).

## 3. Aplicar

Camino corto: `./scripts/install.sh --check` y `./scripts/install.sh` (hace backup
completo + `.bak`, instala docklike/icono/rc/CSS, importa los dos canales con
`xfconf_import.py` y ejecuta `xfce4-panel -r`). Con `--dry-run` no toca nada.

Pasos manuales equivalentes (si se prefiere):

    ./scripts/docklike-sin-root.sh
    install -Dm644 config/win11-start.svg ~/.local/share/icons/win11-start.svg
    install -Dm644 config/docklike-14.rc ~/.config/xfce4/panel/docklike-14.rc
    install -Dm644 config/docklike-gtk.css ~/.config/xfce4-docklike-plugin/gtk.css
    install -Dm644 config/whisker-gtk.css ~/.config/gtk-3.0/gtk.css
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
- panel-1 (fondo de toda la barra): `position 'p=8;x=534;y=749'` (SW abajo-izq), `length 100`
  (%), `length-adjust true`, `size 44`, `icon-size 26`, `mode 0`, `position-locked true`,
  `background-style 1`, `background-rgba [0.12549019607843137 x3, 1]` (= `#202020` opaco),
  `autohide-behavior 0`, `nrows 1`.
  `plugin-ids`: `24` sep expand, `3` whiskermenu, `14` docklike, `35` sep expand. Solo 4
  plugins: los dos separadores expand centran el grupo en la pantalla entera. Sin
  separadores fijos de relleno (el perfil publicado traía ~33); MATE Terminal va dentro de
  docklike (`pinned`), sin lanzador 18.
- panel-2 (derecha, superpuesto a panel-1): `position 'p=4;x=1217;y=749'` (SE abajo-der),
  `length 21.742313323572475`, `size 44`, `icon-size 18`, `length-adjust true`,
  `position-locked true`, `background-style 1`, `background-rgba
  [0.12549019607843137 x3, 1]` (mismo `#202020` opaco; tapa la parte derecha de panel-1).
  `plugin-ids`: 4 sep expand, **1 systray**, **20 pulseaudio**, 21 sep, **22 clock**, 23 sep.
  Sin plugin 16 xkb (indicador de idioma eliminado). Sin separadores 6/17/19: eran
  3 x 8 = 24 px de hueco entre bluetooth y el altavoz (ahora quedan ~19 px, como en la
  captura de Windows; entre altavoz y reloj quedan ~26 px).
- Centrado y ligereza: panel-1 ocupa el 100 % y el grupo queda centrado en la pantalla con
  solo dos `separator expand` (24 y 35). panel-2 se superpone a la derecha (mismo color
  opaco) y aporta la bandeja/reloj. Así no hacen falta los ~35 separadores fijos de relleno
  del perfil publicado: 10 plugins en total (antes 45) y XML de ~6,5 KB (antes ~16 KB).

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
    "xfce4-docklike-plugin/gtk.css")`). Regla (con `border: 0` para que el tema GTK no
    añada borde ni cambie el paso):
    `#docklike-plugin button.group { border: 0; padding-left: 8px; padding-right: 8px;
    padding-top: 0; padding-bottom: 0; margin: 0; min-width: 0; min-height: 0; }`.
    Cada botón mide 24 + 8 + 8 = 40 px y el box de docklike añade `mPanelSize/10 = 4` px de
    separación entre botones -> centros cada 44 px.
  - `~/.config/gtk-3.0/gtk.css`: `#whiskermenu-button { border: 0;
    padding-left: 11px; padding-right: 11px; min-width: 0; }`. El icono del botón Whisker
    usa `panel-1/icon-size` (26 -> 24 px visuales del SVG); con este padding el botón mide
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

- **Resolución distinta de 1360x768**: panel-1 sigue al 100 % y el grupo se centra solo.
  panel-2 va en porcentaje (21.7423 %): si la bandeja/reloj no caben con fuentes más
  grandes, subir ese porcentaje; el fondo es opaco del mismo color y no hay costura.
- **Apps que no existan** (vivaldi, ghostty, telegram, firefox-esr, mate-terminal): quitar
  su `.desktop` de `favorites` (whisker) y de `pinned` (docklike rc) y sustituir por las
  instaladas. Para comprobar que un icono existe:
  `python3 -c "import gi; gi.require_version('Gtk','3.0'); from gi.repository import Gtk; print(Gtk.IconTheme.get_default().lookup_icon('vivaldi',48,0))"`
- **Tema/iconos**: no se cambia el tema GTK ni el de iconos; el layout funciona con el que
  haya (en el host original Newaita-reborn-mint-dark).
- **Compositor**: el fondo del panel es ahora opaco (`#202020`, alfa 1.0); el compositor de
  xfwm4 (`xfwm4 /general/use_compositing true`, por defecto) puede quedar activo sin afectar.

## 6. Verificación (obligatoria)

    ./scripts/verificar.sh
    # lee xfconf, captura la barra en ~/.cache/xfce-w11/ y MIDE iconos y paso:
    # espera barra #202020, fondo #000000, paso 44,0 px y alturas <= 26 px.

Comprobación manual equivalente:

    pgrep -a -f wrapper-2.0 | sed 's/.*plugins\///' | cut -c1-60
    # deben verse: whiskermenu, docklike, systray, pulseaudio (y los que haya)

    xfce4-screenshooter -f -s /tmp/escritorio.png     # capturar y mirar con visión
    # (si la ventana del terminal tapa el escritorio: xdotool windowminimize <id>,
    #  capturar, y xdotool windowactivate <id>; NO clicar a ciegas en la barra)

Comprobar en la captura: barra inferior de 44 px (y=724..767 en 768 de alto) de color
`#202020` (rgb 32,32,32), fondo `#000000` (0,0,0) en xfconf, iconos centrales de 24 px con
centros cada 44 px y grupo a ±10 px del centro, iconos derecha ~18 px en una fila, reloj
`HH:MM` 24 h grande y sin fecha, sin icono de widget en el extremo izquierdo. El panel-1 y
el panel-2 se ven como una sola barra continua (sin línea vertical en el corte).
Comprobar persistencia:

    xfconf-query -c xfce4-panel -p /panels/panel-1/size          # 44
    xfconf-query -c xfce4-panel -p /panels/panel-1/icon-size     # 26
    xfconf-query -c xfce4-panel -p /panels/panel-2/icon-size     # 18
    xfconf-query -c xfce4-panel -p /panels/panel-1/background-rgba   # 0.12549 x3, 1
    xfconf-query -c xfce4-panel -p /plugins/plugin-22/digital-layout   # 3
    xfconf-query -c xfce4-desktop -p /backdrop/screen0/monitor${MON}/workspace0/rgba1  # 0,0,0,1

## 7. Problemas conocidos

- Un tema GTK con borde en los botones (p. ej. Adwaita-dark) suma 2 px por botón y el paso
  pasa a 46 px; por eso los CSS llevan `border: 0`. `verificar.sh` lo detecta.
- El plugin `xkb` (id 16) ya no forma parte de la barra (se eliminó a petición del
  operador). No recrearlo; si aparece, borrar el 16 de `panel-2/plugin-ids` y
  `/plugins/plugin-16`.
- Con `systray/single-row=false` y barra de 44 px los iconos se parten en dos filas: dejar
  `single-row=true`. Con `square-icons=true` se separan demasiado.
- Los iconos XEmbed (p. ej. nm-applet) y SNI (hex, blueman) tardan 2-4 s en reregistrarse
  tras `xfce4-panel -r`; esperar antes de capturar.
- Si se usó el fondo del perfil publicado original: no incluirlo; el operador quiere color
  sólido.
- Reversión: `./scripts/desinstalar.sh` restaura la última copia completa;
  `./scripts/desinstalar.sh --panel` deja el panel por defecto. También sirven las copias
  `.bak-<fecha>` de los XML y `xfce4-panel -r` (ver `docs/REVERTIR.md`).
- Más trampas y detalles: `docs/TRAMPAS.md` y `docs/MEDIDAS.md`.

## 8. Origen

Base: perfil `xfce4-panel-profiles` "Windows 11" publicado en Reddit r/xfce `wc77ve`
(espejo en foro Zorin, hilo 51780; `profiles/windows11-1366/config.txt`), adaptado al
host original (mini, 1360x768): sin widget del tiempo ni power-manager, barra 44 px
`#202020`, iconos 24 px con paso 44 px (26/18 en panel), reloj solo hora Sans Bold 16,
fondo sólido `#000000`, panel-1 al 100 % con 4 plugins y panel-2 superpuesto al 21.7423 %
(10 plugins activos en total).
