# OTA Firmware Upgrade Guide

## Overview and Architecture

CanMV K230 integrates the **K230 OTA v2** power-loss-safe A/B firmware upgrade system, supports four boot media types: **SD card**, **eMMC**, **SPI NOR**, and **SPI NAND**, and enables firmware and resource updates to be completed safely through the built-in `ota` module directly in MicroPython scripts.

Key features:

- **A/B dual-slot automatic rollback**: After the new firmware is written to the inactive slot, it enters the `TRIAL` (trial boot) state, working with the SPL retry counter (`3` by default) and the hardware watchdog `WDT0` for protection; if the new version crashes, hangs, or is not confirmed on time, the system automatically rolls back to the previous `GOOD` slot.
- **Power-loss-safe ping-pong metadata**: The `ota_meta` partition stores two erase-block-aligned 512 B copies of `ota_meta_v2` (monotonic 64-bit `seq` + IEEE CRC32); before the firmware is written, the target slot is marked as `EMPTY`, so a power failure at any point during the upgrade does not affect the currently running slot.
- **Power-loss-safe dual-copy SPL upgrade**: Uses the K230 BootROM primary/secondary SPL addresses (`spl_a` / `spl_b`), rewrites and reads back only copies whose checksum differs from that of the upgrade package, and prioritizes writing to the non-bootable copy (when both copies are valid, `spl_b` is written first, followed by `spl_a`); if `spl_a` is corrupted, BootROM automatically boots from `spl_b`, and the next upgrade with `allow_spl=True` automatically repairs both copies.
- **Signed multi-component upgrade package (`.kota` v2)**: Supports packaging the RT-Smart kernel (`rtt`), CanMV application (`rtapp`), SPL (`spl`), optional read-only CROMFS A/B `/bin` (SPI NOR/NAND), and `KFS1` filesystem incremental overlay packages (models, scripts, and configurations under `/sdcard`, `/data`, and `/bin`, with gzip compression and file deletion), and verifies `ECDSA-P256`, `RSA-2048-PSS`, or `SM2` signatures and anti-rollback indices using the K230 hardware PUFS.
- **FS-only trial boot and deferred A/B overlay**: In A/B+FS rollback mode, the overlay remains `STAGED` (`res["fs_deferred"] == True`) before reboot and takes effect only when the new slot boots for the first time; in FS-only rollback mode, upgrades (such as updating only `/sdcard/boot.py` or models without flashing firmware) arm an FS-only trial boot (`WDT0` + `fs_tries_left`), and if `boot.py` raises an exception or remains unconfirmed multiple times, SPL automatically triggers a rollback (`fs_revert`) and restores `.ota/backup/` before `boot.py` runs. When space is limited, `fs_low_space=True` can be enabled for in-place writing (without backup).

### Boot and Slot State Transitions

```{mermaid}
stateDiagram-v2
    [*] --> GOOD : Factory Slot A
    [*] --> EMPTY : Factory Slot B
    EMPTY --> TRIAL : ota.apply_file() / Session.commit()
    GOOD --> TRIAL : Overwritten as inactive slot & committed
    BAD --> TRIAL : Overwritten as inactive slot & committed
    TRIAL --> TRIAL : SPL trial boot (tries_left > 0 -> decrement & arm WDT0)
    TRIAL --> GOOD : CanMV auto-confirm / ota.confirm()
    TRIAL --> BAD : tries_left == 0 OR load error OR ota.rollback()
```

---

## Partition Layout (SD Card / eMMC)

Using a CanMV development board (such as `boards/k230_canmv_01studio/genimage-sdcard.cfg`) as an example, the core OTA partitions are as follows:

| Partition Name | Offset | Size | Description |
| --- | --- | --- | --- |
| `[TOC]` | `0xe0000` | `4 KiB` | Partition table shared by SPL and RT-Smart |
| `ota_meta` | `0xf0000` | `8 KiB` | Ping-pong metadata: `meta_0 @ 0xf0000` (4 KiB), `meta_1 @ 0xf1000` (4 KiB) |
| `spl_a` | `0x100000` | `512 KiB` | Primary SPL (BootROM slot 0) |
| `spl_b` | `0x180000` | `512 KiB` | Backup SPL (BootROM slot 1) |
| `rtt_a` | `10 MiB` | `20 MiB` | Slot A: OpenSBI + RT-Smart kernel |
| `rtapp_a` | `30 MiB` | `30 MiB` | Slot A: `rtapp.elf.gz` (CanMV runtime) |
| `rtt_b` | `60 MiB` | `20 MiB` | Slot B: OpenSBI + RT-Smart kernel |
| `rtapp_b` | `80 MiB` | `30 MiB` | Slot B: `rtapp.elf.gz` (CanMV runtime) |
| `bin` | `110 MiB` | `30 MiB` | `/bin` FAT16 |
| `app` | `140 MiB` | `500 MiB` | `/sdcard` FAT16 |
| `data` | `1024 MiB` | Remaining space | `/data` FAT32 (automatically created and extended on first boot) |

> Note: `genimage-sdcard.cfg` defines only up to the `app` partition (`140 MiB + 500 MiB = 640 MiB`); the `data` partition is created after the first boot by the automatic partition extension logic (`app_canmv/config.c`), which aligns it upward according to `CONFIG_RT_AUTO_RESIZE_PARTITION_ALIGN_SIZE` (default `0x40000000`, i.e., `1024 MiB`). Therefore, the `384 MiB` between `640–1024 MiB` is an intentionally reserved alignment gap.
>
> SPI NOR (32 MiB) and SPI NAND (128 MiB) are likewise configured with ping-pong partitions for `spl_a` (`0x0`)/`spl_b` (`0x80000`) and `ota_meta` (`0x100000`), as well as `rtt_a/b` and `rtapp_a/b`. The other two reserved addresses in the BootROM SPI lookup table, `{0x100000, 0x180000}`, store `ota_meta` / `rtt_a` and do not contain valid SPL firmware headers or hashes, so BootROM naturally skips them if verification of the first two SPLs fails. The SPI NAND `/bin` (`nand0`) and `/sdcard` (`nand1`) UFFS partitions are automatically mounted at boot.

---

## CanMV Automatic Boot Confirmation Mechanism

CanMV firmware automatically integrates with OTA v2 during the boot stage (`src/canmv/port/core/main.c`):

1. **Filesystem Overlay Recovery**: Before starting the serial port/IDE debugging thread and running `boot.py`, CanMV automatically executes `k230_ota_fs_recover()` once. On the first boot of a new slot, it applies a deferred A/B overlay, reverts a failed FS-only trial boot (`fs_revert`), or completes an interrupted `KFS1` incremental overlay transaction under `/sdcard`, `/data`, or `/bin`.
1. **Automatic Trial Boot Confirmation (`CONFIG_OTA_AUTO_CONFIRM=y`, enabled by default in CanMV)**: During an A/B `TRIAL` or FS-only trial boot (`fs_trial_boot=True`), after MicroPython startup completes and `boot.py` terminates normally (including `SystemExit(0)` or no `boot.py`), CanMV automatically calls `k230_ota_confirm_boot()` to mark the slot as `GOOD`, stop `WDT0`, and clean up the overlay backup. If `boot.py` raises an exception, exits with a nonzero status, fails to load, or is skipped or interrupted due to an IDE connection/Ctrl-C, the trial boot remains unconfirmed. An FS-only upgrade installed by `boot.py` during the current boot is automatically confirmed only during its own trial boot.
1. **Custom Business Self-Test Confirmation**: If confirmation of the new firmware is desired only after user-script self-tests for network connectivity, camera functionality, or model loading complete, disable `CONFIG_OTA_AUTO_CONFIRM` in `make menuconfig` and explicitly call `ota.confirm()` in `main.py` within `CONFIG_OTA_CONFIRM_TIMEOUT_SEC` (default `120 s`). If the self-test fails, call `ota.rollback()` followed by `ota.reboot()` to roll back immediately.

---

## Building, Packaging, and Signing `.kota` Upgrade Packages

### 1. Automatic Generation During Compilation

After performing a standard SDK build, the build system automatically generates an upgrade package for the corresponding board type:

```text
output/<defconfig>/<image_name>_ota.kota
```

The following options can be configured under `make menuconfig` → `OTA v2 (A/B update) Configuration`:

| Kconfig Option | Default | Description |
| --- | --- | --- |
| `CONFIG_OTA_CONFIRM_TIMEOUT_SEC` | `120` (`30..3600`) | Trial boot confirmation deadline (seconds) |
| `CONFIG_OTA_AUTO_CONFIRM` | `y` (CanMV default) | Automatically confirm A/B and FS-only trial boots after `boot.py` terminates normally |
| `CONFIG_OTA_FS_RECOVER_CMD` | CanMV default `""` | Boot recovery command for RT-Smart-only images (CanMV directly calls `k230_ota_fs_recover()` from the runtime) |
| `CONFIG_OTA_REQUIRE_SIGNATURE` | `n` | Reject unsigned `.kota` upgrade packages |
| `CONFIG_OTA_PUBKEY_FILE` | `""` | Path to the raw binary public key embedded in the kernel at build time |
| `CONFIG_OTA_PUBKEY_ALGO_*` | `ECDSA_P256` | Public key/signature algorithm (`ECDSA_P256` / `RSA2048_PSS` / `SM2`) |
| `CONFIG_OTA_PKG_INCLUDE_SPL` | `n` | Whether to include SPL in the `.kota` package |
| `CONFIG_OTA_PKG_ROLLBACK_INDEX` | `0` | Rollback prevention version number (packages with lower indices are rejected after confirmation) |
| `CONFIG_OTA_PKG_SIGN_KEY` | `""` | Path to the PEM private key used for package signing |

Production OTA releases must configure `CONFIG_OTA_PKG_SIGN_KEY`, a matching `CONFIG_OTA_PUBKEY_FILE`
and `CONFIG_OTA_PUBKEY_ALGO_*`, and it is recommended to explicitly set `CONFIG_OTA_REQUIRE_SIGNATURE=y`.
The default configuration generates an **unsigned** `.kota` for development. The private key should be stored outside the SDK workspace (injected from a secret by CI);
the build script issues a warning if the private key path resolves inside the workspace. The public key must be raw bytes: ECDSA-P256/SM2
uses 64-byte `x||y`, while RSA-2048 uses 260-byte `n||e_le32`. The tag release workflow uploads `.img.gz` images, not `.kota`;
the signature policy should be confirmed separately before distributing OTA packages.

### 2. Manual Packaging and Signature Verification Using `tools/gen_ota_pkg.py`

```shell
# 1. Generate an ECDSA-P256 signing private key outside the SDK workspace (or use RSA-2048)
umask 077
mkdir -p "$HOME/ota-keys"
openssl ecparam -name prime256v1 -genkey -noout -out "$HOME/ota-keys/ota_ec.pem"

# 2. Package the firmware + script/model overlay directories, and export the raw PUFS public key
python3 tools/gen_ota_pkg.py \
  --output canmv_v2.kota \
  --chip k230 \
  --board k230_canmv_01studio \
  --fw-version 2026120101 \
  --fw-ver-str v2.1.0 \
  --rollback-index 1 \
  --rtt output/k230_canmv_01studio_defconfig/images/opensbi/opensbi_rtt_system.bin \
  --rtapp output/k230_canmv_01studio_defconfig/images/rtapp/rtapp.elf.gz \
  --fs-overlay /sdcard/app_assets=./my_assets \
  --sign-algo ecdsa-p256 \
  --key "$HOME/ota-keys/ota_ec.pem" \
  --export-pubkey-bin ota_ec.pub.bin

# 3. Verify the package structure, component SHA-256 values, and signature
python3 tools/gen_ota_pkg.py --inspect canmv_v2.kota --pubkey ota_ec.pub.bin
```

> If SPL also needs to be updated, append `--spl output/<defconfig>/images/fn_u-boot-spl.bin` (`swap_fn_u-boot-spl.bin` is used for SPI NOR/NAND), and pass `allow_spl=True` during the device-side upgrade. Optional overlay parameters include `--fs-delete /sdcard/app_assets:old.txt` (delete files during the upgrade) and `--fs-compress` (enable gzip compression for compressible files). Chinese national cryptographic standard `--sign-algo sm2` signatures are also supported.

SM2 packaging and device-side signature verification consistently use the fixed 16-byte user ID `1234567812345678`;
external SM2 signing tools must use the same ID. `ota_client.elf fetch` does not verify the SHA-256 or size of the entire package from the manifest;
in particular, for plaintext HTTP downloads, the verification public key and mandatory signatures should be configured on the device.

---

## Security and Power-Failure Recovery Guarantees

1. **One-time public key latching**: Compile the public key into the kernel via `CONFIG_OTA_PUBKEY_FILE`, or call `ota.set_pubkey()` once at boot to latch the public key. After latching, it cannot be modified or cleared during that boot, and unsigned upgrade packages are unconditionally rejected.
1. **Lossless recovery after power failure**: If power is lost while writing the upgrade to Flash, the target slot is pre-marked as `EMPTY`, so after power is restored, the SPL cleanly boots the original `GOOD` slot; the ping-pong writing of `ota_meta` also ensures that metadata is never lost due to a power failure at any point. During the cleanup stage, `.ota/journal` is first overwritten with `files=0` before the backups are deleted, and a power failure midway through will automatically complete the cleanup on the next boot.
1. **Unconfirmed and backup protection**: When another upgrade is initiated while an A/B `TRIAL` or FS-only trial boot (`fs_trial_boot=True`) remains unconfirmed, `OSError(EPERM, "NOT_CONFIRMED (-16)...")` is raised. During an armed but not yet rebooted FS-only trial boot, a new overlay package targeting the **same mounted root** returns `OSError(EBUSY, "BUSY (-2)...")`, preventing an unverified new package from discarding the existing `.ota/backup/` (confirm or reboot to settle it before upgrading).

---

## Troubleshooting

1. **`ota.apply_file()` raises `OSError(EACCES, "BAD_SIGNATURE (-6)")`**: Check whether a public key has been installed via `CONFIG_OTA_PUBKEY_FILE` or `ota.set_pubkey()` but an unsigned package was provided, or whether the public and private keys do not match.
1. **Raises `OSError(EINVAL, "BOARD_MISMATCH (-7)")`**: Check whether the `--chip` / `--board` used during packaging matches the current development board's `CONFIG_BOARD`.
1. **Raises `OSError(EPERM, "ROLLBACK_DENIED (-8)")`**: The upgrade package's `--rollback-index` is lower than the device's current `ota.info()["min_rollback_index"]`.
1. **Raises `OSError(EBUSY, "BUSY (-2)")`**: There is an active OTA session, the public key has already been latched, or an unconfirmed FS-only trial boot remains on the same mounted root (call `ota.confirm()` or reboot to settle it first).
1. **Raises `OSError(ENOSPC, "NO_SPACE (-9)")`**: The target partition does not have enough capacity, or the file system does not have enough available space for the staging file and backups; enable `--fs-compress` when packaging, or pass `fs_low_space=True` during installation.
1. **The SPL is not updated after the upgrade and a skip warning is output**: If the package contains an SPL different from the current one, `allow_spl=True` must be explicitly passed for it to be written.
1. **Serial debugging**: The RT-Smart serial MSH provides `ota_info` (`MSH_CMD_OTA_INFO`) by default to assist with troubleshooting; `ota_confirm` (`MSH_CMD_OTA_CONFIRM`) and `ota_rollback` (`MSH_CMD_OTA_ROLLBACK`) are disabled by default. To use them via the serial port, enable them under `make rtsmart-menuconfig → K230 MSH commands → OTA and developer tests` (you can also directly call `ota.confirm()` / `ota.rollback()` in MicroPython).

---

## Further Reading

- [Firmware Upgrade (OTA) API Reference](../api/extmod/ota.md)
- [OTA Usage Example](../example/peripheral/ota.md)
