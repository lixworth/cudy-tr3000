#!/bin/bash
set -euo pipefail
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Modify default IP
sed -i 's/192.168.1.1/10.250.0.1/g' package/base-files/files/bin/config_generate

# Modify default theme
sed -i 's/luci-theme-bootstrap/luci-theme-material/g' feeds/luci/collections/luci/Makefile

# Modify hostname
sed -i 's/OpenWrt/StudioWrt-Router/g' package/base-files/files/bin/config_generate

# 临时解决Rust问题
sed -i 's/ci-llvm=true/ci-llvm=false/g' feeds/packages/lang/rust/Makefile

# add date in output file name
sed -i -e '/^IMG_PREFIX:=/i BUILD_DATE := $(shell date +%Y%m%d)' \
       -e '/^IMG_PREFIX:=/ s/\($(SUBTARGET)\)/\1-$(BUILD_DATE)/' include/image.mk

# set ubi to 122M
DTS="target/linux/mediatek/dts/mt7981b-cudy-tr3000-v1-ubootmod.dts"
if grep -q 'reg = <0x5c0000 0x7000000>;' "$DTS"; then
  sed -i \
    -e 's/model = "Cudy TR3000 v1 ubi 112M";/model = "Cudy TR3000 v1 ubi 122M";/' \
    -e 's/reg = <0x5c0000 0x7000000>;/reg = <0x5c0000 0x7a40000>;/' \
    "$DTS"
elif ! grep -q 'reg = <0x5c0000 0x7a40000>;' "$DTS"; then
  echo "Unexpected TR3000 ubootmod partition layout: $DTS" >&2
  exit 1
fi

IMAGE_MK="target/linux/mediatek/image/filogic.mk"
UBOOTMOD_RECIPE="$(sed -n '/define Device\/cudy_tr3000-v1-ubootmod/,/endef/p' "$IMAGE_MK")"
if grep -q 'IMAGE_SIZE := 114688k' <<< "$UBOOTMOD_RECIPE"; then
  sed -i '/define Device\/cudy_tr3000-v1-ubootmod/,/endef/ s/IMAGE_SIZE := 114688k/IMAGE_SIZE := 125184k/' "$IMAGE_MK"
elif ! grep -q 'IMAGE_SIZE := 125184k' <<< "$UBOOTMOD_RECIPE"; then
  echo "Unexpected TR3000 ubootmod image size: $IMAGE_MK" >&2
  exit 1
fi
