#!/usr/bin/env python3
"""Insert compiled JavaScript into a marked TIC-80 cartridge."""

import argparse
import os
from pathlib import Path
import stat
import tempfile


START = b"// NIMTIC80 STORE CODE START HERE"
STOP = b"// NIMTIC80 STORE CODE STOP HERE"


def deploy(compiled_path: Path, cartridge_path: Path) -> None:
    compiled = compiled_path.read_bytes()
    if not compiled.strip():
        raise ValueError("compiled JavaScript is empty")
    if any(line in (START, STOP) for line in compiled.splitlines()):
        raise ValueError("compiled JavaScript contains a deployment marker")

    cartridge_path = cartridge_path.resolve(strict=True)
    original = cartridge_path.read_bytes()
    lines = original.splitlines(keepends=True)
    starts = [i for i, line in enumerate(lines) if line.rstrip(b"\r\n") == START]
    stops = [i for i, line in enumerate(lines) if line.rstrip(b"\r\n") == STOP]
    if len(starts) != 1 or len(stops) != 1 or starts[0] >= stops[0]:
        raise ValueError("cartridge must contain exactly one ordered pair of deployment markers")

    replacement = compiled + (b"" if compiled.endswith(b"\n") else b"\n")
    result = b"".join(lines[: starts[0] + 1]) + replacement + b"".join(lines[stops[0] :])
    if result == original:
        return

    mode = stat.S_IMODE(cartridge_path.stat().st_mode)
    temporary_path = None
    try:
        with tempfile.NamedTemporaryFile(dir=cartridge_path.parent, delete=False) as temporary:
            temporary_path = Path(temporary.name)
            temporary.write(result)
        temporary_path.chmod(mode)
        os.replace(temporary_path, cartridge_path)
    finally:
        if temporary_path is not None and temporary_path.exists():
            temporary_path.unlink()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("compiled", type=Path)
    parser.add_argument("cartridge", type=Path)
    args = parser.parse_args()
    deploy(args.compiled, args.cartridge)
