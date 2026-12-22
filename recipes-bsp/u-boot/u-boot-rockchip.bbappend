# MYIR board support for Rockchip U-Boot (next-dev) + public rkbin.
# - myd-yr3506: RK3506
# - myd-lr3568x: RK3568

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Immediate expansion: a lazy '=' would pick up meta-rockchip's THISDIR later
# in the parse and re-inject patches intended for JeffyCN's U-Boot tree.
PATCHPATH := "${THISDIR}/u-boot-rockchip"

SRCREV = "1c535d65b8509f388d09e49fb6961f49fda35a1d"
SRCREV_rkbin = "3e288fe814e059dd06833495f845cab04ac20a5c"
SRC_URI = " \
    git://github.com/rockchip-linux/u-boot.git;protocol=https;branch=next-dev; \
    git://github.com/rockchip-linux/rkbin.git;protocol=https;branch=master;name=rkbin;destsuffix=rkbin; \
    "

# Board files live in files/${MACHINE}/ and files/<family override>/.
# FILESPATH is built from FILESOVERRIDES (which includes MACHINEOVERRIDES),
# so plain file://<basename> entries resolve to the most specific directory.
MYIR_UBOOT_DTS = ""
MYIR_UBOOT_DTS:myd-yr3506 = "myd-yr3506-evb.dts"
MYIR_UBOOT_DTS:myd-lr3568x = "myd-lr3568x-evb.dts myd-lr3568x-u-boot.dtsi"

SRC_URI:append:myd-yr3506 = " \
    file://myd_yr3506_ub_defconfig \
    file://myd_yr3506.config \
    file://myd-storage.config \
    file://myd-yr3506-evb.dts \
    "

SRC_URI:append:myd-lr3568x = " \
    file://myd_lr3568x_defconfig \
    file://myd-lr3568x-emmc.config \
    file://myd-lr3568x-evb.dts \
    file://myd-lr3568x-u-boot.dtsi \
    "

# RK_UBOOT_CFG is defined per machine in conf/machine/*.conf.

# Rockchip ddrbin defaults to 1500000 baud for early loader output. Patch the
# ddrbin used by the loader to 115200 so loader/SPL/U-Boot/kernel/userspace all
# use the same console baud rate.
do_compile:prepend:myd-yr3506-emmc() {
    myd_yr3506_patch_ddrbin
}
do_compile:prepend:myd-yr3506-nand() {
    myd_yr3506_patch_ddrbin
}

myd_yr3506_patch_ddrbin() {
    param="${WORKDIR}/rkbin/tools/ddrbin_param_115200.txt"
    cat > "$param" << 'PARAM'
/* Please get help from ddrbin_tool_user_guide.txt and './ddrbin_tool -h' */
start tag=0x12345678
ddr2_freq=
lp2_freq=
ddr3_freq=
lp3_freq=
ddr4_freq=
lp4_freq=
lp4x_freq=
lp5_freq=

uart id=
uart iomux=
uart baudrate=115200

sr_idle=
pd_idle=

first scan channel=
channel mask=
stride type=
standby_idle=

dis_noc_probe_suspend=
ext_temp_ref=
link_ecc_en=
per_bank_ref_en=
derate_en=
auto_precharge_en=

res_space_remap_all=
res_space_remap_portion=

rd_vref_scan_en=
wr_vref_scan_en=
eye_2d_scan_en=

dis_train_print=

ssmod_downspread=
PARAM
    for bin in ${WORKDIR}/rkbin/bin/rk35/rk3506_ddr_*MHz*_v*.bin; do
        [ -f "$bin" ] || continue
        python3 "${WORKDIR}/rkbin/tools/ddrbin_tool.py" rk3506 "$param" "$bin" --ver_edit= || bbwarn "ddrbin_tool failed for $bin"
    done
}

# base.bbclass exports do_unpack as a Python function, so a shell append to
# do_unpack would be parsed as Python. A dedicated task avoids that entirely.
do_myir_install() {
    [ -n "${MYIR_UBOOT_DTS}" ] || return 0

    install -d "${S}/configs" "${S}/arch/arm/dts"
    for f in ${UBOOT_MACHINE}; do
        install -m 0644 "${WORKDIR}/$f" "${S}/configs/"
    done
    for f in ${MYIR_UBOOT_DTS}; do
        install -m 0644 "${WORKDIR}/$f" "${S}/arch/arm/dts/"
    done
}

addtask myir_install after do_unpack before do_patch

# Rockchip's 2017.09 U-Boot forces -Werror with the host toolchain. Newer GCC
# emits extra maybe-uninitialized/enum-int-mismatch diagnostics, so keep the
# warnings but do not let them fail the build.
do_configure:append() {
	sed -i -e 's/^\(KBUILD_CFLAGS[[:space:]]*+= -fshort-wchar\) -Werror$/\1/' ${S}/Makefile
}
