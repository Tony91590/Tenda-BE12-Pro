#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Custom build script - Tenda-BE12-Pro

set -e

echo "[INFO] Converting turboacc.js line endings..."

sed -i 's/\r$//' package/mtk/applications/luci-app-turboacc-mtk/htdocs/luci-static/resources/view/turboacc.js

echo "[OK] turboacc.js line endings converted."

echo "[INFO] Updating default settings..."

sed -i 's/default-settings-chn/default-settings/g' include/target.mk

echo "[OK] Default settings updated."

echo "[INFO] Removing existing ifdown..."

rm -f package/network/config/netifd/files/sbin/ifdown

echo "[OK] Existing ifdown removed."

echo "[INFO] Creating ifdown symlink..."

ln -s ifup package/network/config/netifd/files/sbin/ifdown

echo "[OK] Symlink ifdown -> ifup created."

# Apply custom diff patch
PATCH_FILE="$GITHUB_WORKSPACE/Tenda-BE12-Pro/diff.patch"

if [ -f "$PATCH_FILE" ]; then
    echo "[INFO] Applying custom diff.patch..."
    patch -p1 < "$PATCH_FILE"
    echo "[OK] Custom diff.patch applied successfully."
else
    echo "[WARNING] diff.patch not found: $PATCH_FILE"
fi

echo "[INFO] Removing patch backup files..."

rm -f package/mtk/applications/luci-app-turboacc-mtk/htdocs/luci-static/resources/view/turboacc.js.orig
echo "[OK] turboacc.js.orig removed."

rm -f package/mtk/applications/luci-app-turboacc-mtk/root/etc/init.d/turboacc.orig
echo "[OK] turboacc.orig (init.d) removed."

rm -f package/mtk/applications/luci-app-turboacc-mtk/root/etc/uci-defaults/turboacc.orig
echo "[OK] turboacc.orig (uci-defaults) removed."

rm -f package/base-files/files/bin/config_generate.orig
echo "[OK] config_generate.orig removed."

rm -f package/base-files/files/etc/shadow.orig
echo "[OK] shadow.orig removed."

rm -f package/mtk/applications/mtwifi-cfg/files/mtwifi-cfg/mtwifi_defs.lua.orig
echo "[OK] mtwifi_defs.lua.orig removed."

rm -f feeds/luci/themes/luci-theme-argon/htdocs/luci-static/argon/css/cascade.css.orig
echo "[OK] cascade.css.orig removed."

rm -f package/mtk/drivers/wifi-profile/files/mt7992/mt7992.1.dat.orig
echo "[OK] mt7992.1.dat.orig removed."

#rm -rf package/mtk/applications/luci-app-turboacc-mtk

#git clone https://github.com/kalicyh/ImmortalWrt-tenda_be12-pro.git tmp_imm &&
#cd tmp_imm &&
#git checkout 1b9eb1188963b7a0ef899de085fd1fde3685aefa &&
#cd .. &&
#cp -r tmp_imm/package/mtk/applications/luci-app-turboacc-mtk package/mtk/applications/ &&
#rm -rf tmp_imm

# rm -rf package/mtk/applications/luci-app-turboacc-mtk

# git clone -b sauvegarde https://github.com/kalicyh/ImmortalWrt-tenda_be12-pro.git tmp_imm

# cp -r tmp_imm/package/mtk/applications/luci-app-turboacc-mtk package/mtk/applications/
# rm -rf tmp_imm

echo "[OK] All DIY part 2 operations completed successfully."
