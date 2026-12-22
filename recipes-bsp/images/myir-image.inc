SUMMARY = "MYIR MYD-YR3506 image"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COREBASE}/meta/COPYING.MIT;md5=3da9cfbcb788c80a0384361b4de20420"

inherit core-image

# WIC pulls the bootloader in for eMMC; NAND images have no WIC build, so make
# the dependency explicit to get loader.bin/uboot.img in the deploy directory.
DEPENDS += "virtual/bootloader"

IMAGE_FEATURES += "ssh-server-openssh"

IMAGE_INSTALL += " \
    iproute2 \
    can-utils \
    evtest \
    kmscube \
    libdrm-tests \
    util-linux \
    e2fsprogs-mke2fs \
    e2fsprogs-resize2fs \
    e2fsprogs-tune2fs \
    kernel-modules \
    u-boot-fw-utils \
"
