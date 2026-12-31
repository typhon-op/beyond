#!/usr/bin/env bash
# Reassemble the binary game assets (sprites, audio, fonts, intro video)
# from the base64 chunks in assets-archive/ and extract them into game/.
# The chunks exist because binary files cannot be pushed through the
# text-only snapshot tool used to seed this repository.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "Verifying chunks..."
(cd assets-archive && sha256sum -c CHUNKS.sha256)

echo "Decoding archive..."
cat assets-archive/chunk-*.b64 | base64 -d > assets-archive.tar.zst

echo "Verifying archive..."
sha256sum -c assets-archive/ARCHIVE.sha256

echo "Extracting into game/ ..."
tar --zstd -xf assets-archive.tar.zst -C game
rm -f assets-archive.tar.zst

echo "Verifying extracted files against manifest..."
(cd game && sha256sum -c ../assets-archive/MANIFEST.sha256 > /dev/null)
echo "Assets OK: $(wc -l < assets-archive/MANIFEST.sha256) binary files restored."
