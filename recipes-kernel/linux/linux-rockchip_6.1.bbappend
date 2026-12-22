# MYIR board support: install board DTS/defconfig into the Rockchip BSP kernel.
# - myd-yr3506: RK3506 (arm, 6.1)
# - myd-lr3568x: RK3568 (arm64, 6.1)

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Immediate expansion: a lazy '=' would pick up meta-rockchip's THISDIR later
# in the parse and re-inject JeffyCN patches that do not apply to this tree.
PATCHPATH := "${THISDIR}/linux-rockchip_6.1"

SRCREV = "77168c8d5ab82399f65a80e9f807b50ba37cf483"
SRC_URI = " \
    git://github.com/rockchip-linux/kernel.git;protocol=https;branch=develop-6.1; \
    "

# Board files live in files/${MACHINE}/ and files/<family override>/.
# FILESPATH is built from FILESOVERRIDES (which includes MACHINEOVERRIDES),
# so plain file://<basename> entries resolve to the most specific directory.
MYIR_KERNEL_DTS = ""
MYIR_KERNEL_DTS:myd-yr3506 = " \
    myd-yr3506-base.dtsi myd-yr3506-base-spi.dtsi \
    myd-yr3506-emmc.dts myd-yr3506-nand.dts \
    "
MYIR_KERNEL_DTS:myd-lr3568x = " \
    myd-lr3568x.dts myd-lr3568x.dtsi myd-lr3568x-base.dtsi \
    myd-lr3568x-camera.dtsi myd-lr3568x-mipi101c.dtsi myd-lr3568x-n4.dtsi \
    "
MYIR_KERNEL_DISPLAY_CONFIG = ""
MYIR_KERNEL_DISPLAY_CONFIG:myd-yr3506 = "myd-yr3506-display.config"
MYIR_KERNEL_DISPLAY_CONFIG:myd-lr3568x = "myd-lr3568x-display.config"

SRC_URI:append:myd-yr3506 = " \
    file://myd-yr3506-base.dtsi \
    file://myd-yr3506-base-spi.dtsi \
    file://myd-yr3506-emmc.dts \
    file://myd-yr3506-nand.dts \
    file://myd-yr3506-display.config \
    file://${KBUILD_DEFCONFIG} \
    "
SRC_URI:append:myd-lr3568x = " \
    file://myd-lr3568x.dts \
    file://myd-lr3568x.dtsi \
    file://myd-lr3568x-base.dtsi \
    file://myd-lr3568x-camera.dtsi \
    file://myd-lr3568x-mipi101c.dtsi \
    file://myd-lr3568x-n4.dtsi \
    file://myd-lr3568x-display.config \
    file://${KBUILD_DEFCONFIG} \
    "

# The upstream recipe regenerates ${KBUILD_DEFCONFIG} from Rockchip fragments
# when it is missing from the kernel tree. Install ours first so that the
# MYIR defconfig wins, then append the display fragment to it.
# base.bbclass exports do_unpack as a Python function; a dedicated shell task
# keeps this out of the generated Python wrapper and runs before the upstream
# do_kernel_metadata step that may regenerate the defconfig.
do_myir_install() {
    [ -n "${MYIR_KERNEL_DTS}" ] || return 0

    # 6.1 layout: arm64 Rockchip DTS under dts/rockchip/, arm at dts/ top level.
    case "${ARCH}" in
        arm64) dts_dir="${S}/arch/${ARCH}/boot/dts/rockchip" ;;
        *)     dts_dir="${S}/arch/${ARCH}/boot/dts" ;;
    esac
    cfg_dir="${S}/arch/${ARCH}/configs"
    install -d "${dts_dir}" "${cfg_dir}"

    for f in ${MYIR_KERNEL_DTS}; do
        install -m 0644 "${WORKDIR}/$f" "${dts_dir}/"
    done
    install -m 0644 "${WORKDIR}/${KBUILD_DEFCONFIG}" "${cfg_dir}/${KBUILD_DEFCONFIG}"
    cat "${WORKDIR}/${MYIR_KERNEL_DISPLAY_CONFIG}" >> "${cfg_dir}/${KBUILD_DEFCONFIG}"
}

# kernel-yocto's do_kernel_checkout resets ${S}; install after it so the
# board DTS/defconfig are not discarded, and before do_kernel_metadata so the
# MYIR defconfig is the one it consumes.
addtask myir_install after do_kernel_checkout before do_kernel_metadata
