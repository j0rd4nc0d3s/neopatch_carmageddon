# Carmageddon (1997) - 3dfx a 1024x768

**Hace que la versión 3dfx de Carmageddon funcione a 1024x768 u 800x600 en lugar de 640x480, en un PC retro real.**

Esta herramienta trabaja sobre **tu propia copia del juego**. Nunca cambia tu fichero original: crea uno nuevo, `3DFX.EXE`, a su lado.

[Read in English](README.md)

---

## Nota legal

- **No se incluye ni se distribuye ningún fichero del juego.** Necesitas tu propia copia.
- Es un proyecto aficionado no oficial, sin relación con los dueños del juego. "Carmageddon" pertenece a sus propietarios. La licencia MIT de este repositorio cubre solo los ficheros que contiene; no da ningún derecho sobre el juego.
- No se cambia ninguna comprobación de disco ni protección. El fichero nuevo pide lo mismo que pida el original.

## ¿Qué hace?

El juego elige la resolución por sí mismo al arrancar, según tu tarjeta:

| Tarjeta 3dfx | Resolución | Probado en |
|---|---|---|
| Voodoo 2 SLI (dos tarjetas) | 1024x768 | **Hardware real** |
| Una Voodoo 2 | 800x600 | **Hardware real** |
| Banshee, Voodoo 3 y posteriores | 1024x768 | Solo emulador |
| Voodoo 1, Voodoo Rush | 640x480, como el original | Solo emulador |

Si la tarjeta no puede abrir esa resolución, el juego prueba la siguiente más baja.

- **Vista exterior:** la carrera ocupa toda la pantalla y el HUD (velocidad, daños, tiempo...) pasa a los bordes.
- **Menús, mapa y vista de cabina:** conservan su tamaño original de 640x480, centrados en la pantalla.
- **La sincronización vertical** sigue activada, como en el original.

## Qué necesitas

- Un PC con una tarjeta 3dfx y MS-DOS, Windows 95, 98 o ME.
- **El Carmageddon original**, con su fichero `VOODO2C.EXE` (la versión del juego para Voodoo 2, de 1.624.002 bytes).
- **Un `glide2x.ovl` que funcione con tu tarjeta.** Si `VOODO2C.EXE` ya funciona en tu PC, lo tienes.
- Unos 2 MB libres en el disco.

El **Splat Pack no está soportado** (su fichero es `VOODO2S.EXE`).

## Paso a paso (sin conocimientos técnicos)

1. **Descarga el zip** de la [página de Releases](../../releases/latest): `neopatch_carmageddon-vX.Y.Z.zip`. Descomprímelo.
2. **Copia `PATCH3D.EXE` a la carpeta del juego**, donde está `VOODO2C.EXE`.
3. **Ejecuta `PATCH3D.EXE`** (doble clic, o escribe `PATCH3D` en una ventana de MS-DOS). Comprueba tu fichero, crea `3DFX.EXE` y comprueba el resultado. En un PC lento puede tardar un poco: los puntos indican que está trabajando. Sus mensajes están en inglés; más abajo se explican.
4. Cuando diga **"Done: 3DFX.EXE was created"** (hecho), pulsa Enter.
5. **Arranca el juego con `3DFX.EXE`** en lugar de `VOODO2C.EXE`. Si usas un acceso directo o un fichero `.BAT`, haz una copia y cambia el nombre ahí.

Si `VOODO2C.EXE` está en otra carpeta, indica su ruta: `PATCH3D C:\JUEGOS\CARMA\VOODO2C.EXE`.

### En un PC moderno (Windows de 64 bits, Linux, macOS)

`PATCH3D.EXE` no funciona en Windows de 64 bits. Usa la versión en Python, que crea exactamente el mismo fichero:

1. Instala [Python 3](https://www.python.org/downloads/).
2. Pon `patch3d.py` y `carma3dfx.txt` en la misma carpeta que `VOODO2C.EXE`.
3. Abre una terminal en esa carpeta y escribe `python patch3d.py`.
4. Copia el nuevo `3DFX.EXE` a la carpeta del juego de tu PC retro.

## Deshacer

Borra `3DFX.EXE`. No se ha cambiado nada más.

## Problemas comunes

| Lo que ves | Qué significa / qué hacer |
|---|---|
| *"File not found"* (fichero no encontrado) | `PATCH3D.EXE` no está en la carpeta de `VOODO2C.EXE`. Cópialo ahí o indica la ruta. |
| *"This is not the supported version of VOODO2C.EXE"* (no es la versión soportada) | Tu fichero es otra versión o ya estaba modificado. Solo vale la versión de [Detalles técnicos](#detalles-técnicos). No se ha cambiado nada. |
| *"3DFX.EXE already exists. Overwrite it?"* (ya existe, ¿sobrescribir?) | Ya hay un fichero con ese nombre. Pulsa `Y` para reemplazarlo, o solo Enter para dejarlo como está. |
| *"Not enough free disk space"* (no hay espacio) | Libera unos 2 MB en ese disco y prueba otra vez. |
| *"Cannot create a file in that folder"* (no se puede crear un fichero ahí) | La carpeta es de solo lectura (por ejemplo, el CD). Copia el juego al disco duro. |
| *"Cannot replace the old 3DFX.EXE"* (no se puede reemplazar) | Cierra el juego o quita el atributo de solo lectura del fichero. |
| Windows dice que el programa no es compatible con 64 bits | Estás en un Windows de 64 bits: usa `patch3d.py`. |
| El juego no arranca, y `VOODO2C.EXE` tampoco | No es el parche. Revisa `glide2x.ovl` y los drivers de la tarjeta. Mira también el apartado siguiente. |

### Si el juego se cierra sin arrancar, recién encendido el PC

En el PC del autor, después de cada arranque, hay que abrir una vez la página de la Voodoo 2 en las propiedades de pantalla de Windows. Hasta entonces, los juegos de DOS que usan Glide no arrancan. También pasa con Blood, otro juego, así que no es cosa de este parche. **Es solo una observación: la causa no se conoce**, y puede que en tu PC no pase.

## Probado en

- **Hardware real:** Voodoo 2 SLI a 1024x768 y una sola Voodoo 2 a 800x600. Fue el mismo `3DFX.EXE` que crean los parcheadores (mismo SHA-256).
- **Solo emulador:** Voodoo 1, Voodoo Rush, Banshee, Voodoo 3 y los casos en que no se puede abrir una resolución. Es decir, se ejecutaron partes del juego con una tarjeta simulada; no se jugó.
- **Los parcheadores:** `PATCH3D.EXE` se ha probado en el PC retro del autor (el juego funciona con el `3DFX.EXE` que creó) y en DOSBox. `patch3d.py` se ha probado en Linux.

El PC retro del autor:

- Windows 98 SE (4.10.2222 A)
- CPU: Intel Pentium 4 3.0E (socket 478)
- RAM: 1 GB DDR 400 Kingston
- Tarjeta 2D/AGP: NVIDIA GeForce 6600 GT, 128 MB
- 3dfx: dos Creative 3D Blaster Voodoo 2 de 12 MB en SLI
- Sonido: Sound Blaster Live! CT4830

Si pruebas otra tarjeta, abre un issue y cuéntanos cómo ha ido: tarjeta, versión de Windows y resolución.

## Comprueba tu descarga

Cada release tiene un fichero `SHA256SUMS` y una atestación de procedencia de la compilación:

```
sha256sum -c SHA256SUMS
gh attestation verify neopatch_carmageddon-vX.Y.Z.zip --repo j0rd4nc0d3s/neopatch_carmageddon
```

En PowerShell de Windows: `Get-FileHash .\neopatch_carmageddon-vX.Y.Z.zip` y compáralo con `SHA256SUMS`.

## Detalles técnicos

| | Tamaño | SHA-256 |
|---|---|---|
| `VOODO2C.EXE` soportado | 1.624.002 bytes | `10aeb7a7bb1b7727a9fb16e86f72a556b0b3f315884e7fa233ceac59a563bbd2` |
| `3DFX.EXE` creado | 1.624.002 bytes | `8296772a15d300ca4dfd24d7b6618dcddcc68b9c430fc2e64a762d83514e9adc` |

- El original se abre en modo solo lectura. El fichero nuevo se escribe con un nombre temporal (`3DFXTMP0.TMP`), se comprueba su SHA-256 y solo entonces se renombra a `3DFX.EXE`. Si algo falla, se borra el temporal.
- Código de salida: 0 = hecho, 1 = error, 2 = cancelado.
- Todo el parche está en [`patch/carma3dfx.txt`](patch/carma3dfx.txt), un fichero de texto con tres tipos de operación: mover un bloque, sumar un número a una tabla y escribir bytes nuevos. No contiene datos del juego. El código que añade está explicado en [`src/newcode.s`](src/newcode.s).

### Para desarrolladores

```
patch/carma3dfx.txt      el parche: la única definición, para los dos parcheadores
src/patch3d.c, sha256.*  PATCH3D.EXE
src/newcode.s            fuente comentada del código que se añade al juego
python/patch3d.py        el parcheador en Python
tools/gen_header.py      convierte la definición en la tabla en C de PATCH3D.EXE
tests/                   las pruebas, con un fichero inventado en lugar del juego
scripts/                 descarga del compilador, pruebas, release y ajustes del repositorio
```

- **Compilar:** `scripts/get-watcom.sh` (descarga Open Watcom 1.9 y comprueba su SHA-256) y después `./build.sh`, en Linux.
- **Probar:** `scripts/test-host.sh` (gcc, binutils y Python) y `scripts/test-dos.sh` (Open Watcom y DOSBox).
- **Probar con el fichero real del juego:** `scripts/verify-local.sh /ruta/a/VOODO2C.EXE`. Nunca se ejecuta en la CI.
- **Release:** pon la fecha en la sección de la versión en `CHANGELOG.md`, fusiona en `main` y sube una etiqueta como `v1.0.0`.
- **Pull requests:** mira [.github/PULL_REQUEST_TEMPLATE.md](.github/PULL_REQUEST_TEMPLATE.md). No subas nunca ficheros del juego.

## Licencia

[MIT](LICENSE). Cubre solo los ficheros de este repositorio, no el juego. Úsalo bajo tu responsabilidad.
