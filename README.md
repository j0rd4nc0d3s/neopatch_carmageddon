# Carmageddon (1997) - 3dfx at up to 1024x768

**Makes the 3dfx version of Carmageddon run at 1024x768 or 800x600 instead of 640x480, on a real retro PC.**

This tool works on **your own copy of the game**. It never changes your original file: it creates a new one, `3DFX.EXE`, next to it.

[Leer en español](README.es.md)

---

## Legal note

- **No game files are included or distributed here.** You need your own copy of the game.
- This is an unofficial hobby project, not affiliated with the owners of the game. "Carmageddon" belongs to its owners. The MIT license of this repository covers only the files in it; it gives no rights over the game.
- No disc check or protection is changed. The new file asks for whatever the original one asks for.

## What does it do?

The game chooses the resolution by itself when it starts, depending on your card:

| 3dfx card | Resolution | Tested on |
|---|---|---|
| Voodoo 2 SLI (two cards) | 1024x768 | **Real hardware** |
| One Voodoo 2 | 800x600 | **Real hardware** |
| Banshee, Voodoo 3 and later | 1024x768 | Emulator only |
| Voodoo 1, Voodoo Rush | 640x480, like the original | Emulator only |

If the card cannot open that resolution, the game tries the next lower one.

- **External view:** the race fills the whole screen, and the HUD (speed, damage, time...) moves to the edges.
- **Menus, map and cockpit view:** they keep their original 640x480 size, centred on the screen.
- **Vertical sync** stays on, as in the original.

## What you need

- A PC with a 3dfx card and MS-DOS, Windows 95, 98 or ME.
- **The original Carmageddon**, with its file `VOODO2C.EXE` (the Voodoo 2 version of the game, 1,624,002 bytes).
- **A `glide2x.ovl` that works with your card.** If `VOODO2C.EXE` already runs on your PC, you have it.
- About 2 MB of free disk space.

The **Splat Pack is not supported** (its file is `VOODO2S.EXE`).

## Step by step (no technical knowledge needed)

1. **Download the zip** from the [Releases page](../../releases/latest): `neopatch_carmageddon-vX.Y.Z.zip`. Unzip it.
2. **Copy `PATCH3D.EXE` to the game folder**, the one that has `VOODO2C.EXE`.
3. **Run `PATCH3D.EXE`** (double-click it, or type `PATCH3D` in an MS-DOS window). It checks your file, creates `3DFX.EXE` and checks the result. On a slow PC it can take a while: the dots show that it is working.
4. When it says **"Done: 3DFX.EXE was created"**, press Enter.
5. **Start the game with `3DFX.EXE`** instead of `VOODO2C.EXE`. If you use a shortcut or a `.BAT` file, make a copy of it and change the name there.

If `VOODO2C.EXE` is in another folder, give its path: `PATCH3D C:\GAMES\CARMA\VOODO2C.EXE`.

### On a modern PC (64-bit Windows, Linux, macOS)

`PATCH3D.EXE` does not run on 64-bit Windows. Use the Python version, which makes exactly the same file:

1. Install [Python 3](https://www.python.org/downloads/).
2. Put `patch3d.py` and `carma3dfx.txt` in the same folder as `VOODO2C.EXE`.
3. Open a terminal in that folder and type `python patch3d.py`.
4. Copy the new `3DFX.EXE` to the game folder of your retro PC.

## Undo

Delete `3DFX.EXE`. Nothing else was changed.

## Common problems

| What you see | What it means / what to do |
|---|---|
| *"File not found"* | `PATCH3D.EXE` is not in the folder of `VOODO2C.EXE`. Copy it there, or give the path. |
| *"This is not the supported version of VOODO2C.EXE"* | Your file is another version, or it was already changed. Only the version in [Technical details](#technical-details) works. Nothing was changed. |
| *"3DFX.EXE already exists. Overwrite it?"* | There is already a file with that name. Press `Y` to replace it, or just Enter to leave it as it is. |
| *"Not enough free disk space"* | Free about 2 MB on that disk and try again. |
| *"Cannot create a file in that folder"* | The folder is read-only (for example, the CD). Copy the game to the hard disk. |
| *"Cannot replace the old 3DFX.EXE"* | Close the game, or remove the read-only attribute of the file. |
| *"This program cannot run in 64-bit mode"* or similar | You are on 64-bit Windows: use `patch3d.py`. |
| The game does not start, and `VOODO2C.EXE` does not either | It is not the patch. Check `glide2x.ovl` and the drivers of the card. See also the next section. |

### If the game closes without starting, just after turning on the PC

On the author's PC, after every boot, the Voodoo 2 page of the Windows display properties has to be opened once. Until then, DOS games that use Glide do not start. It also happens with Blood, another game, so this patch is not the cause. **This is only an observation: the cause is not known**, and it may not happen on your PC.

## Tested on

- **Real hardware:** Voodoo 2 SLI at 1024x768, and a single Voodoo 2 at 800x600. This was the same `3DFX.EXE` that the patchers create (same SHA-256).
- **Emulator only:** Voodoo 1, Voodoo Rush, Banshee, Voodoo 3, and the cases where a resolution cannot be opened. This means that parts of the game were run with a simulated card, not that the game was played.
- **The patchers:** `PATCH3D.EXE` was tested on the author's retro PC (the game runs with the `3DFX.EXE` it created) and in DOSBox. `patch3d.py` was tested on Linux.

The author's retro PC:

- Windows 98 SE (4.10.2222 A)
- CPU: Intel Pentium 4 3.0E (socket 478)
- RAM: 1 GB DDR 400 Kingston
- 2D/AGP card: NVIDIA GeForce 6600 GT, 128 MB
- 3dfx: two Creative 3D Blaster Voodoo 2 12 MB in SLI
- Sound: Sound Blaster Live! CT4830

If you try another card, please open an issue and tell us how it went: card, Windows version and resolution.

## Check your download

Each release has a `SHA256SUMS` file and a build-provenance attestation:

```
sha256sum -c SHA256SUMS
gh attestation verify neopatch_carmageddon-vX.Y.Z.zip --repo j0rd4nc0d3s/neopatch_carmageddon
```

On Windows PowerShell: `Get-FileHash .\neopatch_carmageddon-vX.Y.Z.zip` and compare it with `SHA256SUMS`.

## Technical details

| | Size | SHA-256 |
|---|---|---|
| Supported `VOODO2C.EXE` | 1,624,002 bytes | `10aeb7a7bb1b7727a9fb16e86f72a556b0b3f315884e7fa233ceac59a563bbd2` |
| Created `3DFX.EXE` | 1,624,002 bytes | `8296772a15d300ca4dfd24d7b6618dcddcc68b9c430fc2e64a762d83514e9adc` |

- The original is opened read-only. The new file is written with a temporary name (`3DFXTMP0.TMP`), its SHA-256 is checked, and only then it is renamed to `3DFX.EXE`. If anything fails, the temporary file is deleted.
- Exit code: 0 = done, 1 = error, 2 = cancelled.
- The whole patch is in [`patch/carma3dfx.txt`](patch/carma3dfx.txt), a text file with three kinds of operation: move a block, add a number to a table, and write new bytes. It has no data from the game. The code it adds is explained in [`src/newcode.s`](src/newcode.s).

### For developers

```
patch/carma3dfx.txt      the patch: the only definition, used by both patchers
src/patch3d.c, sha256.*  PATCH3D.EXE
src/newcode.s            commented source of the code that is added to the game
python/patch3d.py        the Python patcher
tools/gen_header.py      turns the definition into the C table of PATCH3D.EXE
tests/                   the tests, with an invented file instead of the game
scripts/                 compiler download, tests, release and repository settings
```

- **Build:** `scripts/get-watcom.sh` (downloads Open Watcom 1.9 and checks its SHA-256) and then `./build.sh`, on Linux.
- **Test:** `scripts/test-host.sh` (gcc, binutils and Python) and `scripts/test-dos.sh` (Open Watcom and DOSBox).
- **Test with the real game file:** `scripts/verify-local.sh /path/to/VOODO2C.EXE`. It is never run in CI.
- **Release:** put the date in the version section of `CHANGELOG.md`, merge to `main` and push a tag such as `v1.0.0`.
- **Pull requests:** see [.github/PULL_REQUEST_TEMPLATE.md](.github/PULL_REQUEST_TEMPLATE.md). Never commit game files.

## License

[MIT](LICENSE). It covers only the files in this repository, not the game. Use it at your own risk.
