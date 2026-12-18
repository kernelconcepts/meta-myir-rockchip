FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

SRC_URI:append:myd-yr3506-emmc = " file://fw_env.config.myd-yr3506-emmc"
SRC_URI:append:myd-yr3506-nand = " file://fw_env.config.myd-yr3506-nand"

do_install:append:myd-yr3506-emmc() {
    install -d ${D}${sysconfdir}
    install -m 0644 ${WORKDIR}/fw_env.config.myd-yr3506-emmc ${D}${sysconfdir}/fw_env.config
}

do_install:append:myd-yr3506-nand() {
    install -d ${D}${sysconfdir}
    install -m 0644 ${WORKDIR}/fw_env.config.myd-yr3506-nand ${D}${sysconfdir}/fw_env.config
}
