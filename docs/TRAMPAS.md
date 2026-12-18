# Trampas encontradas (y como se resuelven aqui)

Resumen practico para no repetir fallos. Las medidas reales estan en `MEDIDAS.md`.

## Colores y fondo

- La barra son dos paneles: `panel-1` al 100 % (fondo `#202020` opaco, grupo centrado
  con dos separadores expand) y `panel-2` al 21.7423 % superpuesto a la derecha con el
  mismo color opaco (bandeja+reloj). Ambos con `background-style=1` y `background-rgba`
  [0.12549019607843137 x3, 1] (= `#202020`). Si `panel-1` no llega al 100 % hay que
  ajustar relleno; con el 100 % el grupo queda centrado en la pantalla sin separadores
  fijos (de 45 plugins se paso a 10 y el XML de 16 KB a 6,5 KB).
- Escritorio negro puro: `/backdrop/.../rgba1` [0,0,0,1], `color-style=0`,
  `image-style=0`, `last-image=''`. Si `last-image` se queda como `empty` (sin
  cadena vacia), xfdesktop puede volver al fondo de Debian.
- `/panels/dark-mode true` es global del panel; si se activa con un tema claro,
  XFCE puede cambiar el tema GTK a `Adwaita-dark`. No tocar el tema del
  escritorio desde este repo sin querer.

## Iconos de los lanzadores y separacion (24 px, paso 44 px)

- docklike ignora `icon-size` del panel: su tamano sale de
  `forceIconSize=true` + `iconSize=24` en
  `~/.config/xfce4/panel/docklike-<id>.rc`. Sin `forceIconSize`, con barra de
  44 px aplica `size*0.8` -> 35 px.
- El CSS de docklike vive en `~/.config/xfce4-docklike-plugin/gtk.css` (cuelga
  de `~/.config`, NO de `~/.config/xfce4`):
  `#docklike-plugin button.group { border: 0; padding-left: 8px;
  padding-right: 8px; padding-top: 0; padding-bottom: 0; margin: 0;
  min-width: 0; min-height: 0; }`.
  Con icono de 24 px el boton mide 40 px y el box de docklike anade
  `mPanelSize/10 = 4` px -> centros cada 44 px.
- **`border: 0` es imprescindible para que sea independiente del tema GTK**:
  con un tema que ponga borde de 1 px (p. ej. `Adwaita-dark`) cada boton crece
  2 px y el paso pasa a 46 px. Paso comprobado con `verificar.sh`.
- El boton de Inicio (Whisker) usa `panel-1/icon-size` (26 -> 24 px visuales
  del SVG de 48) y el CSS `~/.config/gtk-3.0/gtk.css`:
  `#whiskermenu-button { border: 0; padding-left: 11px; padding-right: 11px;
  min-width: 0; }` -> boton de 48 px; centro del logo a 44 px del primero de
  docklike. Sin `border: 0` el tema suma 2 px y el paso tambien cambia.
- Los `separator` internos (`style=0`, `expand=false`) ocupan 8 px aunque no se
  vean (`SEPARATOR_SIZE` en xfce4-panel 4.20). Habia un separador 15 entre
  Whisker y docklike y tres (6, 17, 19) entre la bandeja y el altavoz: se
  quitaron. Huecos actuales: 19 px bluetooth-altavoz y ~26 px altavoz-reloj.
- docklike guarda en `~/.config/xfce4/panel/docklike-<id>.rc` (grupo `[user]`);
  `pinned` son ids de `.desktop` SIN extension y en ese orden. No recarga en
  caliente: hace falta `xfce4-panel -r`.

## Bandeja y reloj

- `systray/square-icons true` reserva una casilla cuadrada por icono y los separa
  mucho; dejar `square-icons false` y `single-row true` (con 44 px y dos filas
  los iconos se parten).
- Los iconos XEmbed (nm-applet) y SNI (hex, blueman) tardan 2-4 s en
  reregistrarse tras `xfce4-panel -r`; esperar antes de capturar.
- El indicador de microfono rojo de pulseaudio es grabacion activa
  (`pactl list short source-outputs`), no un fallo.
- El plugin `xkb` (id 16) se elimino a peticion del operador: no esta en
  `panel-2/plugin-ids`. Si reaparece, quitar el 16 de la lista y borrar
  `/plugins/plugin-16` (antes desaparecia solo tras `xfce4-panel -r`).
- Reloj: `digital-layout=3` es solo hora (0 fecha+hora, 1 hora+fecha, 2 fecha,
  3 hora); `digital-time-format '%H:%M'`, `Sans Bold 16`.

## Escritorio

- Iconos especiales ocultos con `/desktop-icons/file-icons/`: `show-filesystem`,
  `show-removable`, `show-trash`, `show-home` a `false`. Se aplica en vivo.
- **`xfdesktop --quit` deja el escritorio sin gestor y el compositor llena la
  pantalla de estelas**: al cerrar o redimensionar cualquier ventana (Firefox,
  Vivaldi, Ghostty) quedan copias de la ventana anterior y el escritorio
  parpadea. No es el tema ni la GPU: falta la ventana de escritorio que xfwm4
  pinta por debajo. Comprobarlo: `pgrep -x xfdesktop` (vacio = mal) y
  `xprop -root XFCE_DESKTOP_WINDOW` -> `xwininfo -id 0x... | grep 'Map State'`
  debe dar `IsViewable`. En xfdesktop 4.20 `_XROOTPMAP_ID` en `0x0` es normal:
  pinta el fondo en su propia ventana (`_NET_WM_WINDOW_TYPE_DESKTOP`).
- Para ocultar iconos **no** se mata xfdesktop: se tocan las claves de arriba y
  `xfdesktop --reload`. Relanzarlo desde una sesion de agente: `xfdesktop &`
  muere con el scope; usar
  `systemd-run --user --collect --unit=xfdesktop --setenv=DISPLAY=:0 --setenv=DBUS_SESSION_BUS_ADDRESS="$DBUS_SESSION_BUS_ADDRESS" /usr/bin/xfdesktop`.
  xfce4-session lo arranca al iniciar sesion (`Client4_Command` en
  `/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfce4-session.xml`), pero eso no
  arregla una sesion en marcha.

## Verificacion

- `scripts/verificar.sh` lee xfconf, captura el escritorio y segmenta la barra
  por columnas (umbral de diferencia >25 frente al fondo `#202020`). El bloque
  de una app activa/abierta incluye la linea indicadora inferior: para medir el
  tamano del icono se ignoran los ultimos 8 px de la barra.
- No fiarse de un pixel del escritorio en la captura si hay una ventana
  maximizada: el fondo negro se comprueba en xfconf (`rgba1`).

## Instalacion sin root

- `scripts/docklike-sin-root.sh` baja el `.deb` de `xfce4-docklike-plugin` con
  `apt-get download`, detecta el multiarch por la ruta dentro del `.deb` y lo
  deja en `~/.local/share/xfce4/panel/plugins/` y
  `~/.local/lib/<multiarch>/xfce4/panel/plugins/`. Si el sistema ya lo tiene
  instalado por apt, no hace falta copia de usuario.
- No vendorizar `libdocklike.so` en el repo: ata el repo a una version y
  arquitectura de Debian.
