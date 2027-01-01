#!/usr/bin/env python3
"""Runs the same cases on the patchers, with invented files (no game needed).

Usage: tests/test_patchers.py python                            the Python script
       tests/test_patchers.py host TEST_PROGRAM                 the C source built with gcc
       tests/test_patchers.py dos TEST.EXE [RELEASE.EXE]        the DOS program, inside DOSBox
TEST is a build with the invented definition of make_fake.py. RELEASE.EXE is the one that is
published: here it can only be tested with files that it has to refuse.
"""
import hashlib
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOSBOX = os.environ.get("DOSBOX", "dosbox")


def run_program(command, folder, args, answer):
    done = subprocess.run(command + args, cwd=folder, input=answer.encode(), timeout=120,
                          stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    return done.returncode, done.stdout.decode()


def run_dos(exe, folder, args, answer, free_mb):
    """Drive C: is the folder with the files; drive D: has the program and its output."""
    with tempfile.TemporaryDirectory() as tools:
        tools = Path(tools)
        shutil.copy(exe, tools / "PATCH3D.EXE")
        (tools / "ANSWER.TXT").write_bytes(answer.encode() + b"\r\n")
        (tools / "RUN.BAT").write_bytes("\r\n".join([
            "D:\\PATCH3D.EXE %s <D:\\ANSWER.TXT >D:\\OUT.TXT" % " ".join(args),
            "if errorlevel 0 set RC=0", "if errorlevel 1 set RC=1", "if errorlevel 2 set RC=2",
            "if errorlevel 3 set RC=3", "echo %RC% >D:\\RC.TXT", "exit", ""]).encode())
        (tools / "dosbox.conf").write_text(
            "[cpu]\ncore=dynamic\ncycles=max\n[autoexec]\nmount d %s\nmount c %s -freesize %d\nc:\nd:\\run.bat\nexit\n"
            % (tools, folder, free_mb))
        env = dict(os.environ, SDL_VIDEODRIVER="dummy", SDL_AUDIODRIVER="dummy")
        subprocess.run([DOSBOX, "-conf", str(tools / "dosbox.conf")], env=env, timeout=300, check=True,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        return int((tools / "RC.TXT").read_text()), (tools / "OUT.TXT").read_bytes().decode("ascii")


class Tests:
    def __init__(self, kind, programs, fake):
        self.kind, self.programs, self.fake, self.failed, self.count = kind, programs, fake, 0, 0
        self.original = (fake / "VOODO2C.EXE").read_bytes()
        self.expected = (fake / "expected.bin").read_bytes()

    def run(self, program, folder, args, answer, free_mb):
        if self.kind == "dos":
            return run_dos(program, folder, args, answer, free_mb)
        if self.kind == "host":
            return run_program([str(Path(program).resolve())], folder, args, answer)
        return run_program([sys.executable, str(ROOT / "python/patch3d.py"),
                            "--definition", str(self.fake / "fake.txt")], folder, args, answer)

    def case(self, title, files, code, text, result, args=(), answer="", free_mb=100, program=0, sub=""):
        """files: what is in the folder before. result: content of 3DFX.EXE after (None = no such file)."""
        with tempfile.TemporaryDirectory() as name:
            folder = Path(name)
            (folder / sub).mkdir(exist_ok=True)
            for file, data in files.items():
                (folder / sub / file).write_bytes(data)
            got, output = self.run(self.programs[program], folder, list(args), answer, free_mb)
            after = {p.name: p.read_bytes() for p in (folder / sub).iterdir()}
        wanted = dict(files)
        if result is not None:
            wanted["3DFX.EXE"] = result
        problems = []
        if got != code:
            problems.append("exit code %d instead of %d" % (got, code))
        if text not in output:
            problems.append("the message %r is missing" % text)
        if after != wanted:     # also checks that the original is intact and no temporary file is left
            problems.append("wrong files: %s" % {k: hashlib.sha256(v).hexdigest()[:8] for k, v in after.items()})
        self.count += 1
        self.failed += bool(problems)
        print("%-4s %s" % ("FAIL" if problems else "ok", title))
        for problem in problems:
            print("     " + problem)
        if problems:
            print("     output: " + output.replace("\n", "\n     "))

    def all(self):
        good, old = {"VOODO2C.EXE": self.original}, b"an older file"
        both = dict(good, **{"3DFX.EXE": old})
        changed = bytearray(self.original)
        changed[700000] ^= 1
        path = "GAME\\VOODO2C.EXE" if self.kind == "dos" else "GAME/VOODO2C.EXE"

        self.case("correct file", good, 0, "Done", self.expected)
        self.case("path as argument", good, 0, "Done", self.expected, args=[path], sub="GAME")
        self.case("file not found", {}, 1, "not found", None)
        self.case("argument not found", {}, 1, "not found", None, args=["NOFILE.EXE"])
        self.case("too many arguments", good, 1, "", None, args=["A", "B"]) if self.kind != "python" else None
        self.case("wrong size", {"VOODO2C.EXE": self.original[:-1]}, 1, "bytes", None)
        self.case("empty file", {"VOODO2C.EXE": b""}, 1, "bytes", None)
        self.case("wrong SHA-256", {"VOODO2C.EXE": bytes(changed)}, 1, "SHA-256", None)
        self.case("3DFX.EXE exists, answer no", both, 2, "Nothing was changed", old, answer="n")
        self.case("3DFX.EXE exists, just Enter", both, 2, "Nothing was changed", old)
        self.case("3DFX.EXE exists, answer yes", both, 0, "Done", self.expected, answer="y")
        self.case("3DFX.EXE as the original", {"3DFX.EXE": self.original}, 1, "cannot be called", self.original,
                  args=["3DFX.EXE"])
        self.case("other temporary files are kept", dict(good, **{"3DFXTMP0.TMP": b"x"}), 0, "Done", self.expected)
        if self.kind == "dos":
            self.case("not enough space", good, 1, "Not enough free disk space", None, free_mb=1)
            self.case("not enough space, 3DFX.EXE exists", both, 1, "Not enough", old, answer="y", free_mb=1)
        if len(self.programs) > 1:
            self.case("release build: file not found", {}, 1, "not found", None, program=1)
            self.case("release build: refuses another file", good, 1, "1624002", None, program=1)
            self.case("release build: wrong SHA-256", {"VOODO2C.EXE": bytes(1624002)}, 1, "SHA-256", None, program=1)
        print("%d cases, %d failed (%s)" % (self.count, self.failed, self.kind))
        return self.failed


def main():
    if len(sys.argv) < 2 or sys.argv[1] not in ("python", "host", "dos"):
        sys.exit(__doc__)
    kind, programs = sys.argv[1], sys.argv[2:] or [None]
    with tempfile.TemporaryDirectory() as name:
        fake = Path(name)
        subprocess.run([sys.executable, str(ROOT / "tests/make_fake.py"), str(fake)], check=True)
        sys.exit(1 if Tests(kind, programs, fake).all() else 0)


if __name__ == "__main__":
    main()
