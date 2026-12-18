# Medidas de referencia (mini, 1360x768)

Captura real de Windows 11 a 1360x768 usada como referencia: barra `#202020`
(interior rgb 32,32,32) con borde superior de 1 px `#424242` y 48 px de alto;
escritorio `#000000`; iconos de lanzadores de 24 px con centros cada 44 px
(20 px de hueco entre iconos).

En este XFCE la barra se deja en 44 px (sin el borde superior) y los valores
medidos con `scripts/verificar.sh` son:

- panel-1 y panel-2: `size=44`; panel-1 `length=100` (fondo completo) y panel-2
  `length=21.7423` superpuesto a la derecha. 10 plugins activos en total.
- Barra: color de fondo rgb(32,32,32) = `#202020`, opaco.
- Escritorio: `rgba1` [0,0,0,1] = `#000000`.
- `panel-1/icon-size=26` -> logo Whisker 24 px visuales; `panel-2/icon-size=18`.
- docklike: `forceIconSize=true`, `iconSize=24`; boton 40 px + 4 px de
  separacion -> centros cada 44,0 px; alturas visuales de icono 18-24 px.
- Bandeja derecha: iconos de red/bluetooth 16-19 px, altavoz 14-16 px, reloj
  `Sans Bold 16` (~15 px de digito). Huecos: 19 px bluetooth-altavoz y ~26 px
  altavoz-reloj.
- Grupo central de 7 iconos (Inicio + 6 fijados), centros en x 549.5..813.5, centro
  del grupo 681.5 ~= 1360/2.

Nota: la altura visual de cada icono depende del glifo (el de Telegram o
Thunar no llena la caja de 24); el paso entre centros es el valor fiable para
comprobar el CSS. La linea indicadora de la app activa/abierta va pegada al
borde inferior y no cuenta como parte del icono.
