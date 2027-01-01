"""Check Flutter symbols and encryption-capable SQLite packaging in Android APKs."""

import argparse
from pathlib import Path
import struct
from zipfile import ZipFile


def symbol_bytes(stream):
    header = stream.read(64)
    if header[:4] != b"\x7fELF" or header[4:6] not in (b"\x01\x01", b"\x02\x01"):
        raise ValueError("Expected a little-endian Android ELF library")
    wide = header[4] == 2
    offset, = struct.unpack_from("<Q" if wide else "<I", header, 40 if wide else 32)
    stride, count, strings = struct.unpack_from("<HHH", header, 58 if wide else 46)
    if not count:
        raise ValueError("Missing ELF section table")
    stream.seek(offset)
    table = stream.read(stride * count)
    rows = [struct.unpack_from("<IIQQQQ" if wide else "<IIIIII", table, i * stride)
            for i in range(count)]
    stream.seek(rows[strings][4])
    names = stream.read(rows[strings][5])
    return sum(row[5] for row in rows
               if names.startswith((b".debug_", b".zdebug_", b".symtab\0"), row[0]))


def check(path):
    print(f"{path.name}: {path.stat().st_size / 2**20:.2f} MiB")
    with ZipFile(path) as apk:
        engines = [n for n in apk.namelist() if n.endswith("/libflutter.so")]
        if not engines:
            raise ValueError("No Flutter engine found")
        passed = True
        for name in engines:
            directory = name.rsplit("/", 1)[0]
            if (f"{directory}/libsqlite3mc.so" not in apk.namelist()
                    or f"{directory}/libsqlite3.so" in apk.namelist()):
                print(f"  {directory}: expected SQLite3MultipleCiphers only")
                passed = False
            with apk.open(name) as stream:
                size = symbol_bytes(stream)
            print(f"  {name}: {size:,} debug/symbol bytes")
            passed &= size == 0
        return passed


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", nargs="+", type=Path)
    results = [check(path) for path in parser.parse_args().apk]
    raise SystemExit(0 if all(results) else 1)
