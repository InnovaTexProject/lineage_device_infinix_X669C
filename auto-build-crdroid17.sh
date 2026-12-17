#!/usr/bin/env bash
# Turnkey crDroid 17 (Android 17) Builder for Infinix HOT 30i (X669C / MT6765H)
# Tested config: fixed MT6765H boot offsets, LK cmdline, VNDK 31, FCM 5/6,
# Hybrid AIDL Wi-Fi + MTK AIDL HALs, SukiSU-Nova b123+ kernel.
set -euo pipefail

BUILD_DIR="${1:-$HOME/crdroid17}"
JOBS="$(nproc --all)"

echo "=== [1/5] Setup ccache & build directory ($BUILD_DIR, jobs=$JOBS) ==="
mkdir -p "$BUILD_DIR/.repo/local_manifests" "$HOME/.ccache"
export USE_CCACHE=1
export CCACHE_EXEC="$(which ccache || echo /usr/bin/ccache)"
export CCACHE_DIR="$HOME/.ccache"
ccache -M 50G || true
cd "$BUILD_DIR"

echo "=== [2/5] repo init crDroid 17.0 (shallow --depth=1 for fast sync) ==="
if [ ! -d ".repo/manifests" ]; then
  repo init -u https://github.com/crDroidAndroid/android.git -b 17.0 --git-lfs --depth=1
fi

echo "=== [3/5] Pull turnkey InnovaTex local_manifest.xml from GitHub ==="
curl -fsSL "https://raw.githubusercontent.com/InnovaTexProject/lineage_device_infinix_X669C/crdroid-17/local_manifest.xml" \
  -o .repo/local_manifests/x669c.xml

echo "=== [4/5] repo sync ==="
repo sync -c --no-clone-bundle --no-tags --optimized-fetch --prune -j"$JOBS"

echo "=== [5/5] Build crDroid 17 for x669c ==="
set +u
source build/envsetup.sh
brunch x669c
