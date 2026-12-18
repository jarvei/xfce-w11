# xfce-desktop-layout — barra tipo Windows 11 para XFCE (host mini)

Barra inferior tipo Windows 11 sobre XFCE 4.20 (Debian 13, X11, pantalla 1360x768):

- Barra de 44 px, color `#202020` opaco (rgb 32,32,32), en dos paneles enrasados:
  - panel-1 (100 %, fondo de toda la barra): grupo centrado con Whisker Menu (logo
    Windows 11) y docklike (fijados: Vivaldi, Firefox ESR, Thunar, Ghostty, Telegram
    + MATE Terminal); solo 4 plugins (separador expand, whisker, docklike, separador expand).
  - panel-2 (21,7 %, superpuesto a la derecha con el mismo fondo): bandeja del sistema
    (red, bluetooth, hex), volumen, micrófono (indicador de grabación de PulseAudio) y reloj.
- Iconos centrales de 24 px con paso de 44 px entre centros (20 px de hueco): docklike con
  `forceIconSize=true` + `iconSize=24` y padding lateral de 8 px por CSS; botón Whisker con
  `panel-1/icon-size=26` y padding lateral de 11 px por CSS. Los CSS llevan `border: 0`
  para que el paso de 44 px no dependa del tema GTK.
  Iconos de la derecha pequeños (`panel-2/icon-size=18`), bandeja en una fila
  (`systray/single-row=true`).
- Reloj: solo hora, `%H:%M` 24 h, `Sans Bold 16`, sin fecha (`digital-layout=3`).
- Sin widget del tiempo y sin fondo de imagen: escritorio sólido negro puro `#000000`
  (`rgba1` 0/0/0/1). Ocultos los iconos especiales del escritorio (Sistema de archivos,
  Volumen, Papelera y Carpeta personal).

## Origen

Base: perfil publicado de `xfce4-panel-profiles` para Windows 11 (Reddit r/xfce `wc77ve`,
espejo en el foro de Zorin, hilo 51780; archivo 1366x768 en `profiles/windows11-1366/config.txt`),
volcado con `scripts/apply_panel_profile.py` y adaptado a este equipo (ver más abajo).
El icono `config/win11-start.svg` es propio (cuatro paneles azules).

Colores y medidas tomados de una captura real de Windows 11 a 1360x768: barra `#202020`,
escritorio `#000000`, iconos de 24 px y centros separados 44 px.

`xfce4-docklike-plugin` no se vendoriza en el repo: `scripts/docklike-sin-root.sh` usa el
paquete del sistema si está instalado por apt o, si no, descarga el `.deb` de la suite
Debian instalada y lo deja en `~/.local` (sin sudo, detectando el multiarch).

## Contenido

    PROMPT.md                     prompt autocontenido para recrear este escritorio en
                                  cualquier Debian con XFCE (material, valores, verificación)
    config/xfce4-panel.xml        canal xfce4-panel completo (panel, plugins, whisker)
    config/xfce4-desktop.xml      canal xfce4-desktop (fondo solido #000000 e iconos ocultos)
    config/docklike-14.rc         fijados, indicador y tamano de icono de docklike (plugin 14)
    config/docklike-gtk.css       padding/borde de los botones de docklike (24 px, paso 44 px)
    config/whisker-gtk.css        padding/borde del boton Whisker (mismo paso que docklike)
    config/win11-start.svg        icono del boton de inicio
    profiles/windows11-1366/      config.txt del perfil publicado original
    scripts/install.sh            instala todo (--check, --dry-run, copia completa + .bak)
    scripts/desinstalar.sh        restaura la ultima copia o deja el panel por defecto
    scripts/verificar.sh          comprueba xfconf y MIDE la barra en una captura
    scripts/docklike-sin-root.sh  instala docklike en ~/.local desde el .deb de apt
    scripts/_comun.sh             funciones compartidas por los scripts
    scripts/xfconf_import.py      vuelca un XML de canal con xfconf-query (--dry-run)
    scripts/apply_panel_profile.py  convierte un config.txt de xfce4-panel-profiles
    docs/TRAMPAS.md               fallos conocidos y como se resuelven
    docs/REVERTIR.md              restaurar copia, panel por defecto y .bak
    docs/MEDIDAS.md               medidas reales de la barra
    LICENSE / NOTICE              MIT para scripts/docs; creditos de terceros

## Instalar

    ./scripts/install.sh --check      # comprueba sin tocar nada
    ./scripts/install.sh --dry-run    # enseña lo que haria
    ./scripts/install.sh

Requiere XFCE 4.20 con whiskermenu, systray y pulseaudio (estandar en Debian 13) y, para
`verificar.sh`, Pillow. Antes de tocar nada guarda una copia completa en
`~/.cache/xfce-w11/escritorio-antes-<fecha>.tar.gz` y copias `.bak-<fecha>` de los dos
canales XML y de los dos `gtk.css`. Despues importa los canales con `xfconf_import.py` y
recarga el panel (`xfce4-panel -r`).

En otro Debian con XFCE: copiar el repo a la maquina y seguir `PROMPT.md` (mismos pasos,
mas comprobaciones de paquetes, monitor y ajuste de resolucion).

## Verificar

    ./scripts/verificar.sh

Lee xfconf, saca una captura de la barra en `~/.cache/xfce-w11/` y mide los bloques del
grupo central (iconos, alturas y paso entre centros) y los del lado derecho; comprueba
barra `#202020`, fondo `#000000`, paso 44 px y alturas <= 26 px. Sale con codigo 1 si algo
no cuadra (`--sin-fallar` solo informa).

## Revertir

    ./scripts/desinstalar.sh          # restaura la ultima copia completa
    ./scripts/desinstalar.sh --panel  # deja el panel por defecto de XFCE

Detalles y restauracion manual en `docs/REVERTIR.md`.

## Ajustes hechos sobre el perfil publicado

- Tiempo (plugin 54) fuera; power-manager (18) fuera (sobremesa sin bateria).
- Barra 36 -> 44 px; `panel-1/icon-size` 24 -> 26 (solo afecta al logo Whisker, que sale de
  24 px visuales con el SVG de 48); `panel-2/icon-size` 31 -> 18.
- Docklike: `forceIconSize=true` + `iconSize=24` en el rc (evita el calculo automatico
  `>41: size*0.8`, que daba 35 px); CSS `~/.config/xfce4-docklike-plugin/gtk.css` con
  `border: 0` y `padding-left/right: 8px` en `#docklike-plugin button.group` (boton de
  40 px; el box de docklike anade `size/10 = 4` px de separacion -> paso 44 px). El
  `border: 0` hace que un tema con borde de 1 px (p. ej. Adwaita-dark) no rompa el paso.
- Separador 15 (entre Whisker y docklike) eliminado: sus 6 px sobraban para el paso de 44 px.
  Boton Whisker con CSS `~/.config/gtk-3.0/gtk.css`:
  `#whiskermenu-button { border:0; padding-left:11px; padding-right:11px; min-width:0; }`
  (ancho 48 px -> centro del logo a 44 px del primer icono de docklike).
- Reloj: de `%I:%M %p` en una linea a `%H:%M` solo hora, `Sans Bold 16`.
- Bandeja sin listas heredadas de iconos ocultos; `single-row=true` para una sola fila.
  Separadores 6, 17 y 19 de panel-2 eliminados: entre bluetooth y altavoz habia 44 px
  (24 px de 3 separadores de 8 px + margenes) y quedan 19 px.
- Indicador de idioma (xkb, plugin 16) eliminado a peticion del operador.
- Iconos especiales del escritorio (filesystem, removable, trash, home) ocultos.
- Fondo: sin imagen, solido negro puro `#000000` (via `rgba1` [0,0,0,1], `color-style=0`,
  `image-style=0`, `last-image=''`). Barra `#202020` opaca (`background-rgba`
  [0.12549019607843137 x3, 1]).
- Optimizado: panel-1 a 100 % de ancho con el grupo centrado por dos separadores expand
  y panel-2 (21,7423 %) superpuesto a la derecha con el mismo color opaco. Se eliminan los
  35 separadores fijos de relleno del perfil publicado: 45 plugins -> 10 y el XML del panel
  baja de 16 KB a 6,5 KB.

## Licencia y creditos

MIT para scripts, configuracion y documentacion (ver `LICENSE` y `NOTICE`). XFCE y
xfce4-docklike-plugin son de terceros con sus propias licencias.
