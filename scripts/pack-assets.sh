#!/usr/bin/env bash
# Repack binary assets from game/assets into assets-archive/ base64 chunks.
# Run this after changing art/audio/fonts/video, then commit the chunks.
set -euo pipefail
cd "$(dirname "$0")/.."

find game/assets -type f \( -iname '*.png' -o -iname '*.webp' -o -iname '*.wav' \
  -o -iname '*.ogg' -o -iname '*.mp3' -o -iname '*.ogv' -o -iname '*.ttf' \
  -o -iname '*.otf' -o -iname '*.jpg' -o -iname '*.jpeg' \) -print0 \
  | sort -z | sed -z 's|^game/||' > /tmp/btv-binlist0

(cd game && while IFS= read -r -d '' f; do sha256sum "$f"; done < /tmp/btv-binlist0) \
  > assets-archive/MANIFEST.sha256

tar --null -cf - -C game -T /tmp/btv-binlist0 | zstd -19 -T0 -q -f -o assets-archive.tar.zst
sha256sum assets-archive.tar.zst | sed 's|assets-archive.tar.zst|assets-archive.tar.zst|' \
  > assets-archive/ARCHIVE.sha256

rm -f assets-archive/chunk-*.b64
base64 -w 100 assets-archive.tar.zst > /tmp/btv-assets.b64
split -b 4194304 -d -a 2 /tmp/btv-assets.b64 assets-archive/chunk-
for f in assets-archive/chunk-*; do mv "$f" "$f.b64"; done
(cd assets-archive && sha256sum chunk-*.b64 > CHUNKS.sha256)
rm -f assets-archive.tar.zst
echo "Packed $(wc -l < assets-archive/MANIFEST.sha256) files into $(ls assets-archive/chunk-*.b64 | wc -l) chunks."
