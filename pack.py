#!/usr/bin/env python3
"""Packs the mod folder into a reproducible release ZIP: bloodmoon_isle-<version>.zip with one root folder.

    python3 pack.py            # writes dist/bloodmoon_isle-<version from mod.yml>.zip and prints its SHA-256

Entries are sorted, every timestamp is 1980-01-01 00:00 and every file is mode 0644, so the same files always give
the same bytes and the same SHA-256. Hidden files (.DS_Store and the like) are left out.
"""
import hashlib
import re
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
MOD_ID = "bloodmoon_isle"


def main():
    folder = HERE / MOD_ID
    manifest = (folder / "mod.yml").read_text(encoding="utf-8")
    match = re.search(r'^version:\s*"([0-9.]+)"\s*$', manifest, re.MULTILINE)
    if not match:
        sys.exit("mod.yml has no quoted version")
    version = match.group(1)
    files = sorted(path for path in folder.rglob("*")
                   if path.is_file() and not any(part.startswith(".") for part in path.relative_to(folder).parts))
    output = HERE / "dist" / f"{MOD_ID}-{version}.zip"
    output.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(output, "w") as archive:
        for path in files:
            name = f"{MOD_ID}/{path.relative_to(folder).as_posix()}"
            info = zipfile.ZipInfo(name, date_time=(1980, 1, 1, 0, 0, 0))
            info.external_attr = 0o100644 << 16
            info.create_system = 3
            info.compress_type = zipfile.ZIP_DEFLATED
            archive.writestr(info, path.read_bytes(), compresslevel=9)
    digest = hashlib.sha256(output.read_bytes()).hexdigest()
    print(f"{output.relative_to(HERE)}: {output.stat().st_size} bytes, {len(files)} files, sha256 {digest}")


if __name__ == "__main__":
    main()
