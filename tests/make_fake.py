#!/usr/bin/env python3
"""Makes an invented VOODO2C.EXE (pseudo-random bytes) and its own patch definition, for the tests.

Usage: tests/make_fake.py FOLDER      writes FOLDER/VOODO2C.EXE, FOLDER/fake.txt and FOLDER/expected.bin

The expected result is worked out here, byte by byte, without using any code of the patchers.
"""
import hashlib
import random
import sys
from pathlib import Path

SIZE = 1500007      # not a multiple of any block size, and more than the 1 MB of the "disk full" test


def main():
    folder = Path(sys.argv[1])
    folder.mkdir(parents=True, exist_ok=True)
    rng = random.Random(1997)
    original = bytearray(rng.getrandbits(8) for _ in range(SIZE))
    original[5000:5012] = b"\xff\xff\xff\xff" b"\xf0\xff\x00\x00" b"\x01\x02\x03\x04"
    new, lines = list(original), []

    def move(start, to, length):
        block = [new[start + i] for i in range(length)]
        for i in range(length):
            new[to + i] = block[i]
        lines.append("move %x %x %x" % (start, to, length))

    def add32(offset, count, value):
        for k in range(count):
            at = offset + 4 * k
            total = sum(new[at + i] << (8 * i) for i in range(4)) + value
            for i in range(4):
                new[at + i] = (total >> (8 * i)) % 256
        lines.append("add32 %x %x %x" % (offset, count, value))

    def write(offset, data):
        for i, byte in enumerate(data):
            new[offset + i] = byte
        lines.append("write %x %s" % (offset, data.hex()))

    move(100000, 100133, 50001)         # overlapping, towards the end, several blocks
    move(300133, 300000, 50001)         # overlapping, towards the start
    move(400000, 900000, 8192)          # exactly one block, apart
    add32(5000, 3, 0x85)                # with carry and with overflow
    add32(8190, 300, 0xfffffff0)        # across a block boundary
    write(0, b"MZ fake")
    write(65530, bytes(range(32)))      # across 64 KB, split in two lines
    write(65562, bytes(range(32, 50)))
    write(SIZE - 3, b"end")

    new = bytes(new)
    (folder / "VOODO2C.EXE").write_bytes(original)
    (folder / "expected.bin").write_bytes(new)
    (folder / "fake.txt").write_text("\n".join(
        ["# Invented file for the tests",
         "source VOODO2C.EXE %d %s" % (SIZE, hashlib.sha256(original).hexdigest()),
         "output 3DFX.EXE %d %s" % (SIZE, hashlib.sha256(new).hexdigest())] + lines) + "\n", encoding="ascii")


if __name__ == "__main__":
    main()
