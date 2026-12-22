# Copyright (c) 2026
# Released under the MIT license (see COPYING.MIT for the terms)

# Common settings for both MYD-YR3506 storage variants.
require conf/machine/include/rk3506.inc

# Machine family override: files shared by both variants live in files/myd-yr3506/
# and are found by FILESPATH alongside files/${MACHINE}/.
MACHINEOVERRIDES =. "myd-yr3506:"

SERIAL_CONSOLES = "115200;ttyFIQ0"
USE_VT = "1"
SYSVINIT_ENABLED_GETTYS = "1 2 3 4 5 6 7 8"

MACHINE_FEATURES += "usbhost"

KERNEL_IMAGETYPE ?= "Image"
ROCKCHIP_KERNEL_IMAGES = "1"

# Rockchip-specific image tasks (WIC/parameter/loader image handling).
IMAGE_CLASSES += "rockchip-image"

PREFERRED_PROVIDER_virtual/kernel ?= "linux-rockchip"
PREFERRED_PROVIDER_virtual/bootloader ?= "u-boot-rockchip"
# Default to the original 6.1 BSP kernel. Override from local.conf with e.g.
# PREFERRED_VERSION_linux-rockchip = "6.12.%" to build the 6.12 BSP kernel.
# We override here since default 6.1% pattern match 6.12 as well
PREFERRED_VERSION_linux-rockchip = "6.1"

# 6.12 BSP kernels keep Rockchip DTS files under arch/arm/boot/dts/rockchip.
MYIR_KERNEL_DT_DIR = "${@'rockchip/' if (bb.utils.vercmp_string('${PREFERRED_VERSION_linux-rockchip}', '6.10') > 0) else ''}"

# Rockchip U-Boot stuff
RK_UBOOT_SPL = "1"
RK_UBOOT_INI = "RKBOOT/RK3506MINIALL.ini"

MACHINE_EXTRA_RRECOMMENDS += "kernel-modules"
