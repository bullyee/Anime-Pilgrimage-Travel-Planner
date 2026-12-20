#!/usr/bin/env python3
"""Verify Android 16 KB page alignment (ELF64 PT_LOAD p_align >= 0x4000).

Accepts standalone `.so` files as well as `.apk` and `.aab` zip archives.
For archives, checks every `.so` under 64-bit ABIs (`arm64-v8a`, `x86_64`),
ignores 32-bit ABIs (`armeabi-v7a`, `x86`), and exits non-zero if any
64-bit `.so` is unaligned or if no 64-bit `.so` files are found.
"""

from __future__ import annotations

import struct
import sys
import zipfile
from pathlib import Path

MIN_ALIGN = 0x4000  # 16 KB
ELF_MAGIC = b"\x7fELF"
ELFCLASS64 = 2
ELFDATA2LSB = 1
ELFDATA2MSB = 2
PT_LOAD = 1
ABIS_64BIT = ("arm64-v8a", "x86_64")


def check_elf64_load_alignments(data: bytes, label: str = "<bytes>") -> list[int]:
    """Return all PT_LOAD p_align values from an ELF64 buffer.

    Raises ValueError on malformed headers or non-ELF64 inputs.
    """
    if len(data) < 64 or data[:4] != ELF_MAGIC:
        raise ValueError(f"{label}: not a valid ELF file")
    ei_class = data[4]
    if ei_class != ELFCLASS64:
        raise ValueError(f"{label}: expected ELF64 (class 2), got class {ei_class}")
    ei_data = data[5]
    if ei_data == ELFDATA2LSB:
        endian = "<"
    elif ei_data == ELFDATA2MSB:
        endian = ">"
    else:
        raise ValueError(f"{label}: unknown ELF endianness {ei_data}")

    # ELF64 header fields: e_phoff @ 32 (uint64), e_phentsize @ 54 (uint16), e_phnum @ 56 (uint16)
    e_phoff = struct.unpack_from(f"{endian}Q", data, 32)[0]
    e_phentsize, e_phnum = struct.unpack_from(f"{endian}HH", data, 54)
    if e_phentsize < 56:
        raise ValueError(f"{label}: invalid ELF64 program header entry size {e_phentsize}")
    if e_phoff + e_phentsize * e_phnum > len(data):
        raise ValueError(f"{label}: program header table extends past EOF")

    aligns: list[int] = []
    for i in range(e_phnum):
        offset = e_phoff + i * e_phentsize
        p_type = struct.unpack_from(f"{endian}I", data, offset)[0]
        if p_type == PT_LOAD:
            # Elf64_Phdr: p_align is uint64 at offset 48
            p_align = struct.unpack_from(f"{endian}Q", data, offset + 48)[0]
            aligns.append(p_align)
    if not aligns:
        raise ValueError(f"{label}: ELF64 contains no PT_LOAD segments")
    return aligns


def is_64bit_so_entry(zip_name: str) -> bool:
    if not zip_name.endswith(".so"):
        return False
    parts = zip_name.replace("\\", "/").split("/")
    return any(part in ABIS_64BIT for part in parts)


def verify_path(path: Path) -> tuple[bool, list[str]]:
    if not path.is_file():
        return False, [f"FAIL: file not found: {path}"]

    suffix = path.suffix.lower()
    if suffix in (".apk", ".aab"):
        checked = 0
        failures: list[str] = []
        messages: list[str] = []
        with zipfile.ZipFile(path, "r") as zf:
            entries = sorted(n for n in zf.namelist() if is_64bit_so_entry(n))
            for entry in entries:
                checked += 1
                raw = zf.read(entry)
                try:
                    aligns = check_elf64_load_alignments(raw, label=entry)
                except ValueError as exc:
                    failures.append(f"FAIL: {exc}")
                    continue
                if all(a >= MIN_ALIGN for a in aligns):
                    messages.append(
                        f"OK: {entry} ({', '.join(hex(a) for a in aligns)})"
                    )
                else:
                    failures.append(
                        f"FAIL: {entry} has PT_LOAD alignment < 0x4000: "
                        f"{', '.join(hex(a) for a in aligns)}"
                    )
        if checked == 0:
            return False, [f"FAIL: {path} contains no 64-bit .so entries ({', '.join(ABIS_64BIT)})"]
        summary = f"Checked {checked} 64-bit .so file(s) in {path.name}: {len(failures)} failed."
        return len(failures) == 0, [*messages, *failures, summary]

    raw = path.read_bytes()
    try:
        aligns = check_elf64_load_alignments(raw, label=str(path))
    except ValueError as exc:
        return False, [f"FAIL: {exc}"]
    if all(a >= MIN_ALIGN for a in aligns):
        return True, [f"OK: {path} ({', '.join(hex(a) for a in aligns)})"]
    return False, [
        f"FAIL: {path} has PT_LOAD alignment < 0x4000: {', '.join(hex(a) for a in aligns)}"
    ]


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        print("Usage: check_elf_16kb.py <file.so|app.apk|app.aab> [...]", file=sys.stderr)
        return 2
    ok_all = True
    for raw_arg in argv[1:]:
        ok, lines = verify_path(Path(raw_arg))
        for line in lines:
            print(line)
        if not ok:
            ok_all = False
    return 0 if ok_all else 1


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
