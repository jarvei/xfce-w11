# Volver atras

## Restaurar la ultima copia completa

`scripts/install.sh` guarda ANTES de tocar nada un archivo con
`~/.config/xfce4`, `~/.config/xfce4-docklike-plugin` y `~/.config/gtk-3.0` en:

    ~/.cache/xfce-w11/escritorio-antes-<AAAAMMDD-HHMMSS>.tar.gz

Para restaurarlo (y quitar el CSS, el icono y el plugin docklike de usuario):

    ./scripts/desinstalar.sh

Pide confirmacion; `--si` no pregunta y `--dry-run` solo enseña los comandos.
Restaura tambien el fondo y los iconos del escritorio que hubiera antes.

A mano:

    tar tzf ~/.cache/xfce-w11/escritorio-antes-<fecha>.tar.gz | head
    tar xzf ~/.cache/xfce-w11/escritorio-antes-<fecha>.tar.gz -C "$HOME"
    rm -f ~/.config/xfce4-docklike-plugin/gtk.css ~/.config/gtk-3.0/gtk.css
    rm -f ~/.local/share/icons/win11-start.svg
    rm -f ~/.local/lib/*/xfce4/panel/plugins/libdocklike.so
    rm -f ~/.local/share/xfce4/panel/plugins/docklike.desktop
    xfce4-panel -r

## Dejar el panel por defecto de XFCE

Si no hay copia completa o se quiere un panel limpio (borra el canal
`xfce4-panel`, incluidos plugins e ids; no toca el fondo del escritorio):

    ./scripts/desinstalar.sh --panel

O a mano:

    xfce4-panel --quit
    xfconf-query -c xfce4-panel -p / -r -R
    xfce4-panel -r

## Copias .bak por fichero

Ademas del tar, `install.sh` deja `.bak-<fecha>` de:

- `~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml`
- `~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml`
- `~/.config/xfce4-docklike-plugin/gtk.css`
- `~/.config/gtk-3.0/gtk.css`

Restaurar solo un canal:

    CFG=~/.config/xfce4/xfconf/xfce-perchannel-xml
    cp -a $CFG/xfce4-panel.xml.bak-<fecha> $CFG/xfce4-panel.xml
    cp -a $CFG/xfce4-desktop.xml.bak-<fecha> $CFG/xfce4-desktop.xml
    xfce4-panel -r
