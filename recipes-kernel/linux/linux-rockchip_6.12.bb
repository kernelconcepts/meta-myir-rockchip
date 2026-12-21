# Copyright (C) 2024, Rockchip Electronics Co., Ltd
# Released under the MIT license (see COPYING.MIT for the terms)

require recipes-kernel/linux/linux-yocto.inc
require recipes-kernel/linux/linux-rockchip.inc

inherit local-git

# MYIR MYD-YR3506: use the public Rockchip BSP kernel (6.12.y)
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# No PATCHPATH: do not import meta-rockchip's JeffyCN patches, which do not
# apply to the public Rockchip develop-6.12 tree.

SRC_URI = " \
	git://github.com/rockchip-linux/kernel.git;protocol=https;branch=develop-6.12; \
	file://myd-yr3506-base.dtsi \
	file://myd-yr3506-base-spi.dtsi \
	file://myd-yr3506-emmc.dts \
	file://myd-yr3506-nand.dts \
	file://myd-yr3506-display.config \
	file://${KBUILD_DEFCONFIG} \
"

SRCREV = "470f9dccbdc42e7b8a824d0a5c5640a10e9457d2"
PV = "6.12.69"

LINUX_VERSION ?= "6.12"
LIC_FILES_CHKSUM = "file://COPYING;md5=6bc538ed5bd9a7fc9398086aedcd7e46"

# The upstream recipe regenerates ${KBUILD_DEFCONFIG} from Rockchip fragments
# when it is missing from the kernel tree. Install ours first so that the
# MYIR defconfig wins, then merge the display fragment into it.
# base.bbclass exports do_unpack as a Python function; a dedicated shell task
# keeps this out of the generated Python wrapper and runs before the upstream
# do_kernel_metadata step that may regenerate the defconfig.
do_myir_install() {
	# Rockchip 6.12 moved RK DTS files under arch/arm/boot/dts/rockchip.
	install -d "${S}/arch/arm/boot/dts/rockchip"
	install -m 0644 "${WORKDIR}/myd-yr3506-base.dtsi" "${S}/arch/arm/boot/dts/rockchip/"
	install -m 0644 "${WORKDIR}/myd-yr3506-base-spi.dtsi" "${S}/arch/arm/boot/dts/rockchip/"
	install -m 0644 "${WORKDIR}/myd-yr3506-emmc.dts" "${S}/arch/arm/boot/dts/rockchip/"
	install -m 0644 "${WORKDIR}/myd-yr3506-nand.dts" "${S}/arch/arm/boot/dts/rockchip/"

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
