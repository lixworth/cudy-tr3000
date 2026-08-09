#!/bin/bash
set -euo pipefail

VERSION="26.8.7-1"
BASE_URL="https://github.com/Openwrt-Passwall/openwrt-passwall2/releases/download/$VERSION"
PACKAGE_DIR="package/luci-app-passwall2-prebuilt"
ROOTFS_DIR="$PACKAGE_DIR/files/rootfs"
WORK_DIR="$(mktemp -d /tmp/passwall2-prebuilt.XXXXXX)"
trap 'rm -rf "$WORK_DIR"' EXIT

download() {
  local file="$1"
  local checksum="$2"
  if [ -n "${PASSWALL2_CACHE_DIR:-}" ] && [ -f "$PASSWALL2_CACHE_DIR/$file" ]; then
    cp "$PASSWALL2_CACHE_DIR/$file" "$WORK_DIR/$file"
  else
    curl -fL --retry 5 --retry-all-errors --connect-timeout 20 \
      -o "$WORK_DIR/$file" "$BASE_URL/$file"
  fi
  echo "$checksum  $WORK_DIR/$file" | sha256sum -c -
}

extract_ipk() {
  local ipk="$1"
  local unpack_dir="$WORK_DIR/unpack"
  rm -rf "$unpack_dir"
  mkdir -p "$unpack_dir"

  if tar -tzf "$ipk" >/dev/null 2>&1; then
    tar -xzf "$ipk" -C "$unpack_dir"
  else
    (cd "$unpack_dir" && ar x "$ipk")
  fi

  local data_archive
  data_archive="$(find "$unpack_dir" -maxdepth 1 -type f -name 'data.tar.*' -print -quit)"
  [ -n "$data_archive" ] || {
    echo "No data archive found in $ipk" >&2
    exit 1
  }
  tar -xf "$data_archive" -C "$ROOTFS_DIR"
}

COMPONENTS="passwall_packages_ipk_aarch64_cortex-a53.zip"
APP="luci-app-passwall2_26.8.7-r1_all.ipk"
I18N="luci-i18n-passwall2-zh-cn_26.8.7_all.ipk"

download "$COMPONENTS" "0951bfbf36236de79db6f03bcdfd24082dd5b1cbd4fc3e40728ed4c6d03be95a"
download "$APP" "3be11ba1bab2160bbeb399ce0a5e473c6b1ee2f7ee697e27fc67626f71f43844"
download "$I18N" "3eb1c2ae2c9b69c3d535e98b5844751aeafe98935c78e9cfdbf3abc65b888ce6"

mkdir -p "$WORK_DIR/components" "$ROOTFS_DIR"
rm -rf "$ROOTFS_DIR"
mkdir -p "$ROOTFS_DIR"
unzip -q "$WORK_DIR/$COMPONENTS" -d "$WORK_DIR/components"

SELECTED="$WORK_DIR/selected"
: > "$SELECTED"
while IFS= read -r ipk; do
  [ -f "$ipk" ] || continue
  filename="$(basename "$ipk")"
  case "$filename" in
    luci-app-passwall2_*|luci-i18n-passwall2-zh-cn_*|chinadns-ng_*|dns2socks_*|geoview_*|ipt2socks_*|sing-box_*|tcping_*|v2ray-geoip_*|v2ray-geosite_*|xray-core_*)
      extract_ipk "$ipk"
      printf '%s\n' "$filename" >> "$SELECTED"
      ;;
  esac
done < <(printf '%s\n%s\n' "$WORK_DIR/$APP" "$WORK_DIR/$I18N"; find "$WORK_DIR/components" -type f -name '*.ipk' -print)

for required in luci-app-passwall2 luci-i18n-passwall2-zh-cn geoview sing-box tcping v2ray-geoip v2ray-geosite xray-core; do
  grep -q "^${required}[_-]" "$SELECTED" || {
    echo "Required Passwall2 package missing: $required" >&2
    exit 1
  }
done

echo "Included Passwall2 26.8.7 packages:"
sort "$SELECTED"
