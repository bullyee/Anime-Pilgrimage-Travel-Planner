import struct
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tool"))

import check_elf_16kb  # noqa: E402


def build_minimal_elf64(aligns: list[int], *, little_endian: bool = True) -> bytes:
    """Build a minimal valid ELF64 binary with one PT_LOAD header per align."""
    endian = "<" if little_endian else ">"
    data_class = 1 if little_endian else 2
    ehdr_size = 64
    phdr_size = 56
    buf = bytearray(ehdr_size + phdr_size * len(aligns))
    buf[0:4] = b"\x7fELF"
    buf[4] = 2  # ELFCLASS64
    buf[5] = data_class
    buf[6] = 1  # EV_CURRENT
    struct.pack_into(f"{endian}Q", buf, 32, ehdr_size)  # e_phoff
    struct.pack_into(f"{endian}H", buf, 52, ehdr_size)  # e_ehsize
    struct.pack_into(f"{endian}H", buf, 54, phdr_size)  # e_phentsize
    struct.pack_into(f"{endian}H", buf, 56, len(aligns))  # e_phnum
    for idx, align in enumerate(aligns):
        off = ehdr_size + idx * phdr_size
        struct.pack_into(f"{endian}I", buf, off, 1)  # PT_LOAD
        struct.pack_into(f"{endian}Q", buf, off + 48, align)  # p_align
    return bytes(buf)


class CheckElf16KbTest(unittest.TestCase):
    def test_standalone_so_aligned_and_unaligned(self):
        with tempfile.TemporaryDirectory() as tmp:
            ok_so = Path(tmp) / "ok.so"
            bad_so = Path(tmp) / "bad.so"
            ok_so.write_bytes(build_minimal_elf64([0x4000, 0x10000]))
            bad_so.write_bytes(build_minimal_elf64([0x4000, 0x1000]))

            ok, lines = check_elf_16kb.verify_path(ok_so)
            self.assertTrue(ok, lines)
            self.assertIn("0x4000", lines[0])

            ok, lines = check_elf_16kb.verify_path(bad_so)
            self.assertFalse(ok, lines)
            self.assertIn("0x1000", lines[0])

    def test_apk_checks_all_64bit_and_ignores_32bit(self):
        with tempfile.TemporaryDirectory() as tmp:
            apk = Path(tmp) / "app.apk"
            with zipfile.ZipFile(apk, "w") as zf:
                zf.writestr("lib/arm64-v8a/libfoo.so", build_minimal_elf64([0x4000]))
                zf.writestr("lib/x86_64/libbar.so", build_minimal_elf64([0x4000]))
                # 32-bit library with 4 KB alignment must be ignored.
                zf.writestr("lib/armeabi-v7a/libold.so", b"\x7fELF\x01\x01" + b"\x00" * 60)

            ok, lines = check_elf_16kb.verify_path(apk)
            self.assertTrue(ok, lines)
            self.assertTrue(any("Checked 2 64-bit .so" in ln for ln in lines))

    def test_aab_fails_when_any_64bit_so_unaligned(self):
        with tempfile.TemporaryDirectory() as tmp:
            aab = Path(tmp) / "app.aab"
            with zipfile.ZipFile(aab, "w") as zf:
                zf.writestr("base/lib/arm64-v8a/libok.so", build_minimal_elf64([0x4000]))
                zf.writestr("base/lib/arm64-v8a/libbad.so", build_minimal_elf64([0x1000]))

            ok, lines = check_elf_16kb.verify_path(aab)
            self.assertFalse(ok, lines)
            self.assertTrue(any("libbad.so" in ln and "FAIL" in ln for ln in lines))

    def test_archive_with_no_64bit_so_fails(self):
        with tempfile.TemporaryDirectory() as tmp:
            apk = Path(tmp) / "empty.apk"
            with zipfile.ZipFile(apk, "w") as zf:
                zf.writestr("lib/armeabi-v7a/libonly32.so", b"\x7fELF\x01\x01" + b"\x00" * 60)

            ok, lines = check_elf_16kb.verify_path(apk)
            self.assertFalse(ok, lines)
            self.assertTrue(any("no 64-bit .so" in ln for ln in lines))

    def test_big_endian_elf64_supported(self):
        raw = build_minimal_elf64([0x4000], little_endian=False)
        aligns = check_elf_16kb.check_elf64_load_alignments(raw, "be.so")
        self.assertEqual(aligns, [0x4000])


if __name__ == "__main__":
    unittest.main()
