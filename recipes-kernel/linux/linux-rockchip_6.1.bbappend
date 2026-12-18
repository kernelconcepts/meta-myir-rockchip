# MYIR MYD-YR3506: use the public Rockchip BSP kernel (6.1.y)

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Immediate expansion: a lazy '=' would pick up meta-rockchip's THISDIR later
# in the parse and re-inject JeffyCN patches that do not apply to this tree.
PATCHPATH := "${THISDIR}/linux-rockchip_6.1"

SRCREV = "77168c8d5ab82399f65a80e9f807b50ba37cf483"
SRC_URI = " \
    git://github.com/rockchip-linux/kernel.git;protocol=https;branch=develop-6.1; \
    file://myd-yr3506-base.dtsi \
    file://myd-yr3506-base-spi.dtsi \
    file://myd-yr3506-emmc.dts \
    file://myd-yr3506-nand.dts \
    file://myd-yr3506-display.config \
    file://${KBUILD_DEFCONFIG} \
    "

# The upstream recipe regenerates ${KBUILD_DEFCONFIG} from Rockchip fragments
# when it is missing from the kernel tree. Install ours first so that the
# MYIR defconfig wins, then merge the display fragment into it.
# base.bbclass exports do_unpack as a Python function; a dedicated shell task
# keeps this out of the generated Python wrapper and runs before the upstream
# do_kernel_metadata step that may regenerate the defconfig.
do_myir_install() {
    install -d "${S}/arch/arm/boot/dts"
    install -m 0644 "${WORKDIR}/myd-yr3506-base.dtsi" "${S}/arch/arm/boot/dts/"
    install -m 0644 "${WORKDIR}/myd-yr3506-base-spi.dtsi" "${S}/arch/arm/boot/dts/"
    install -m 0644 "${WORKDIR}/myd-yr3506-emmc.dts" "${S}/arch/arm/boot/dts/"
    install -m 0644 "${WORKDIR}/myd-yr3506-nand.dts" "${S}/arch/arm/boot/dts/"

    install -d "${S}/arch/arm/configs"
    install -m 0644 "${WORKDIR}/${KBUILD_DEFCONFIG}" \
        "${S}/arch/arm/configs/${KBUILD_DEFCONFIG}"
    cat "${WORKDIR}/myd-yr3506-display.config" \
        >> "${S}/arch/arm/configs/${KBUILD_DEFCONFIG}"
}

# kernel-yocto's do_kernel_checkout resets ${S}; install after it so the
# board DTS/defconfig are not discarded, and before do_kernel_metadata so the
# MYIR defconfig is the one it consumes.
addtask myir_install after do_kernel_checkout before do_kernel_metadata
