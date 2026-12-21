# Flashing MYD-YR3506

## Host tools

Two tools are supported:

| Tool | Use | How to obtain |
|---|---|---|
| `upgrade_tool` | WIC write, partition writes, erase | built by BitBake: `bitbake rk-binary-native`, or set `UPGRADE_TOOL=/path/to/upgrade_tool` |
| `rkdeveloptool` | open-source fallback (loader download + raw/GPT writes) | `tools/setup-host.sh` builds it from `rockchip-linux/rkdeveloptool` |

RockUSB devices use vendor ID `2207`; `tools/setup-host.sh` installs a udev rule so flashing does not require root for the USB access itself (the scripts still use `sudo` for the tools).

Host packages and the Python version caveat are handled by `tools/setup-host.sh`. This host has Python 3.13, which is too new for Yocto Scarthgap's `ninja-native`; source the Yocto 5.0.x **buildtools** tarball before building.

## Enter RockUSB / maskrom mode

- **Maskrom (blank board):** hold `MASKROM`, press and briefly hold `RST`, release `RST`, then release `MASKROM`.
- **Loader mode:** hold `RECOVERY`, press and briefly hold `RST`, release `RST`, then release `RECOVERY`.

Check the connection with `sudo upgrade_tool ld` or `rkdeveloptool rid`.

## Using `tools/flash.sh`

After a build, deploy artifacts are in `build/tmp/deploy/images/<machine>/`.

```sh
# Show what the script will use
tools/flash.sh list myd-yr3506-emmc

# Flash eMMC: download loader, write whole WIC at LBA 0, reset
tools/flash.sh wic myd-yr3506-emmc

# Partition-by-partition, using the generated parameter table
tools/flash.sh partitions myd-yr3506-emmc

# Erase
tools/flash.sh erase myd-yr3506-emmc
```

`DEPLOY_DIR_IMAGE` and `MACHINE` can be exported instead of passing the machine argument. `UPGRADE_TOOL` and `RKDEVELOPTOOL` override tool discovery.

## Manual `upgrade_tool` equivalents

```sh
UP=/path/to/upgrade_tool
IMGDIR=build/tmp/deploy/images/myd-yr3506-emmc

sudo $UP db $IMGDIR/loader.bin                    # download loader
sudo $UP wl 0 $IMGDIR/myir-image-minimal-*.wic    # raw WIC at LBA 0
sudo $UP di -p $IMGDIR/parameter                  # parameter only
sudo $UP rd                                       # reset
```

## Manual `rkdeveloptool` equivalents

```sh
rkdeveloptool db build/tmp/deploy/images/myd-yr3506-emmc/loader.bin
rkdeveloptool wl 0 build/tmp/deploy/images/myd-yr3506-emmc/myir-image-minimal-*.wic
rkdeveloptool wlx rootfs build/tmp/deploy/images/myd-yr3506-emmc/rootfs.img
rkdeveloptool rd
```

For raw images, use `wl` as shown above.

## Images produced

| Machine | Rootfs | Flash artifacts |
|---|---|---|
| `myd-yr3506-emmc` | ext4 | `*.wic`, `parameter`, `loader.bin`, `uboot.img`, `boot.img`, `rootfs.img` (TEE is packed into the SPL/U-Boot images, so there is no separate `trust.img`) |
| `myd-yr3506-nand` | UBIFS/ubi | `rootfs.ubifs`, `rootfs.ubi`, `boot.img`, `loader.bin`; flash rootfs with `rkdeveloptool wlx rootfs` or U-Boot `tftpflash` |

Reference parameter tables copied from the vendor SDK are kept in
`yocto/meta-myir-rockchip/docs/` for comparison. The eMMC build generates its own
`parameter` from the WIC layout so the GPT and parameter table cannot drift.
The generated layout intentionally carries only `uboot`, `boot` and a growing
`rootfs`; the vendor `misc`, `trust`, `recovery`, `backup` and `amp` partitions
are not created by this minimal BSP. Add them to
`yocto/meta-myir-rockchip/wic/myd-yr3506-emmc.wks.in` if your product firmware needs
A/B recovery or AMP firmware slots.

## Other paths (informational)

The vendor SDK also documents SD-card upgrade (`SDDiskTool`), on-target
`updateEngine`, U-Boot DFU (`dfu-util`) and `tftpflash`, and production
programmer images (`rkbin/tools/programmer_image_tool`). These are not wired
into this BSP's `flash.sh` yet.
