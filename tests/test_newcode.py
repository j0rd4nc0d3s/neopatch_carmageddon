#!/usr/bin/env python3
"""Checks that src/newcode.s, assembled, is the new code of patch/carma3dfx.txt (needs GNU binutils)."""
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "python"))
from patch3d import Definition  # noqa: E402

ADDRESS, OFFSET, VAR = 0x1345D0, 0x15D9D0, 0x16BB6C     # of the new code in memory and in the file; variables


def main():
    with tempfile.TemporaryDirectory() as work:
        for command in (["as", "--32", "-n", "-o", "n.o", str(ROOT / "src/newcode.s")],
                        ["ld", "-m", "elf_i386", "-Ttext", hex(ADDRESS), "-e", hex(ADDRESS), "-o", "n.elf", "n.o"],
                        ["objcopy", "-O", "binary", "-j", ".text", "n.elf", "n.bin"]):
            subprocess.run(command, cwd=work, check=True)
        code = bytearray((Path(work) / "n.bin").read_bytes())
    # The definition has zeros where the loader of the game writes the address of the variables.
    for opcode in (b"\xbb", b"\xba"):
        code = code.replace(opcode + VAR.to_bytes(4, "little"), opcode + bytes(4))

    wanted = b""
    for op in Definition((ROOT / "patch/carma3dfx.txt").read_text(encoding="ascii")).ops:
        if op[0] == "write" and op[1] == OFFSET + len(wanted):
            wanted += op[2]
    if bytes(code) != wanted:
        first = next((i for i, (a, b) in enumerate(zip(code, wanted)) if a != b), min(len(code), len(wanted)))
        sys.exit("FAIL newcode.s: %d bytes, the definition has %d; first difference at %#x"
                 % (len(code), len(wanted), ADDRESS + first))
    print("newcode.s: ok, %d bytes" % len(code))


if __name__ == "__main__":
    main()
