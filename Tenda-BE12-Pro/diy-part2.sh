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

# Apply custom Tenda BE12 Pro patch
PATCH_FILE="$GITHUB_WORKSPACE/Tenda-BE12-Pro/diff.patch"

if [ -f "$PATCH_FILE" ]; then
    echo "[INFO] Applying Tenda BE12 Pro support patch..."
    patch -p1 < "$PATCH_FILE"
    echo "[OK] Tenda BE12 Pro support patch applied successfully."
else
    echo "[WARNING] Tenda BE12 Pro patch not found: $PATCH_FILE"
fi

# Apply custom Argon theme patch
ARGON_PATCH="$GITHUB_WORKSPACE/Tenda-BE12-Pro/argon.patch"

if [ -f "$ARGON_PATCH" ]; then
    echo "[INFO] Applying Argon theme patch..."
    patch -p1 < "$ARGON_PATCH"
    echo "[OK] Argon theme patch applied successfully."
else
    echo "[WARNING] Argon theme patch not found: $ARGON_PATCH"
fi

echo "[INFO] Removing patch backup files..."

rm -f \
package/emortal/default-settings/files/99-default-settings.orig \
package/kernel/linux/modules/netdevices.mk.orig \
package/mtk/applications/luci-app-eqos-mtk/root/etc/init.d/eqos.orig \
package/mtk/applications/luci-app-mtk/luasrc/controller/mtkwifi.lua.orig \
package/mtk/applications/luci-app-mtk/luasrc/view/admin_mtk/mtk_wifi_apcli.htm.orig \
package/mtk/applications/luci-app-mtk/root/usr/lib/lua/mtkwifi.lua.orig \
package/mtk/applications/luci-app-mtwifi-cfg/root/usr/share/luci-app-mtwifi-cfg/wireless-mtk.js.orig \
package/mtk/applications/mtwifi-cfg/files/l1util/l1dat_parser.lua.orig \
package/mtk/applications/mtwifi-cfg/files/l1util/l1util.orig \
package/mtk/applications/mtwifi-cfg/files/mtwifi-cfg/mtwifi_cfg.orig \
package/mtk/applications/mtwifi-cfg/files/mtwifi-cfg/mtwifi_defs.lua.orig \
package/mtk/applications/mtwifi-cfg/files/mtwifi.sh.orig \
package/mtk/drivers/mt_hwifi/src/wlan_hwifi/config.mk.orig \
package/mtk/drivers/mt_hwifi/Makefile.orig \
package/mtk/drivers/mt_wifi7/Makefile.orig \
package/mtk/drivers/mt_wifi7/files/wifi_testmode.init.orig \
package/mtk/drivers/mt_wifi7/src/mt_wifi/common/ba_action.c.orig \
package/mtk/drivers/wifi-profile/files/common/quick_setting.lua.orig \
package/mtk/drivers/wifi-profile/files/mt7992/mt7992.1.dat.orig \
target/linux/mediatek/files-6.6/drivers/net/ethernet/mediatek/mtk_hnat/hnat.c.orig \
target/linux/mediatek/files-6.6/drivers/net/ethernet/mediatek/mtk_hnat/nf_hnat_mtk.h.orig \
target/linux/mediatek/filogic/base-files/etc/board.d/02_network.orig \
target/linux/mediatek/filogic/config-6.6.orig \
target/linux/mediatek/image/filogic.mk.orig \
target/linux/mediatek/patches-6.6/9995-hack.patch.orig \
package/mtk/applications/luci-app-turboacc-mtk/htdocs/luci-static/resources/view/turboacc.js.orig \
package/mtk/applications/luci-app-turboacc-mtk/root/etc/init.d/turboacc.orig \
package/mtk/applications/luci-app-turboacc-mtk/root/etc/uci-defaults/turboacc.orig \
package/base-files/files/bin/config_generate.orig \
package/base-files/files/etc/shadow.orig \
feeds/luci/themes/luci-theme-argon/htdocs/luci-static/argon/css/cascade.css.orig

echo "Suppression des fichiers .orig terminée."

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
