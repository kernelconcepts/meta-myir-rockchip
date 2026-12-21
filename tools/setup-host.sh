#!/bin/bash
# Host preparation for building and flashing the MYD-YR3506 BSP.
# Run as root (or with sudo). Safe to re-run.
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

if [ "$(id -u)" -ne 0 ]; then
    echo "Please run with sudo: sudo $0" >&2
    exit 1
fi

echo "Installing build host packages..."
apt-get update
apt-get install -y --no-install-recommends \
    git-core git-lfs repo gawk wget diffstat unzip texinfo gcc-multilib \
    build-essential chrpath socat cpio python3 python3-pip xz-utils zstd \
    libssl-dev libncurses5-dev libncursesw5-dev libreadline-dev \
    libusb-1.0-0-dev pkg-config libtool autoconf automake sgdisk

# Yocto Scarthgap does not support Python 3.13 as a build host (ninja-native
# still imports the removed 'pipes' module). If the interpreter is too new,
# point users at the Yocto buildtools tarball.
PYVER=$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])')
case "$PYVER" in
    3.8|3.9|3.10|3.11|3.12) echo "Host Python $PYVER is supported." ;;
    *) echo "WARNING: host Python $PYVER may break Scarthgap; source the Yocto buildtools environment (5.0.x) before building." ;;
esac

echo "Installing RockUSB udev rule (VID 2207)..."
cat > /etc/udev/rules.d/99-rockusb.rules <<'EOF'
SUBSYSTEM=="usb", ATTR{idVendor}=="2207", MODE="0666", GROUP="plugdev"
EOF
udevadm control --reload-rules || true

if ! command -v rkdeveloptool >/dev/null 2>&1; then
    echo "Building rkdeveloptool (open-source flashing fallback)..."
    SRC=/tmp/rkdeveloptool-src
    rm -rf "$SRC"
    git clone --depth 1 https://github.com/rockchip-linux/rkdeveloptool.git "$SRC"
    (cd "$SRC" && autoreconf -i && ./configure && make -j"$(nproc)" && make install)
    ldconfig || true
fi

echo
echo "Host setup complete. Next:"
echo "  cd $ROOT && repo sync"
echo "  . ./setup-environment"
echo "  MACHINE=myd-yr3506-emmc bitbake myir-image-minimal"
