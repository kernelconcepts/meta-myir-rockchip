#!/bin/bash
# Flash MYD-YR3506 images from a Yocto deploy directory.
#
# Usage:
#   tools/flash.sh wic [machine]           # upgrade_tool db loader.bin; wl 0 <image>.wic
#   tools/flash.sh partitions [machine]    # partition-by-partition (RK parameter)
#   tools/flash.sh erase [machine]         # erase flash via loader
#   tools/flash.sh list [machine]          # show selected artifacts

if [ "${BASH_SOURCE[0]-$0}" != "$0" ]; then
    echo "error: tools/flash.sh must be executed, not sourced" >&2
    return 1
fi

set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
MACHINE=${2:-${MACHINE:-myd-yr3506-emmc}}
DEPLOY=${DEPLOY_DIR_IMAGE:-$ROOT/build/tmp/deploy/images/$MACHINE}

SUDO=""
[ "$(id -u)" -eq 0 ] || SUDO="sudo"

UPGRADE_CFG_HOME=""
cleanup_upgrade_cfg() {
    [ -n "$UPGRADE_CFG_HOME" ] && rm -rf "$UPGRADE_CFG_HOME" 2>/dev/null || $SUDO rm -rf "$UPGRADE_CFG_HOME" 2>/dev/null || true
}
ensure_upgrade_tool_cfg() {
    [ -n "$UPGRADE_CFG_HOME" ] && return 0
    UPGRADE_CFG_HOME=$(mktemp -d "${TMPDIR:-/tmp}/upgrade_tool.XXXXXX")
    trap cleanup_upgrade_cfg EXIT
    mkdir -p "$UPGRADE_CFG_HOME/.config/upgrade_tool"
    cat > "$UPGRADE_CFG_HOME/.config/upgrade_tool/config.ini" <<'CFG'
firmware=
loader=
parameter=
misc=
boot=
kernel=
system=
recovery=
rockusb_id=
msc_id=
rb_check_off=true
CFG
}
run_upgrade_tool() {
    ensure_upgrade_tool_cfg
    $SUDO env HOME="$UPGRADE_CFG_HOME" "$UPGRADE_TOOL" "$@"
}

find_one() {
    local pattern=$1
    local f
    f=$(find "$DEPLOY" -maxdepth 1 -name "$pattern" \( -type f -o -type l \) 2>/dev/null | sort | tail -n 1 || true)
    printf '%s' "$f"
}

find_wic() {
    local f
    f=$(find "$DEPLOY" -maxdepth 1 -name '*.wic' ! -name '*.ufs.wic' \( -type f -o -type l \) 2>/dev/null | sort | tail -n 1 || true)
    printf '%s' "$f"
}

UPGRADE_TOOL=${UPGRADE_TOOL:-}
if [ -z "$UPGRADE_TOOL" ]; then
    # Prefer Linux_Upgrade_Tool (v2.x) when present; rkbin's older copy can fail on some SoCs.
    UPGRADE_TOOL=$(find "$ROOT/build/tmp/work" -type f -path '*/Linux_Upgrade_Tool/Linux_Upgrade_Tool/upgrade_tool' -perm -u+x 2>/dev/null | sort | tail -n 1 || true)
    [ -n "$UPGRADE_TOOL" ] || UPGRADE_TOOL=$(find "$ROOT/build/tmp/sysroots-components" -type f -name upgrade_tool -perm -u+x 2>/dev/null | head -n 1 || true)
    [ -n "$UPGRADE_TOOL" ] || UPGRADE_TOOL=$(command -v upgrade_tool || true)
fi

RKDEVELOPTOOL=${RKDEVELOPTOOL:-$(command -v rkdeveloptool || true)}

WIC_IMG=$(find_wic)
LOADER=$(find_one 'loader.bin*')
PARAMETER=$(find_one 'parameter')
UBOOT=$(find_one 'uboot.img*')
BOOT=$(find_one 'boot.img*')
TRUST=$(find_one 'trust.img*')
ROOTFS=$(find_one 'rootfs.img*')

die() { echo "error: $*" >&2; exit 1; }
need_upgrade_tool() { [ -n "$UPGRADE_TOOL" ] || die "upgrade_tool not found; run 'bitbake rk-binary-native' or set UPGRADE_TOOL"; }

case ${1:-help} in
    list)
        echo "Machine:        $MACHINE"
        echo "Deploy dir:     $DEPLOY"
        echo "upgrade_tool:   ${UPGRADE_TOOL:-<not found>}"
        echo "rkdeveloptool:  ${RKDEVELOPTOOL:-<not found>}"
        echo "wic:            ${WIC_IMG:-<not found>}"
        echo "loader.bin:     ${LOADER:-<not found>}"
        echo "parameter:      ${PARAMETER:-<not found>}"
        echo "uboot.img:      ${UBOOT:-<not found>}"
        echo "boot.img:       ${BOOT:-<not found>}"
        echo "trust.img:      ${TRUST:-<not found>}"
        echo "rootfs.img:     ${ROOTFS:-<not found>}"
        ;&
    help)
        echo
        echo "Put the board into RockUSB/maskrom mode first (hold MASKROM, reset, release)."
        echo "Commands: wic | partitions | erase | list | help"
        ;;
    wic)
        need_upgrade_tool
        [ -n "$WIC_IMG" ] || die "no *.wic in $DEPLOY"
        [ -n "$LOADER" ] || die "no loader.bin in $DEPLOY"
        run_upgrade_tool db "$LOADER"
        run_upgrade_tool wl 0 "$WIC_IMG"
        run_upgrade_tool rd
        ;;
    partitions)
        need_upgrade_tool
        [ -n "$PARAMETER" ] || die "no parameter file in $DEPLOY"
        [ -n "$LOADER" ] || die "no loader.bin in $DEPLOY"
        run_upgrade_tool db "$LOADER"
        run_upgrade_tool di -p "$PARAMETER"
        [ -z "$UBOOT" ]  || run_upgrade_tool di -u "$UBOOT"
        [ -z "$TRUST" ]  || run_upgrade_tool di -t "$TRUST"
        [ -z "$BOOT" ]   || run_upgrade_tool di -b "$BOOT"
        [ -z "$ROOTFS" ] || run_upgrade_tool di -r "$ROOTFS"
        run_upgrade_tool rd
        ;;
    erase)
        need_upgrade_tool
        [ -n "$LOADER" ] || die "no loader.bin in $DEPLOY"
        run_upgrade_tool ef "$LOADER"
        ;;
    *)
        die "unknown command: $1 (try '$0 help')"
        ;;
esac
