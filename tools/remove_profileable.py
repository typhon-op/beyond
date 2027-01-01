#!/usr/bin/env python3
"""Remove <profileable android:shell="true"> from a Godot template APK.

The non-Gradle Android export template bakes the profileable element into
the binary AndroidManifest.xml; there is no export-preset switch for it
(the Gradle source manifest in game/android/build/ no longer has it).
AXML is a flat chunk list, so dropping the profileable start/end element
chunks and fixing the file-size header yields a valid manifest (unused
string-pool entries are harmless). Run before zipalign/apksigner, like
fix_apk_release.py. Usage: remove_profileable.py <apk>
"""
import shutil
import struct
import sys
import zipfile
from pathlib import Path


def string_pool(data: bytes, off: int) -> list[str]:
    _typ, header_size, _size = struct.unpack_from("<HHI", data, off)
    count, _styles, flags, strings_start, _styles_start = struct.unpack_from(
        "<IIIII", data, off + 8
    )
    utf8 = bool(flags & 0x100)
    out = []
    for i in range(count):
        rel = struct.unpack_from("<I", data, off + header_size + i * 4)[0]
        pos = off + strings_start + rel
        if utf8:
            # u8len (chars) then u8len (bytes), each 1-2 bytes
            for _ in range(2):
                b = data[pos]
                pos += 2 if b & 0x80 else 1
            end = data.index(b"\x00", pos)
            out.append(data[pos:end].decode("utf-8", "replace"))
        else:
            length = struct.unpack_from("<H", data, pos)[0]
            pos += 2
            if length & 0x8000:
                length = ((length & 0x7FFF) << 16) | struct.unpack_from("<H", data, pos)[0]
                pos += 2
            out.append(data[pos:pos + length * 2].decode("utf-16le", "replace"))
    return out


def strip_profileable(manifest: bytes) -> bytes:
    typ, header_size, size = struct.unpack_from("<HHI", manifest, 0)
    assert typ == 0x0003 and size == len(manifest), "not binary AndroidManifest.xml"
    chunks = []
    off = header_size
    strings: list[str] = []
    while off < len(manifest):
        ctyp, _chs, csize = struct.unpack_from("<HHI", manifest, off)
        assert csize > 0, f"bad chunk at {off}"
        if ctyp == 0x0001:
            strings = string_pool(manifest, off)
        chunks.append((off, ctyp, csize))
        off += csize
    assert strings, "no string pool"
    drop = set()
    for idx, (off, ctyp, _csize) in enumerate(chunks):
        if ctyp != 0x0102:  # start element
            continue
        # ResXMLTree_attrExt after node header: ns(4) name(4) ...
        name_idx = struct.unpack_from("<I", manifest, off + 20)[0]
        if strings[name_idx] != "profileable":
            continue
        drop.add(idx)
        # matching end element is the next chunk (profileable has no children)
        eoff, etyp, _esize = chunks[idx + 1]
        ename_idx = struct.unpack_from("<I", manifest, eoff + 20)[0]
        assert etyp == 0x0103 and strings[ename_idx] == "profileable", "unmatched profileable"
        drop.add(idx + 1)
    assert drop, "profileable element not found (already removed?)"
    kept = [manifest[off:off + csize] for i, (off, _t, csize) in enumerate(chunks) if i not in drop]
    body = b"".join(kept)
    header = struct.pack("<HHI", typ, header_size, header_size + len(body))
    return header + body


def main() -> None:
    apk = Path(sys.argv[1])
    tmp = apk.with_suffix(".noprofile.apk")
    with zipfile.ZipFile(apk) as zin:
        manifest = strip_profileable(zin.read("AndroidManifest.xml"))
        with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as zout:
            for item in zin.infolist():
                data = manifest if item.filename == "AndroidManifest.xml" else zin.read(item.filename)
                zout.writestr(item, data)  # preserve compression (stored .so)
    shutil.move(tmp, apk)
    print("profileable element removed from AndroidManifest.xml")


if __name__ == "__main__":
    main()
