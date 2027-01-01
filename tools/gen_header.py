#!/usr/bin/env python3
"""Turns a patch definition into the C table that is compiled into PATCH3D.EXE.

Usage: tools/gen_header.py DEFINITION OUTPUT.h
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))
from patch3d import Definition  # noqa: E402


def c_bytes(data):
    rows = [", ".join("0x%02x" % b for b in data[i:i + 16]) for i in range(0, len(data), 16)]
    return "{\n    " + ",\n    ".join(rows) + "\n}"


def merge(ops):
    """Joins writes to consecutive offsets, which the definition splits to keep its lines short."""
    merged = []
    for op in ops:
        last = merged[-1] if merged else None
        if op[0] == "write" and last and last[0] == "write" and last[1] + len(last[2]) == op[1]:
            merged[-1] = ("write", last[1], last[2] + op[2])
        else:
            merged.append(op)
    return merged


def main():
    definition = Definition(Path(sys.argv[1]).read_text(encoding="ascii"))
    rows, blob = [], b""
    for op in merge(definition.ops):
        if op[0] == "write":
            rows.append("{ OP_WRITE, 0x%xUL, %dUL, %dUL }" % (op[1], len(blob), len(op[2])))
            blob += op[2]
        else:
            rows.append("{ OP_%s, 0x%xUL, 0x%xUL, 0x%xUL }" % ((op[0].upper(),) + op[1:]))
    src, out = definition.source, definition.output
    Path(sys.argv[2]).write_text("""\
/* Made by tools/gen_header.py. Do not edit. */
#define SRC_NAME "%s"
#define OUT_NAME "%s"
#define FILE_SIZE %dUL

static const unsigned char src_sha256[32] = %s;
static const unsigned char out_sha256[32] = %s;
static const unsigned char patch_data[] = %s;
static const struct patch_op patch_ops[] = {
    %s
};
""" % (src.name, out.name, src.size, c_bytes(bytes.fromhex(src.sha256)), c_bytes(bytes.fromhex(out.sha256)),
       c_bytes(blob or b"\0"), ",\n    ".join(rows)), encoding="ascii")


if __name__ == "__main__":
    main()
