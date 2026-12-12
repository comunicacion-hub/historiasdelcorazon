# Historias del Corazón

Cómic interactivo de **Juntos Por La Vida**. En la portada se elige una historia y el brócoli con capa roja la cuenta en tres escenas con fotos reales, avanzando con flechas.

Historias:

1. **Cocinas en Vivo**
2. **Brigadas de Salud**
3. **Talleres y aprendizajes**

## Cómo verlo

Abre `index.html` en cualquier navegador (Chrome, Edge, Safari o Firefox).

- Es un solo archivo con todo adentro (fotos, ilustraciones y tipografía), así que **funciona sin internet**. Se puede copiar a una memoria USB o enviar tal cual.
- Se ve en **horizontal**. En un celular en vertical aparece un aviso para girar la pantalla.
- Para avanzar se pueden usar las flechas de la pantalla, las flechas del teclado o deslizar el dedo.
- El botón de la esquina superior derecha lo pone en pantalla completa.

## Publicarlo con GitHub Pages

1. En GitHub, crea un repositorio nuevo (por ejemplo `historias-del-corazon`).
2. En el repositorio, elige **Add file → Upload files** y arrastra todo el contenido de esta carpeta (`index.html`, `README.md` y la carpeta `fuente`). Luego pulsa **Commit changes**.
3. Ve a **Settings → Pages**. En *Build and deployment*, elige **Deploy from a branch**, la rama **main** y la carpeta **/ (root)**, y pulsa **Save**.
4. En uno o dos minutos el juego queda en `https://TU-USUARIO.github.io/historias-del-corazon/`.

Ten en cuenta que en un repositorio público cualquiera puede ver y descargar las fotos.

## Cómo editarlo

El archivo `index.html` se genera a partir de la carpeta `fuente`; no hace falta editarlo a mano.

| Archivo | Qué contiene |
|---|---|
| `fuente/plantilla.html` | El diseño, los textos de cada escena y el funcionamiento del juego |
| `fuente/fotos/` | Las fotos de las escenas (`cocinas-1.jpg`, `brigadas-1.jpg`, `talleres-1.jpg`, …) |
| `fuente/recursos/` | El logo, los dos brócolis recortados y las ilustraciones de las tarjetas de la portada |
| `fuente/construir.ps1` | Junta todo en un solo `index.html` |
| `fuente/recortar-tarjeta.ps1` | Recorta una ilustración nueva al formato de las tarjetas de la portada |

### Cambiar un texto

Abre `fuente/plantilla.html`, busca el texto dentro de la lista `STORIES` y cámbialo. Las palabras entre `<b>` y `</b>` salen en negrita y en el color de la escena. Después vuelve a construir el juego (ver abajo).

### Agregar una historia

1. Copia sus tres fotos en `fuente/fotos/`.
2. Recorta la ilustración de la tarjeta:
   `.\fuente\recortar-tarjeta.ps1 -Src ruta\a\ilustracion.webp -Out .\fuente\recursos\tarjeta-nueva.jpg`
3. En `fuente/plantilla.html`, agrega la tarjeta en la portada (copia una de las tres que hay) y la historia en la lista `STORIES`, con sus marcas `{{...}}` nuevas.
4. En `fuente/construir.ps1`, asigna un archivo a cada marca nueva.
5. Vuelve a construir el juego.

### Construir el juego

Necesitas Windows con PowerShell y la tipografía **Outfit** instalada (Regular, SemiBold y ExtraBold, de Google Fonts). También puedes copiar esos tres archivos `.ttf` en `fuente/fuentes/`. Luego, desde esta carpeta:

```powershell
.\fuente\construir.ps1
```

Eso vuelve a generar `index.html`.

## Créditos

Tipografía [Outfit](https://fonts.google.com/specimen/Outfit), con licencia SIL Open Font License 1.1.
