#!/bin/bash
#
# make_recovery_zip.sh - bikin zip crDroid yang bisa di-flash dari recovery
# (OrangeFox / TWRP), dari hasil build biasa.
#
# Kenapa perlu: brunch menghasilkan paket OTA A/B murni (payload.bin) yang
# HANYA bisa dipasang update_engine / adb sideload dengan cert yang cocok.
# Zip ini menggantinya dengan installer shell yang menulis image langsung
# ke partisi slot aktif, jadi bisa dipakai siapa saja yang bootloader-nya
# sudah unlocked dan punya custom recovery.
#
# Pakai:
#   ./romzip/make_recovery_zip.sh                    # auto cari out/ di $OUT atau ./out
#   ./romzip/make_recovery_zip.sh /path/ke/out/target/product/x669c
#
# Hasil: <out>/crDroidAndroid-*-x669c-RECOVERY.zip
# Dibuat oleh opencode.

set -u

DEVICE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SRCS="$DEVICE_DIR/romzip"

SRC="${1:-}"
if [ -z "$SRC" ]; then
  if [ -n "${OUT:-}" ]; then
    SRC="$OUT"
  elif [ -d "out/target/product/x669c" ]; then
    SRC="out/target/product/x669c"
  else
    echo "[!] Folder output build tidak ditemukan. Berikan path sebagai argumen."
    exit 1
  fi
fi

[ -d "$SRC" ] || { echo "[!] $SRC bukan folder"; exit 1; }

for f in update-binary updater-script README.txt; do
  [ -s "$SRCS/$f" ] || { echo "[!] $SRCS/$f hilang"; exit 1; }
done

BUILD=$(mktemp -d "${TMPDIR:-/tmp}/romzip.XXXXXX")
trap 'rm -rf "$BUILD"' EXIT

mkdir -p "$BUILD/META-INF/com/google/android" "$BUILD/images"
cp "$SRCS/update-binary" "$BUILD/META-INF/com/google/android/update-binary"
cp "$SRCS/updater-script" "$BUILD/META-INF/com/google/android/updater-script"
cp "$SRCS/README.txt" "$BUILD/README.txt"
chmod 755 "$BUILD/META-INF/com/google/android/update-binary"

cd "$BUILD" || exit 1
: > images/sizes.txt

# X669C tidak punya partisi odm, jadi odm.img tidak ikut dikirim.
for n in system system_ext product vendor boot vbmeta; do
  if [ ! -s "$SRC/$n.img" ]; then
    echo "[!] $SRC/$n.img tidak ada atau kosong"
    exit 1
  fi
  cp "$SRC/$n.img" "images/$n.img"
  printf "%s.img %s\n" "$n" "$(stat -c%s "images/$n.img")" >> images/sizes.txt
done

echo "--- ukuran image ---"
cat images/sizes.txt
du -sh images

sha256sum images/*.img > images/sha256sum.txt

STAMP=$(date +%Y%m%d)
OUTZIP="$SRC/crDroidAndroid-17.0-$STAMP-x669c-RECOVERY.zip"
rm -f "$OUTZIP"
echo "--- zip ---"
zip -6 -r -q "$OUTZIP" META-INF images README.txt

echo "--- hasil ---"
ls -l "$OUTZIP" | awk '{print $5" bytes  "$9}'
sha256sum "$OUTZIP"
