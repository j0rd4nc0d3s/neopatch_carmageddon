#!/usr/bin/env python3
"""Creates 3DFX.EXE from your own VOODO2C.EXE (Carmageddon), for PCs that cannot run PATCH3D.EXE.

Usage:  python patch3d.py [path to VOODO2C.EXE]

VOODO2C.EXE is only read. The result is the same file, byte by byte, as the one PATCH3D.EXE makes.
Exit code: 0 = done, 1 = error, 2 = cancelled.
"""
import argparse
import hashlib
import os
import shutil
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
DEFINITION = "carma3dfx.txt"


class PatchError(Exception):
    """A problem that is reported to the user as a plain message."""


class Target:
    def __init__(self, name, size, sha256):
        self.name, self.size, self.sha256 = name, int(size), sha256.lower()
        if len(bytes.fromhex(self.sha256)) != 32:
            raise ValueError("bad SHA-256")
        stem, _, ext = name.partition(".")
        if not (1 <= len(stem) <= 8 and len(ext) <= 3 and name.replace(".", "", 1).isalnum()):
            raise ValueError("the name must be a plain 8.3 name")


class Definition:
    """source, output and the operations: ('move', from, to, length), ('add32', offset, count, value)
    and ('write', offset, bytes)."""

    def __init__(self, text):
        self.source = self.output = None
        self.ops = []
        for number, line in enumerate(text.splitlines(), 1):
            words = line.split("#", 1)[0].split()
            if not words:
                continue
            try:
                self._line(*words)
            except (TypeError, ValueError) as error:
                raise PatchError("patch definition, line %d: %s" % (number, error))
        if not (self.source and self.output and self.ops):
            raise PatchError("the patch definition is not complete")
        if self.source.size != self.output.size:
            raise PatchError("the patch definition must keep the file size")

    def _line(self, kind, *args):
        if kind in ("source", "output"):
            if getattr(self, kind):
                raise ValueError("repeated " + kind)
            setattr(self, kind, Target(*args))
            return
        if not self.source:
            raise ValueError("source must come first")
        if kind == "move":
            start, to, length = (int(a, 16) for a in args)
            op, spans = (kind, start, to, length), ((start, length), (to, length))
        elif kind == "add32":
            offset, count, value = (int(a, 16) for a in args)
            if not 0 <= value < 1 << 32:
                raise ValueError("value out of range")
            op, spans = (kind, offset, count, value), ((offset, 4 * count),)
        elif kind == "write":
            offset, data = args
            offset, data = int(offset, 16), bytes.fromhex(data)
            op, spans = (kind, offset, data), ((offset, len(data)),)
        else:
            raise ValueError("unknown operation " + kind)
        for offset, length in spans:
            if offset < 0 or length < 1 or offset + length > self.source.size:
                raise ValueError("outside the file")
        self.ops.append(op)

    def apply(self, original):
        data = bytearray(original)
        for op in self.ops:
            if op[0] == "move":
                _, start, to, length = op
                data[to:to + length] = data[start:start + length]
            elif op[0] == "add32":
                _, offset, count, value = op
                for at in range(offset, offset + 4 * count, 4):
                    old = struct.unpack_from("<I", data, at)[0]
                    struct.pack_into("<I", data, at, (old + value) & 0xFFFFFFFF)
            else:
                _, offset, new = op
                data[offset:offset + len(new)] = new
        return bytes(data)


def load_definition(path=None):
    candidates = [path] if path else [
        os.path.join(HERE, DEFINITION),
        os.path.join(HERE, "..", "patch", DEFINITION),
    ]
    for candidate in candidates:
        if os.path.isfile(candidate):
            with open(candidate, encoding="ascii") as file:
                return Definition(file.read())
    raise PatchError("%s was not found next to this script." % DEFINITION)


def find_source(name):
    """The file in the current folder, whatever its upper/lower case is."""
    for entry in sorted(os.listdir(".")):
        if entry.upper() == name.upper() and os.path.isfile(entry):
            return entry
    raise PatchError("%s was not found in this folder.\n"
                     "Copy this program to the game folder, or give the path of the file." % name)


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def find_existing(folder, name):
    for entry in os.listdir(folder):
        if entry.upper() == name.upper():
            return os.path.join(folder, entry)
    return None


def confirm(question):
    print(question + " [y/N] ", end="", flush=True)
    return sys.stdin.readline().strip().lower() in ("y", "yes")


def run(definition, source):
    src, out = definition.source, definition.output
    source = source or find_source(src.name)
    if os.path.basename(source).upper() == out.name.upper():
        raise PatchError("The original file cannot be called %s: that is the name of the new file." % out.name)
    if not os.path.isfile(source):
        raise PatchError("File not found: " + source)

    print("Checking %s ..." % source)
    size = os.path.getsize(source)
    if size != src.size:
        raise PatchError("This is not the supported version of %s.\nIt has %d bytes and it should have %d."
                         % (src.name, size, src.size))
    with open(source, "rb") as file:
        original = file.read()
    if sha256(original) != src.sha256:
        raise PatchError("This is not the supported version of %s.\nIts SHA-256 is different." % src.name)

    folder = os.path.dirname(os.path.abspath(source))
    existing = find_existing(folder, out.name)
    if existing and not confirm("%s already exists. Overwrite it?" % out.name):
        print("Cancelled. Nothing was changed.")
        return 2
    if shutil.disk_usage(folder).free < out.size:
        raise PatchError("Not enough free disk space: %d bytes are needed." % out.size)

    print("Creating %s ..." % out.name)
    result = definition.apply(original)
    temporary = None
    try:
        for i in range(10):
            path = os.path.join(folder, "3DFXTMP%d.TMP" % i)
            try:
                file = open(path, "xb")
            except FileExistsError:
                continue
            temporary = path
            with file:
                file.write(result)
            break
        else:
            raise PatchError("Cannot create a temporary file. Delete the 3DFXTMP?.TMP files.")
        with open(temporary, "rb") as file:
            if sha256(file.read()) != out.sha256:
                raise PatchError("The new file is not correct, so it was deleted.")
        os.replace(temporary, existing or os.path.join(folder, out.name))
        temporary = None
    finally:
        if temporary:
            os.remove(temporary)
    print("Done: %s was created. %s was not changed." % (out.name, src.name))
    return 0


def main():
    parser = argparse.ArgumentParser(description="Creates 3DFX.EXE from your own VOODO2C.EXE (Carmageddon).")
    parser.add_argument("source", nargs="?", help="path of VOODO2C.EXE (default: look in the current folder)")
    parser.add_argument("--definition", help=argparse.SUPPRESS)   # used by the tests
    args = parser.parse_args()
    try:
        return run(load_definition(args.definition), args.source)
    except (PatchError, OSError) as error:
        print("ERROR: %s\n%s was not created." % (error, "The new file"), file=sys.stderr)
        return 1
    except KeyboardInterrupt:
        print("\nCancelled.", file=sys.stderr)
        return 2


if __name__ == "__main__":
    code = main()
    if os.name == "nt" and sys.stdin.isatty() and sys.stdout.isatty():
        input("Press Enter to close.")
    sys.exit(code)
