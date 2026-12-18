# MYIR MYD-YR3506: public Rockchip U-Boot (next-dev) + public rkbin, with
# MYIR defconfig/DTS fragments.

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Immediate expansion: a lazy '=' would pick up meta-rockchip's THISDIR later
# in the parse and re-inject patches intended for JeffyCN's U-Boot tree.
PATCHPATH := "${THISDIR}/u-boot-rockchip"

SRCREV = "1c535d65b8509f388d09e49fb6961f49fda35a1d"
SRCREV_rkbin = "3e288fe814e059dd06833495f845cab04ac20a5c"
SRC_URI = " \
    git://github.com/rockchip-linux/u-boot.git;protocol=https;branch=next-dev; \
    git://github.com/rockchip-linux/rkbin.git;protocol=https;branch=master;name=rkbin;destsuffix=rkbin; \
    file://myd_yr3506_ub_defconfig \
    file://myd_yr3506.config \
    file://myd-emmc.config \
    file://myd-nand.config \
    file://myd-yr3506-emmc-evb.dts \
    file://myd-yr3506-nand-evb.dts \
    "

# The upstream recipe invokes: ./make.sh ${RK_UBOOT_CFG} --spl-new
# Feed it the board config, the machine fragments and the rkbin loader INI.
RK_UBOOT_CFG_BASE := "${RK_UBOOT_CFG}"
RK_UBOOT_CFG = "${RK_UBOOT_CFG_BASE} ${RK_UBOOT_CFG_FRAGMENTS} ../rkbin/${RK_UBOOT_INI}"

# Rockchip ddrbin defaults to 1500000 baud for early loader output. Patch the
# ddrbin used by the loader to 115200 so loader/SPL/U-Boot/kernel/userspace all
# use the same console baud rate.
do_compile:prepend() {
    param="${WORKDIR}/rkbin/tools/ddrbin_param_115200.txt"
    cat > "$param" << 'EOF'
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
EOF
    for bin in ${WORKDIR}/rkbin/bin/rk35/rk3506_ddr_*MHz*_v*.bin; do
        [ -f "$bin" ] || continue
        python3 "${WORKDIR}/rkbin/tools/ddrbin_tool.py" rk3506 "$param" "$bin" --ver_edit= || bbwarn "ddrbin_tool failed for $bin"
    done
}

# base.bbclass exports do_unpack as a Python function, so a shell append to
# do_unpack would be parsed as Python. A dedicated task avoids that entirely.
do_myir_install() {
    install -d "${S}/configs"
    install -m 0644 "${WORKDIR}/myd_yr3506_ub_defconfig" "${S}/configs/"
    install -m 0644 "${WORKDIR}/myd_yr3506.config" "${S}/configs/"
    install -m 0644 "${WORKDIR}/myd-emmc.config" "${S}/configs/"
    install -m 0644 "${WORKDIR}/myd-nand.config" "${S}/configs/"

    install -d "${S}/arch/arm/dts"
    install -m 0644 "${WORKDIR}/myd-yr3506-emmc-evb.dts" "${S}/arch/arm/dts/"
    install -m 0644 "${WORKDIR}/myd-yr3506-nand-evb.dts" "${S}/arch/arm/dts/"
}

addtask myir_install after do_unpack before do_patch

# Rockchip's 2017.09 U-Boot forces -Werror with the host toolchain. Newer GCC
# emits extra maybe-uninitialized/enum-int-mismatch diagnostics, so keep the
# warnings but do not let them fail the build.
do_configure:append() {
	sed -i -e 's/^\(KBUILD_CFLAGS[[:space:]]*+= -fshort-wchar\) -Werror$/\1/' ${S}/Makefile
}
