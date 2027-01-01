# Changelog / Registro de cambios

All notable changes to this project are documented here. Each version has an English and a Spanish section.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [Semantic Versioning](https://semver.org/).

Todos los cambios importantes de este proyecto se documentan aquí. Cada versión tiene una sección en inglés y otra en español.
El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y el proyecto usa [Versionado Semántico](https://semver.org/lang/es/).

## [1.0.0] - 2027-01-01

### English

#### Added

- `PATCH3D.EXE`, a 16-bit DOS program for MS-DOS and Windows 95, 98 and ME. It creates `3DFX.EXE` from your own `VOODO2C.EXE`, which is only read.
- `patch3d.py`, the same patcher in Python for 64-bit Windows, Linux and macOS. Both give exactly the same file.
- The patched game chooses the resolution for the card: 1024x768 (Voodoo 2 SLI, Banshee, Voodoo 3 and later), 800x600 (a single Voodoo 2) or 640x480 (Voodoo 1 and Voodoo Rush). If a mode cannot be opened, it tries the next lower one.
- Full-screen 3D in the external view, with the HUD on the edges of the screen. Menus, map and cockpit are centred.

#### Known limitations

- Tested on real hardware only with Voodoo 2 SLI and a single Voodoo 2. The other cards were only tested in an emulator.
- The Splat Pack (`VOODO2S.EXE`) is not supported.

### Español

#### Añadido

- `PATCH3D.EXE`, un programa DOS de 16 bits para MS-DOS y Windows 95, 98 y ME. Crea `3DFX.EXE` a partir de tu propio `VOODO2C.EXE`, que solo se lee.
- `patch3d.py`, el mismo parcheador en Python para Windows de 64 bits, Linux y macOS. Los dos dan exactamente el mismo fichero.
- El juego parcheado elige la resolución según la tarjeta: 1024x768 (Voodoo 2 SLI, Banshee, Voodoo 3 y posteriores), 800x600 (una sola Voodoo 2) o 640x480 (Voodoo 1 y Voodoo Rush). Si no puede abrir un modo, prueba el siguiente más bajo.
- 3D a pantalla completa en la vista exterior, con el HUD en los bordes de la pantalla. Menús, mapa y cabina centrados.

#### Limitaciones conocidas

- Probado en hardware real solo con Voodoo 2 SLI y con una sola Voodoo 2. El resto de tarjetas solo se ha probado en un emulador.
- El Splat Pack (`VOODO2S.EXE`) no está soportado.
