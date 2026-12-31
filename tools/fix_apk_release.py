#!/usr/bin/env python3
"""Post-process Godot Android APK: duplicate provider authority + compiled themed icon.
Replaces the second (InitializationProvider) authority string in the binary
manifest with a same-length unique authority, and copies the already-compiled
adaptive icon.xml over the raw themed_icon.xml Godot injects. No signing here.
"""
import shutil, sys, zipfile
from pathlib import Path
apk = Path(sys.argv[1])
tmp = apk.with_suffix('.fixed.apk')
old = 'com.lucas.beyondtheveil.fileprovider'.encode('utf-16le')
new = 'com.lucas.beyondtheveil.initprovider'.encode('utf-16le')
assert len(old) == len(new)
with zipfile.ZipFile(apk) as zin:
    manifest = zin.read('AndroidManifest.xml')
    icon_xml = zin.read('res/mipmap-anydpi-v26/icon.xml')
    assert icon_xml[:4] == b'\x03\x00\x08\x00', 'icon.xml is not compiled binary XML'
    first = manifest.find(old)
    second = manifest.find(old, first + len(old))
    assert first >= 0 and second > first, 'duplicate provider authority not found'
    manifest = manifest[:first] + new + manifest[first + len(old):]  # first pool entry = InitializationProvider
    with zipfile.ZipFile(tmp, 'w', zipfile.ZIP_DEFLATED) as zout:
        for item in zin.infolist():
            data = zin.read(item.filename)
            if item.filename == 'AndroidManifest.xml':
                data = manifest
            elif item.filename == 'res/mipmap-anydpi-v26/themed_icon.xml':
                data = icon_xml
            # Preserve compression type (stored native libs must stay stored for zipalign -p).
            zout.writestr(item, data)
        if 'res/mipmap-anydpi-v26/themed_icon.xml' not in zin.namelist():
            zout.writestr('res/mipmap-anydpi-v26/themed_icon.xml', icon_xml)
shutil.move(tmp, apk)
print('provider authority deduped; themed_icon.xml compiled')
