
#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part1.sh
# Description: OpenWrt DIY script part 1 (Before Update feeds)
#

set -e

# Uncomment a feed source
#sed -i 's/^#\(.*helloworld\)/\1/' feeds.conf.default

# Add a feed source
#echo 'src-git helloworld https://github.com/fw876/helloworld' >>feeds.conf.default
#echo 'src-git passwall https://github.com/xiaorouji/openwrt-passwall' >>feeds.conf.default
#echo 'src-git messense https://github.com/messense/aliyundrive-webdav' >>feeds.conf.default

echo "[INFO] Creating feeds.conf.default..."

cat > feeds.conf.default << 'EOF'
src-git packages https://github.com/immortalwrt/packages.git;openwrt-24.10
src-git luci https://github.com/immortalwrt/luci.git;openwrt-24.10
src-git routing https://github.com/immortalwrt/routing.git;openwrt-24.10
src-git telephony https://github.com/immortalwrt/telephony.git;openwrt-24.10
EOF

echo "[OK] feeds.conf.default created successfully."

echo "[INFO] Verifying feeds.conf.default..."

test -s feeds.conf.default

echo "[OK] feeds.conf.default exists and is not empty."

# ============================================================
# Tenda BE12 Pro - MTWiFi7 / Kernel 6.6 modifications
# ============================================================

echo "[INFO] Installing Tenda BE12 Pro DTS..."

DTS_URL="https://raw.githubusercontent.com/Tony91590/MaoWrt/refs/heads/main/patches/237-mtwifi7-6.6/mt7987a-tenda-be12-pro.dts"
DTS_DST="target/linux/mediatek/dts/mt7987a-tenda-be12-pro.dts"

test -d "target/linux/mediatek/dts"

curl -fsSL "$DTS_URL" -o "${DTS_DST}.tmp"
mv "${DTS_DST}.tmp" "$DTS_DST"

echo "[OK] Tenda BE12 Pro DTS installed."

echo "[INFO] Applying Tenda BE12 Pro source modifications..."

python3 - <<'PY'
from pathlib import Path

SRC_DIR = Path.cwd()

def read_file(path):
    if not path.is_file():
        raise SystemExit(f"[FATAL] Missing file: {path}")
    return path.read_text(encoding="utf-8")

# 1. filogic.mk
mk_path = SRC_DIR / "target/linux/mediatek/image/filogic.mk"
mk = read_file(mk_path)

if "define Build/tenda-mkdualimageheader" not in mk:
    hdr_recipe = """
define Build/tenda-mkdualimageheader
\tprintf '%b' "\\x47\\x6f\\x64\\x31\\x00\\x00\\x00\\x00" >"$@.new"
\tgzip -c "$@" | tail -c8 >>"$@.new"
\tcat "$@" >>"$@.new"
\tmv "$@.new" "$@"
endef
"""
    anchor = "define Device/hiveton-h5000m"

    if anchor not in mk:
        raise SystemExit(f"[FATAL] Anchor '{anchor}' not found in filogic.mk")

    mk = mk.replace(anchor, hdr_recipe + "\n" + anchor, 1)

if "define Device/tenda_be12-pro" not in mk:
    dev_block = """
define Device/tenda_be12-pro
  DEVICE_VENDOR := Tenda
  DEVICE_MODEL := BE12 Pro
  DEVICE_DTS := mt7987a-tenda-be12-pro
  DEVICE_DTS_DIR := ../dts
  DEVICE_PACKAGES := kmod-mt798x-2p5g-phy mt798x-2p5g-phy-firmware-internal \\
\tkmod-phy-airoha-en8811h airoha-en8811h-firmware \\
\tkmod-mediatek_hnat kmod-mtk_wed kmod-warp \\
\tkmod-mt_wifi7 kmod-mt7992 kmod-mt799a kmod-mt_hwifi \\
\tmtwifi-cfg luci-app-mtwifi-cfg luci-app-turboacc-mtk luci-app-eqos-mtk \\
\tkmod-gpio-button-hotplug kmod-leds-gpio kmod-crypto-hw-safexcel kmod-mtd-rw
  UBINIZE_OPTS := -E 5
  BLOCKSIZE := 128k
  PAGESIZE := 2048
  KERNEL_LOADADDR := 0x40000000
  KERNEL_INITRAMFS := kernel-bin | lzma | \\
\tfit lzma $$(KDIR)/image-$$(firstword $$(DEVICE_DTS)).dtb with-initrd | pad-to 64k
  IMAGE/sysupgrade.bin := append-kernel | tenda-mkdualimageheader | sysupgrade-tar kernel=$$$$@ | append-metadata
  SUPPORTED_DEVICES += tenda,be12-pro
endef
TARGET_DEVICES += tenda_be12-pro
"""
    mk = mk.rstrip() + "\n" + dev_block + "\n"

mk_path.write_text(mk, encoding="utf-8")
print("[OK] filogic.mk updated.")

# 2. 02_network
net_path = SRC_DIR / "target/linux/mediatek/filogic/base-files/etc/board.d/02_network"
net = read_file(net_path)

if "tenda,be12-pro)" not in net:
    anchor = "\thiveton,h5000m|\\"
    add_blk = (
        '\ttenda,be12-pro)\n'
        '\t\tucidef_set_interfaces_lan_wan "lan3 lan4 lan5 eth1" eth2\n'
        '\t\t;;\n'
    )

    if anchor not in net:
        raise SystemExit("[FATAL] Anchor not found in 02_network")

    net = net.replace(anchor, add_blk + anchor, 1)
    net_path.write_text(net, encoding="utf-8")

print("[OK] 02_network updated.")

# 3. AN8855 built-in drivers
kcfg_path = SRC_DIR / "target/linux/mediatek/filogic/config-6.6"

if kcfg_path.is_file():
    kcfg = kcfg_path.read_text(encoding="utf-8")

    for sym in (
        "CONFIG_MFD_AIROHA_AN8855",
        "CONFIG_NET_DSA_AN8855",
        "CONFIG_MDIO_AN8855",
        "CONFIG_AIR_AN8855_PHY",
        "CONFIG_NVMEM_AN8855_EFUSE",
    ):
        unset = f"# {sym} is not set"

        if unset in kcfg:
            kcfg = kcfg.replace(unset, f"{sym}=y")
        elif f"{sym}=y" not in kcfg:
            kcfg += f"\n{sym}=y\n"

    kcfg_path.write_text(kcfg, encoding="utf-8")
    print("[OK] AN8855 built-in drivers enabled.")

# 4. Restore mainline EN8811H driver
hack_patch = SRC_DIR / "target/linux/mediatek/patches-6.6/9995-hack.patch"

if hack_patch.is_file():
    hp = hack_patch.read_text(encoding="utf-8")

    if "drivers/net/phy/Makefile" in hp and "--- a/drivers/usb/serial/option.c" in hp:
        hp = hp[hp.index("--- a/drivers/usb/serial/option.c"):]
        hack_patch.write_text(hp, encoding="utf-8")
        print("[OK] Removed broken EN8811 Makefile override.")

# 5. Restore EN8811H in an existing kernel build directory
for phy_mk in SRC_DIR.glob(
    "build_dir/target-*/linux-mediatek_*/linux-6.6.*/drivers/net/phy/Makefile"
):
    pm = phy_mk.read_text(encoding="utf-8")

    bad_blk = (
        "air_en8811-y := air_en8811h_main.o air_en8811h_api.o\n"
        "obj-$(CONFIG_AIR_EN8811H_PHY)   += air_en8811.o"
    )

    if bad_blk in pm:
        pm = pm.replace(
            bad_blk,
            "obj-$(CONFIG_AIR_EN8811H_PHY)   += air_en8811h.o"
        )
        phy_mk.write_text(pm, encoding="utf-8")
        print(f"[OK] Restored EN8811H in {phy_mk}")

# 6. EN8811H packaging and AutoLoad
netdev_mk = SRC_DIR / "package/kernel/linux/modules/netdevices.mk"

if netdev_mk.is_file():
    nd = netdev_mk.read_text(encoding="utf-8")

    nd_new = nd.replace(
        "$(LINUX_DIR)/drivers/net/phy/air_en8811.ko",
        "$(LINUX_DIR)/drivers/net/phy/air_en8811h.ko",
    ).replace(
        "AutoLoad,20,air_en8811h,1",
        "AutoLoad,18,air_en8811h,1",
    ).replace(
        "AutoLoad,20,air_en8811,1",
        "AutoLoad,18,air_en8811h,1",
    )

    if nd_new != nd:
        netdev_mk.write_text(nd_new, encoding="utf-8")
        print("[OK] EN8811H packaging and AutoLoad updated.")

# 7. MTK HWIFI memory shrink configuration
hwifi_mk = SRC_DIR / "package/mtk/drivers/mt_hwifi/Makefile"

if hwifi_mk.is_file():
    hm = hwifi_mk.read_text(encoding="utf-8")

    old_shrink = (
        "ifeq ($(CONFIG_MTK_HWIFI_MEM_SHRINK),y)\n"
        "\tMTK_HWIFI_C_FLAGS+=CONFIG_HWIFI_MEM_SHRINK=y\n"
        "endif"
    )

    new_shrink = (
        "ifeq ($(CONFIG_MTK_HWIFI_MEM_SHRINK),y)\n"
        "\tMTK_HWIFI_C_FLAGS+=CONFIG_HWIFI_MEM_SHRINK=y\n"
        "else\n"
        "\tMTK_HWIFI_C_FLAGS+=CONFIG_HWIFI_MEM_SHRINK=n\n"
        "endif"
    )

    if old_shrink in hm:
        hm = hm.replace(old_shrink, new_shrink, 1)
        hwifi_mk.write_text(hm, encoding="utf-8")
        print("[OK] MTK HWIFI memory shrink configuration fixed.")

print("[OK] All Tenda BE12 Pro modifications completed.")
PY

echo "[OK] All DIY part 1 operations completed successfully."
