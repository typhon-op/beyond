# APK size method
Before 70,781,866 B; after 49,977,024 B (-29.4%).
Method: exclude unused painted-fight-src sheets/backups/tests from export; texture import lossless(mode0)->lossy WebP(mode1) quality 0.92 visually lossless; arm64 already single ABI; ctex deflate tested no gain (already compressed).
Verify: smoke failures=0; shot cycle 7 scenes; hub mean abs pixel diff 0.95/255 vs prior.
Remaining floor: libgodot ~24.7MB compressed, audio ~8.4MB, dex ~2MB. Further cuts need lower texture quality/ETC2 (visible risk), audio re-encode, or AAB delivery split.
