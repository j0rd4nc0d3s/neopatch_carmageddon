## What does this change?

<!-- Explain the problem and the fix in plain words. -->

## Checklist

- [ ] No game files in this pull request: no `VOODO2C.EXE`, `3DFX.EXE`, `glide2x.ovl`, nothing from the `DATA` folder, no disc images or archives.
- [ ] `patch/carma3dfx.txt` has only operations, offsets and new values. No original bytes of the game, and no list of differences between two executables.
- [ ] No disc check or copy protection is removed or bypassed.
- [ ] `scripts/test-host.sh` and `scripts/test-dos.sh` pass.
- [ ] If the patch changed: `src/newcode.s` and the output SHA-256 are updated, and `scripts/verify-local.sh` passes with a real `VOODO2C.EXE`.
- [ ] `README.md`, `README.es.md` and `CHANGELOG.md` (English and Spanish) are updated.
- [ ] I tested it, and I wrote down exactly what I tested (graphics card, Windows version, or emulator).
- [ ] No personal data (names, e-mail addresses, paths with a user name, serial numbers) in files, logs or screenshots.
