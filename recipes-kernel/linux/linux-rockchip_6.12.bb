# Copyright (C) 2024, Rockchip Electronics Co., Ltd
# Released under the MIT license (see COPYING.MIT for the terms)

require recipes-kernel/linux/linux-yocto.inc
require recipes-kernel/linux/linux-rockchip.inc

inherit local-git

# MYIR board support: public Rockchip BSP kernel (6.12.y)
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# No PATCHPATH: do not import meta-rockchip's JeffyCN patches, which do not
# apply to the public Rockchip develop-6.12 tree.

SRC_URI = " \
	git://github.com/rockchip-linux/kernel.git;protocol=https;branch=develop-6.12; \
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

SRCREV = "470f9dccbdc42e7b8a824d0a5c5640a10e9457d2"
PV = "6.12.69"

LINUX_VERSION ?= "6.12"
LIC_FILES_CHKSUM = "file://COPYING;md5=6bc538ed5bd9a7fc9398086aedcd7e46"

# The upstream recipe regenerates ${KBUILD_DEFCONFIG} from Rockchip fragments
# when it is missing from the kernel tree. Install ours first so that the
# MYIR defconfig wins, then append the display fragment to it.
# base.bbclass exports do_unpack as a Python function; a dedicated shell task
# keeps this out of the generated Python wrapper and runs before the upstream
# do_kernel_metadata step that may regenerate the defconfig.
do_myir_install() {
	[ -n "${MYIR_KERNEL_DTS}" ] || return 0

	# 6.12 layout: all Rockchip DTS files under dts/rockchip/.
	dts_dir="${S}/arch/${ARCH}/boot/dts/rockchip"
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
