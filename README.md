# xfce-desktop-layout — barra tipo Windows 11 para XFCE (host mini)

Barra inferior tipo Windows 11 sobre XFCE 4.20 (Debian 13, X11, pantalla 1360x768):

- Barra de 44 px, negro al 93 %, en dos paneles enrasados:
  - panel-1 (78,4 %): grupo centrado con Whisker Menu (logo Windows 11) y docklike
    (fijados: Vivaldi, Firefox ESR, Thunar, Ghostty, Telegram + lanzador MATE Terminal).
  - panel-2 (21,7 %): bandeja del sistema (red, bluetooth, hex), idioma (xkb), volumen,
    micrófono (indicador de grabación de PulseAudio) y reloj.
- Iconos centrales 36-35 px (`panel-1/icon-size=36`; docklike usa `size*0.8` con barra >41).
  Iconos de la derecha pequeños (`panel-2/icon-size=18`), bandeja en una fila
  (`systray/single-row=true`).
- Reloj: solo hora, `%H:%M` 24 h, `Sans Bold 16`, sin fecha (`digital-layout=3`).
- Sin widget del tiempo y sin fondo de imagen: escritorio sólido `#0e0e10`
  (`rgba1` 0.0549/0.0549/0.06275).

## Origen

Base: perfil publicado de `xfce4-panel-profiles` para Windows 11 (Reddit r/xfce `wc77ve`,
espejo en el foro de Zorin, hilo 51780; archivo 1366x768 en `profiles/windows11-1366/config.txt`),
volcado con `scripts/apply_panel_profile.py` y adaptado a este equipo (ver más abajo).
El plugin `xfce4-docklike-plugin` (0.4.3-1+b1, Debian trixie) va en `vendor/docklike/` y se
instala a nivel usuario en `~/.local` (sin sudo; xfce4-panel carga plugins de
`~/.local/share/xfce4/panel/plugins` y `~/.local/lib/x86_64-linux-gnu/xfce4/panel/plugins`).
El icono `config/win11-start.svg` es propio (cuatro paneles azules).

## Contenido

    PROMPT.md                     prompt autocontenido para recrear este escritorio en
                                  cualquier Debian con XFCE (material, valores, verificación)
    config/xfce4-panel.xml        canal xfce4-panel completo (panel, plugins, whisker)
    config/xfce4-desktop.xml      canal xfce4-desktop (fondo solido #0e0e10)
    config/docklike-14.rc         fijados e indicador de docklike (plugin 14)
    config/win11-start.svg        icono del boton de inicio
    panel/launcher-18/            lanzador MATE Terminal anadido al grupo central
    vendor/docklike/              .desktop y libdocklike.so del .deb de trixie
    profiles/windows11-1366/      config.txt del perfil publicado original
    scripts/install.sh            instala todo (copias .bak-<fecha> + xfconf + panel -r)
    scripts/xfconf_import.py      vuelca un XML de canal con xfconf-query
    scripts/apply_panel_profile.py  convierte un config.txt de xfce4-panel-profiles

## Instalar

    bash scripts/install.sh

Requiere XFCE 4.20 con whiskermenu, systray, xkb y pulseaudio (estandar en Debian 13).
Hace copia `*.bak-<fecha>` de `~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-{panel,desktop}.xml`.

En otro Debian con XFCE: copiar el repo a la maquina y seguir `PROMPT.md` (mismos pasos,
mas comprobaciones de paquetes, monitor y ajuste de resolucion).

## Revertir

    CFG=~/.config/xfce4/xfconf/xfce-perchannel-xml
    cp -a $CFG/xfce4-panel.xml.bak-<fecha> $CFG/xfce4-panel.xml
    cp -a $CFG/xfce4-desktop.xml.bak-<fecha> $CFG/xfce4-desktop.xml
    xfce4-panel -r

## Ajustes hechos sobre el perfil publicado

- Tiempo (plugin 54) fuera; power-manager (18) fuera (sobremesa sin bateria).
- Barra 36 -> 44 px; `panel-1/icon-size` 24 -> 36; `panel-2/icon-size` 31 -> 18.
  (Con 36 px docklike dejaba los iconos en 24 clavados: `<=38:24`, `<=41:32`, `>41:size*0.8`.)
- Reloj: de `%I:%M %p` en una linea a `%H:%M` solo hora, `Sans Bold 16`.
- Bandeja sin listas heredadas de iconos ocultos; `single-row=true` para una sola fila.
- Fondo: sin imagen, solido `#0e0e10` (via `rgba1`, `color-style=0`, `image-style=0`,
  `last-image=''`).
- Panel-1 a 78,4 % (no 78,2577) para solapar 1 px el corte con panel-2.
