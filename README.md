# xfce-desktop-layout — barra tipo Windows 11 para XFCE (host mini)

Barra inferior tipo Windows 11 sobre XFCE 4.20 (Debian 13, X11, pantalla 1360x768):

- Barra de 44 px, color `#202020` opaco (rgb 32,32,32), en dos paneles enrasados:
  - panel-1 (78,4 %): grupo centrado con Whisker Menu (logo Windows 11) y docklike
    (fijados: Vivaldi, Firefox ESR, Thunar, Ghostty, Telegram + MATE Terminal).
  - panel-2 (21,7 %): bandeja del sistema (red, bluetooth, hex), volumen,
    micrófono (indicador de grabación de PulseAudio) y reloj.
- Iconos centrales de 24 px con paso de 44 px entre centros (20 px de hueco): docklike con
  `forceIconSize=true` + `iconSize=24` y padding lateral de 8 px por CSS; botón Whisker con
  `panel-1/icon-size=26` y padding lateral de 11 px por CSS.
  Iconos de la derecha pequeños (`panel-2/icon-size=18`), bandeja en una fila
  (`systray/single-row=true`).
- Reloj: solo hora, `%H:%M` 24 h, `Sans Bold 16`, sin fecha (`digital-layout=3`).
- Sin widget del tiempo y sin fondo de imagen: escritorio sólido negro puro `#000000`
  (`rgba1` 0/0/0/1).

## Origen

Base: perfil publicado de `xfce4-panel-profiles` para Windows 11 (Reddit r/xfce `wc77ve`,
espejo en el foro de Zorin, hilo 51780; archivo 1366x768 en `profiles/windows11-1366/config.txt`),
volcado con `scripts/apply_panel_profile.py` y adaptado a este equipo (ver más abajo).
El plugin `xfce4-docklike-plugin` (0.4.3-1+b1, Debian trixie) va en `vendor/docklike/` y se
instala a nivel usuario en `~/.local` (sin sudo; xfce4-panel carga plugins de
`~/.local/share/xfce4/panel/plugins` y `~/.local/lib/x86_64-linux-gnu/xfce4/panel/plugins`).
El icono `config/win11-start.svg` es propio (cuatro paneles azules).

Colores y medidas tomados de una captura real de Windows 11 a 1360x768: barra `#202020`,
escritorio `#000000`, iconos de 24 px y centros separados 44 px.

## Contenido

    PROMPT.md                     prompt autocontenido para recrear este escritorio en
                                  cualquier Debian con XFCE (material, valores, verificación)
    config/xfce4-panel.xml        canal xfce4-panel completo (panel, plugins, whisker)
    config/xfce4-desktop.xml      canal xfce4-desktop (fondo solido #000000)
    config/docklike-14.rc         fijados, indicador y tamano de icono de docklike (plugin 14)
    config/docklike-gtk.css       padding de los botones de docklike (iconos 24 px, paso 44 px)
    config/whisker-gtk.css        padding del boton Whisker (mismo paso que docklike)
    config/win11-start.svg        icono del boton de inicio
    vendor/docklike/              .desktop y libdocklike.so del .deb de trixie
    profiles/windows11-1366/      config.txt del perfil publicado original
    scripts/install.sh            instala todo (copias .bak-<fecha> + xfconf + panel -r)
    scripts/xfconf_import.py      vuelca un XML de canal con xfconf-query
    scripts/apply_panel_profile.py  convierte un config.txt de xfce4-panel-profiles

## Instalar

    bash scripts/install.sh

Requiere XFCE 4.20 con whiskermenu, systray y pulseaudio (estandar en Debian 13).
Hace copia `*.bak-<fecha>` de `~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-{panel,desktop}.xml`
y de los dos `gtk.css` que instala.

En otro Debian con XFCE: copiar el repo a la maquina y seguir `PROMPT.md` (mismos pasos,
mas comprobaciones de paquetes, monitor y ajuste de resolucion).

## Revertir

    CFG=~/.config/xfce4/xfconf/xfce-perchannel-xml
    cp -a $CFG/xfce4-panel.xml.bak-<fecha> $CFG/xfce4-panel.xml
    cp -a $CFG/xfce4-desktop.xml.bak-<fecha> $CFG/xfce4-desktop.xml
    xfce4-panel -r

## Ajustes hechos sobre el perfil publicado

- Tiempo (plugin 54) fuera; power-manager (18) fuera (sobremesa sin bateria).
- Barra 36 -> 44 px; `panel-1/icon-size` 24 -> 26 (solo afecta al logo Whisker, que sale de
  24 px visuales con el SVG de 48); `panel-2/icon-size` 31 -> 18.
- Docklike: `forceIconSize=true` + `iconSize=24` en el rc (evita el calculo automatico
  `>41: size*0.8`, que daba 35 px); CSS `~/.config/xfce4-docklike-plugin/gtk.css` con
  `padding-left/right: 8px` en `#docklike-plugin button.group` (boton de 40 px; el box de
  docklike anade `size/10 = 4` px de separacion -> paso 44 px).
- Separador 15 (entre Whisker y docklike) eliminado: sus 6 px sobraban para el paso de 44 px.
  Boton Whisker con CSS `~/.config/gtk-3.0/gtk.css`:
  `#whiskermenu-button { padding-left:11px; padding-right:11px; min-width:0; }` (ancho 48 px
  -> centro del logo a 44 px del primer icono de docklike).
- Reloj: de `%I:%M %p` en una linea a `%H:%M` solo hora, `Sans Bold 16`.
- Bandeja sin listas heredadas de iconos ocultos; `single-row=true` para una sola fila.
  Separadores 6, 17 y 19 de panel-2 eliminados: entre bluetooth y altavoz habia 44 px
  (24 px de 3 separadores de 8 px + margenes) y quedan 19 px.
- Fondo: sin imagen, solido negro puro `#000000` (via `rgba1` [0,0,0,1], `color-style=0`,
  `image-style=0`, `last-image=''`). Barra `#202020` opaca (`background-rgba`
  [0.12549019607843137 x3, 1]).
- Panel-1 a 78,4 % (no 78,2577) para solapar 1 px el corte con panel-2.
