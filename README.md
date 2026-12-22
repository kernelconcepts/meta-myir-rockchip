# Myir MYD-YR35xx Yocto BSP

Minimalistic community Yocto Scarthgap BSP for Myir MYD-YR35xx.

## Supported Hardware

| MACHINE | Storage | Rootfs | Flash artifact |
|---|---|---|---|
| `myd-yr3506-emmc` | eMMC | ext4 | `*.wic` |
| `myd-yr3506-nand` | NAND | UBIFS/UBI | `*.ubi` / `*.ubifs` |
| `myd-yr3568-emmc` | eMMC | ext4 | `*.wic` |

Additional boards might be supported in future.

## Host setup
The setup script checks and installs all required packages, tools and udev support. Its meant to be used on dpkg-based systems suich as Debian, Devuan or Ubuntu. It needs to run with root privileges.

```sh
tools/setup-host.sh
```


## Initialise BSP
The Yocto metadata is managed by repo:
```sh
repo init -u  https://github.com/kernelconcepts/meta-myir-rockchip
repo sync
```

This gets all upstream layers as well as our BSP layer which gets placed in `yocto/meta-myir-rockchip`.

## Build

```sh
. ./setup-environment [builddir]        # default: build
```
The machine defaults to `myd-yr3506-emmc` but its possible to override it on the command line:
```
bitbake myir-image-minimal
MACHINE=myd-yr3506-emmc bitbake myir-image-desktop   # needs: DISTRO_FEATURES += "wayland opengl"
MACHINE=myd-yr3506-nand  bitbake myir-image-minimal
```

- Source (!) the environment script `setup-environment`.  It accepts a build dir arg and creates/initializes it if missing.
- Deploy dir: `build/tmp/deploy/images/<machine>/`.

## Flash using Rockchip tools

Board must be in maskrom mode (use `sudo upgrade_tool ld` or `rkdeveloptool ld` to check).

| Mode | How |
|---|---|
| Maskrom | hold `MASKROM`, press/release `RESET`, release `MASKROM` |
| Loader | hold `RECOVERY`, press/release `RESET`, release `RECOVERY` |

Tools:
- `upgrade_tool` (official Rockchip tool); built by `bitbake rk-binary-native` or set `UPGRADE_TOOL=/path/to/upgrade_tool`.
- `rkdeveloptool` — open-source fallback; installed via `tools/setup-host.sh`.
- `tools/flash.sh` makes use of the `upgrade_tool` if available.

The utility scripts such as `flash.sh` are located within yocto/meta-myir-rockchip/tools which gets added to the search path 
by `setup-environment`.


**eMMC:**

```sh
flash.sh wic myd-yr3506-emmc
```

Downloads `loader.bin` and writes the full `*.wic` at LBA 0 and resets the device.

Other commands:

```sh
flash.sh list myd-yr3506-emmc
flash.sh partitions myd-yr3506-emmc
flash.sh erase myd-yr3506-emmc
```

You can use `rkdeveloptool` for flashing manually as well:

```sh
rkdeveloptool db loader.bin
rkdeveloptool wl 0 myir-image-minimal-*.wic
rkdeveloptool rd
```

Some details: `tools/README-flashing.md`.

## Serial console

- U-Boot/kernel console: UART0, `115200n8`.
- Kernel console: `ttyFIQ0` (FIQ debugger).

## Layout

```
default.xml                         repo manifest (upstream layer references and BSP layout)
setup-environment                   source to init/enter a build dir
tools/                              flash/setup-host scripts + flashing docs
yocto/meta-myir-rockchip/           MYIR board layer (machine/DTS/defconfig/images/WIC layout)
yocto/poky/                         Poky repo
yocto/meta-openembedded/            OE layers repo
yocto/meta-rockchip/                Rockchip layer
build*/ downloads/ sstate-cache/    local state and working directories
```

## Update / customize

- Upstream layers: `repo sync`
- Kernel/U-Boot/rkbin: bump `SRCREV` in `yocto/meta-myir-rockchip/recipes-{kernel,bsp}/*/*.bbappend`.
- Board files/defconfigs/fragments: `yocto/meta-myir-rockchip/recipes-*/files/`.
- U-Boot env config: `yocto/meta-myir-rockchip/recipes-bsp/u-boot/files/myd-*.config` and `libubootenv/fw_env.config.*`.

Currently the kernel defaults to 6.1.x as in the original Myir BSP. You can use experimental 6.12.x by setting a preference in local.conf:
```
PREFERRED_VERSION_linux-rockchip:${MACHINE} = "6.12%"
```


## Notes

- AMP/`amp.img` not wired up.
- Public `rkbin` blobs are newer than vendor SDK; validate on hardware.
- NAND flash support needs testing
- Kernel 6.12.x support is still experimental
