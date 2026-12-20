#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KV="${KERNEL_VERSION:-6.12.123}"
XMAJOR="${KV%%.*}"
WORK="${WORK:-$ROOT/build}"
mkdir -p "$WORK" "$ROOT/out"
cd "$WORK"

if [ ! -d "linux-$KV" ]; then
  curl -fsSL "https://cdn.kernel.org/pub/linux/kernel/v${XMAJOR}.x/linux-${KV}.tar.xz" -o linux.tar.xz
  tar -xJf linux.tar.xz
  rm -f linux.tar.xz
fi
cd "linux-$KV"

echo "== applying lemonades 6.12 patch =="
patch -p1 --forward --batch --no-backup-if-mismatch < "$ROOT/patches/lemonades-6.12.patch"

echo "== configuring =="
make ARCH=arm64 LLVM=1 defconfig
scripts/kconfig/merge_config.sh -m .config \
  "$ROOT/configs/10-lemonades-base.config" \
  "$ROOT/configs/11-lemonades.config" \
  "$ROOT/configs/01-android-base-pre-common.config" \
  "$ROOT/configs/02-android-base-pre-arm64.config" \
  "$ROOT/configs/03-aosp-android-6.12-base.config" \
  "$ROOT/configs/04-android-base-conditional-arm64.config" \
  "$ROOT/configs/05-android-common.config" \
  "$ROOT/configs/06-fbcon.config" \
  "$ROOT/configs/07-disable-clang-hardening.config" \
  "$ROOT/configs/08-faster-build-time.config" \
  "$ROOT/configs/09-disable-rust.config" \
  "$ROOT/configs/12-fixups.config"
make ARCH=arm64 LLVM=1 olddefconfig

echo "== building =="
make ARCH=arm64 LLVM=1 -j"$(nproc)" Image.gz dtbs

cp -v arch/arm64/boot/Image.gz "$ROOT/out/Image.gz"
cp -v arch/arm64/boot/dts/qcom/sm8250-oneplus-lemonades.dtb "$ROOT/out/"
cp -v .config "$ROOT/out/kernel.config"
echo "== done =="
ls -lh "$ROOT/out"
