# Copyright (c) 2026
# Released under the MIT license (see COPYING.MIT for the terms)

# Common settings for MYD-LR3568X (RK3568).
require conf/machine/include/rk356x.inc

# Machine family override: shared board files live in files/myd-lr3568x/
# and are found by FILESPATH alongside files/${MACHINE}/.
MACHINEOVERRIDES =. "myd-lr3568x:"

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
# Default to the original 6.1 BSP kernel.
PREFERRED_VERSION_linux-rockchip = "6.1"

MYIR_KERNEL_DT_DIR = "${@'rockchip/' if (bb.utils.vercmp_string('${PREFERRED_VERSION_linux-rockchip}', '6.10') > 0) else ''}"

MACHINE_EXTRA_RRECOMMENDS += "kernel-modules"

# WiFi/BT module (AP5256/AP6255 class, BCM43455). Firmware package names follow
# meta-rockchip naming (ap6255). Adjust if the fitted module differs.
RK_WIFIBT_RRECOMMENDS ?= " \
	rkwifibt-firmware-ap6255-wifi \
	rkwifibt-firmware-ap6255-bt \
	brcm-tools \
"
