# Firmware Upgrade（ota）API Reference

## Overview

The `ota` module provides CanMV MicroPython with a **K230 OTA v2** A/B firmware upgrade interface（underlying wrappers `libk230_ota` and `/dev/ota`），supporting：

- Querying A/B slots、version numbers、ATAG/`WDT0`、and metadata status
- One-click upgrading of local `.kota` files（compatible with legacy `.kdimg` files）and progress callbacks
- Streaming upgrade sessions `ota.Session` that support context managers（`with`）（usable for direct network streaming writes and custom chunking）
- Hardware PUFS signature verification（`ECDSA-P256`、`RSA-2048-PSS`、`SM2`）and anti-rollback protection
- Trial boot confirmation（`confirm`）、manual rollback（`rollback`）、`KFS1` filesystem incremental overlay recovery（`fs_recover`）、and safe reboot（`reboot`）
- Blocking storage/verification operations automatically release the GIL；progress callbacks support catching Python exceptions and `KeyboardInterrupt` to safely abort the session

> CanMV firmware enables `CONFIG_OTA_AUTO_CONFIRM=y` by default：during system startup，`k230_ota_fs_recover()` is automatically called once in the serial/IDE thread before `boot.py`；if the current boot is an A/B `TRIAL` or FS-only trial boot（`fs_trial_boot=True`），the trial boot is automatically confirmed after `boot.py` completes without errors（or if `boot.py` does not exist）。If `boot.py` raises an exception、fails to load、or is skipped or interrupted due to an IDE connection/Ctrl-C，the trial boot remains unconfirmed；an FS-only upgrade installed by `boot.py` during the current boot will only be confirmed during its own trial boot。If you need to perform your own business health checks before confirming in a script，you can disable `CONFIG_OTA_AUTO_CONFIRM` in `make menuconfig`。

Related source：`src/canmv/port/modules/modota.c`。

---

## Constants

### Upgrade Option Flags

| Constant | Description |
| --- | --- |
| `ota.FLAG_DISABLE_WDT` | Disable `WDT0` watchdog protection during trial boot |
| `ota.FLAG_ALLOW_SPL` | Allow writing the SPL components in the upgrade package（dual copies `spl_a`/`spl_b`） |
| `ota.FLAG_REQUIRE_SIG` | Require verification of the `.kota` signature |
| `ota.FLAG_ALLOW_PARTIAL` | Allow partial upgrade packages that do not contain `rtapp` |
| `ota.FLAG_FS_LOW_SPACE` | Temporarily store the `KFS1` overlay in memory（up to 32 MiB）and write it in place without retaining `.ota/backup`（no FS rollback and no FS-only trial boot） |

### Signature Algorithms

| Constant | String Alias | Public Key Format |
| --- | --- | --- |
| `ota.SIG_NONE` | `"none"` | None（cannot be used with `set_pubkey`） |
| `ota.SIG_ECDSA_P256` | `"ecdsa-p256"` | 64-byte raw public key（`x[32] \|\| y[32]`） |
| `ota.SIG_RSA2048_PSS` | `"rsa2048-pss"` | 260-byte raw public key（`n[256] \|\| e_le32`） |
| `ota.SIG_SM2` | `"sm2"` | 64-byte raw public key（`x[32] \|\| y[32]`） |

### Slot States

| Constant | Value | Description |
| --- | --- | --- |
| `ota.SLOT_EMPTY` | `0` | Empty slot（or reset to empty after an interrupted erase/write） |
| `ota.SLOT_TRIAL` | `1` | Trial boot state awaiting confirmation |
| `ota.SLOT_GOOD` | `2` | Confirmed as usable |
| `ota.SLOT_BAD` | `3` | Trial boot failed or was manually rolled back |

---

## Module Functions

### `ota.info()`

**Description**

Queries the current A/B slot status, boot information, watchdog status, and metadata information.

**Syntax**

```python
ota.info()
```

**Return Value**

Returns a `dict` containing the following fields:

| Key | Type | Description |
| --- | --- | --- |
| `"booted_slot"` | `str` | The slot that was actually booted (`"A"` or `"B"`) |
| `"target_slot"` | `str` | The inactive target slot to which the next upgrade will be written (`"B"` or `"A"`) |
| `"preferred_slot"` | `str` | The slot that the SPL will preferentially boot on the next power-on (`"A"` or `"B"`) |
| `"boot_reason"` | `int` | Boot reason: `0`=normal, `1`=trial boot, `2`=load failure fallback, `3`=fallback after trial boot attempts are exhausted, `4`=factory default |
| `"atag_valid"` | `bool` | Whether `booted_slot` was passed by the SPL via `ATAG_K230_OTA` |
| `"wdt0_armed"` | `bool` | Whether the trial-boot `WDT0` watchdog protection is active |
| `"wdt_timeout_sec"` | `int` | The `WDT0` timeout period (seconds) |
| `"min_rollback_index"` | `int` | The minimum anti-rollback version number permitted on the current device |
| `"meta_seq"` | `int` | The monotonically increasing ping-pong metadata sequence number |
| `"boot_medium"` | `int` | Boot medium: `0`=SPI NOR, `1`=SPI NAND, `2`=eMMC, `3`=SD card |
| `"legacy_spl"` | `bool` | Whether the current SPL is an older version predating OTA v2 |
| `"fs_trial"` | `bool` | Whether an FS-only trial boot has been armed in the metadata (pending reboot or in progress) |
| `"fs_revert"` | `bool` | Whether a pending FS-only fallback request exists (trial boot attempts exhausted or manual rollback) |
| `"fs_trial_boot"` | `bool` | Whether **this** boot is an unconfirmed FS-only trial boot |
| `"confirmed"` | `bool` | Whether the currently running slot is `GOOD` and `fs_trial_boot` is `False` |
| `"pending_update"` | `bool` | Whether a new A/B firmware image has been committed and is awaiting a reboot to take effect |
| `"slots"` | `tuple` | A tuple containing 2 `dict` objects, corresponding to slot A (index `0`) and slot B (index `1`), respectively |

`slots[i]` dictionary fields:

| Key | Type | Description |
| --- | --- | --- |
| `"state"` | `int` | Slot state value (`SLOT_EMPTY` / `SLOT_TRIAL` / `SLOT_GOOD` / `SLOT_BAD`) |
| `"state_str"` | `str` | Slot state string (`"EMPTY"` / `"TRIAL"` / `"GOOD"` / `"BAD"`) |
| `"fw_version"` | `int` | Numeric firmware version number |
| `"rollback_index"` | `int` | Anti-rollback index |
| `"tries_left"` | `int` | Number of remaining trial boot attempts |
| `"fw_ver_str"` | `str` | Firmware version string |
| `"manifest_sha256"` | `str` | The 64-digit hexadecimal SHA-256 of the 4096-byte header of the `.kota` package installed in that slot |

---

### `ota.confirm()`

**Description**

Confirms the currently booted slot in the A/B `TRIAL` state as `GOOD`, or confirms the FS-only trial boot on the current slot (if it is already `GOOD` and no trial boot exists, it returns idempotently without affecting a new A/B update pending a reboot). It increments `min_rollback_index`, stops the `WDT0` trial-boot watchdog, and cleans up the `KFS1` overlay backup for the current slot. When called, it first performs one `ota.fs_recover()`; if the FS overlay for the current slot has still not been completely installed, confirmation is rejected and `OSError(EIO, "FS_OVERLAY_DEFERRED (-18)")` is raised; if the current slot has already been rolled back, `OSError(EPERM, "NOT_CONFIRMED (-16)")` is raised.

**Syntax**

```python
ota.confirm()
```

**Return Value**

`None`. Raises `OSError` on failure.

---

### `ota.rollback()`

**Description**

Marks the current slot as `BAD`, switches the next boot target back to the peer slot in the `GOOD` state, and rolls back the `KFS1` filesystem overlay for the current slot (takes effect after reboot). If the current slot is in an FS-only trial boot on a `GOOD` slot, the files from that update are restored directly from `.ota/backup/` and the FS trial-boot flag is cleared, without switching A/B slots (this is also available when the peer slot is `EMPTY`).

**Syntax**

```python
ota.rollback()
```

**Return Value**

`None`. When performing an A/B rollback, raises `OSError(ENOENT, ...)` if the peer slot is not `GOOD`.

---

### `ota.reboot()`

**Description**

Synchronously flushes the OTA storage device and resets the SoC. Under normal circumstances, it does not return.

**Syntax**

```python
ota.reboot()
```

---

### `ota.fs_recover()`

**Description**

Based on the metadata for the current slot, applies a deferred A/B `KFS1` overlay when a new slot is booted for the first time, completes or rolls back interrupted overlay transactions under `/sdcard`, `/data`, and `/bin`, and cleans up completed FS-only logs. Internally, it serializes access across processes using `OTA_IOC_FS_LOCK` and is safely idempotent.

**Syntax**

```python
ota.fs_recover()
```

**Return Value**

`None`.

---

### `ota.set_pubkey(algo, key_or_path)`

**Description**

Installs the raw binary public key used for hardware PUFS signature verification (exported by `tools/gen_ota_pkg.py --export-pubkey-bin`). It can be latched only once per boot cycle and cannot be cleared or replaced; after installation, unsigned upgrade packages are unconditionally rejected.

**Syntax**

```python
ota.set_pubkey(algo, key_or_path)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `algo` | A signature algorithm constant (such as `ota.SIG_ECDSA_P256`) or string (`"ecdsa-p256"`, `"rsa2048-pss"`, `"sm2"`) |
| `key_or_path` | The path to the raw public key file (`str`), or a raw public key byte buffer (`bytes` / `bytearray`) |

**Exceptions**

- Raises `ValueError` when passed an unknown algorithm, `SIG_NONE`, or a `None` key.
- Raises `OSError(EBUSY, ...)` if the kernel has a built-in public key or `set_pubkey` has already been called during this boot cycle.

---

### `ota.apply_file(path, *, chunk_size=65536, require_sig=False, allow_spl=False, disable_wdt=False, allow_partial=False, fs_low_space=False, callback=None)`

**Description**

Provides a one-stop solution for installing `.kota` (or legacy `.kdimg`) upgrade packages from a local file, automatically performing chunked writing, read-back SHA-256 verification, signature verification, metadata commit, and `KFS1` filesystem overlay processing (A/B+FS packages are deferred until the target slot is booted for the first time; rollback-mode FS-only packages switch immediately and arm an FS trial boot; when `fs_low_space=True`, they are written in place with no backup).

**Syntax**

```python
res = ota.apply_file(
    path,
    *,
    chunk_size=65536,
    require_sig=False,
    allow_spl=False,
    disable_wdt=False,
    allow_partial=False,
    fs_low_space=False,
    callback=None,
)
```

**Parameters**

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `path` | `str` | Required | The path to the upgrade package file (such as `"/sdcard/update.kota"`) |
| `chunk_size` | `int` | `65536` | The number of bytes read per chunk; must be `> 0` (otherwise, raises `ValueError`) |
| `require_sig` | `bool` | `False` | Requires signature verification |
| `allow_spl` | `bool` | `False` | Allows updating the SPL (dual copies `spl_a`/`spl_b`) |
| `disable_wdt` | `bool` | `False` | Disables trial-boot `WDT0` protection |
| `allow_partial` | `bool` | `False` | Allows partial packages that do not contain `rtapp` |
| `fs_low_space` | `bool` | `False` | Temporarily stages the `KFS1` overlay in memory and writes it in place (does not retain `.ota/backup`, and provides no FS rollback or FS-only trial boot) |
| `callback` | `callable` or `None` | `None` | Progress callback function `cb(progress_dict)`; if an exception is raised in the callback or `KeyboardInterrupt` is received, the module automatically aborts the underlying session and re-raises the exception |

**Progress callback dictionary (`progress_dict`)**

| Key | Type | Description |
| --- | --- | --- |
| `"stage"` | `int` | The current stage (`0`=IDLE, `1`=HEADER, `2`=WRITING, `3`=VERIFYING, `4`=COMMITTING, `5`=DONE, `6`=FAILED) |
| `"last_error"` | `int` | The most recent error code |
| `"bytes_received"` | `int` | The total number of bytes received/written |
| `"total_size"` | `int` | The total size of the upgrade package in bytes |
| `"rtt_written"` / `"rtt_total"` | `int` | The number of `rtt` bytes written / the total number of bytes |
| `"rtapp_written"` / `"rtapp_total"` | `int` | The number of `rtapp` bytes written / the total number of bytes |
| `"target_slot"` | `str` | The target slot (`"A"` or `"B"`) |

**Return Value (commit result dictionary)**

| Key | Type | Description |
| --- | --- | --- |
| `"target_slot"` | `str` | The committed target slot (`"A"` or `"B"`) |
| `"new_fw_version"` | `int` | The new numeric firmware version after the commit |
| `"flags"` | `int` | The raw result flag bitmask (kernel flags plus `K230_OTA_RESULT_FLAG_FS_STAGED = 0x8`) |
| `"spl_written"` | `bool` | Whether the SPL was written during this operation |
| `"spl_skipped"` | `bool` | The SPL in the package differs from the installed version, but it was skipped because `allow_spl=True` was not specified |
| `"legacy_meta"` | `bool` | Whether it is running on a legacy SPL (without trial boot/automatic rollback) |
| `"fs_deferred"` | `bool` | Whether the A/B+FS rollback-mode overlay has been staged and will be applied when the target slot is booted for the first time |

---

## `ota.Session` Streaming Session Class

Designed for scenarios where data is downloaded from a network socket (HTTP/TCP) or a custom data source and written simultaneously. Using the `with` context manager is recommended: if `commit()` is not called when the code block is exited (including when an exception is raised mid-way), the session is automatically aborted and `/dev/ota` is released.

### Constructor

```python
s = ota.Session(
    flags=0,
    max_tries=0,
    wdt_timeout_sec=0,
    total_size=0,
    fw_ver_str=None,
    *,
    require_sig=False,
    allow_spl=False,
    disable_wdt=False,
    allow_partial=False,
    fs_low_space=False,
)
```

**Parameter Range Validation**

- `flags`: `0..0xFFFFFFFF` (can be combined bitwise using `ota.FLAG_*`, and is merged with the keyword boolean parameters).
- `max_tries`: `0..255` (`0` means the default of `3` attempts).
- `wdt_timeout_sec`: `0` (default `30 s`) or `10..65535`.
- `total_size`: must be `>= 0` (optional; use `0` if unknown).
- `fw_ver_str`: `str` or `None` (up to 31 bytes).
- `ValueError` is raised if any parameter is out of range.

### Methods

#### `session.write(data)`

Writes a chunk of `bytes`, `bytearray`, or `memoryview` data sequentially and returns the number of bytes written. If the write fails, the module automatically aborts and releases the underlying session (preventing subsequent session creation from failing with `EBUSY`), then raises `OSError`.

#### `session.progress()`

Returns a progress dictionary consistent with the `apply_file` callback.

#### `session.commit()`

Validates integrity, reads back and verifies the SHA-256, commits `ota_meta_v2`, and switches `KFS1` to overwrite the file. The underlying session is closed and released regardless of success or failure. On success, it returns a commit result dictionary consistent with `apply_file`.

#### `session.abort()`

Explicitly aborts an uncommitted session and releases resources; repeated calls are safe and idempotent.

---

## Error Codes and Exception Mapping

Except for parameter validation, which raises `ValueError` / `TypeError`, all underlying OTA errors are raised as `OSError(errno, "<ERR_NAME> (<code>)[: detail]")`. The error category can be determined via `e.errno`:

| `e.errno` | Corresponding OTA Error | Common Causes |
| --- | --- | --- |
| `errno.EINVAL` | `INVALID_ARG` / `BAD_MAGIC` / `BAD_CRC` / `BOARD_MISMATCH` | Corrupted package, board mismatch, or incompatible SPL media format |
| `errno.EBUSY` | `BUSY` | An active OTA session already exists, a pending FS overlay transaction exists (including an FS-only trial boot for the same mount point that has not yet ended), an FS rollback is pending, or the public key has already been latched |
| `errno.ENOSPC` | `NO_SPACE` | Insufficient capacity on the target partition, insufficient available space in the file system, or low-space mode exceeding the 32 MiB memory limit |
| `errno.EOPNOTSUPP` | `UNSUPPORTED` | The current boot medium is unsupported |
| `errno.EACCES` | `BAD_SIGNATURE` | Unsigned, public key mismatch, or PUFS signature verification failure |
| `errno.EPERM` | `ROLLBACK_DENY` / `NOT_CONFIRMED` | The upgrade package version triggers anti-rollback, or the current slot has not yet been confirmed / has been rolled back |
| `errno.ENOENT` | `NO_GOOD_PEER` | The peer slot is not `GOOD`, so rollback is impossible |
| `errno.EBADF` | `NOT_STARTED` | Continuing operations on a committed or aborted `Session` |
| `errno.ECANCELED` | `CANCELLED` | Progress callback interruption or `KeyboardInterrupt` |
| `errno.EIO` | `IO` / `TRUNCATED` / `SHA256` / `META_COMMIT` / `FS_DEFERRED` | Read/write failure, truncated package, read-back verification failure, or `confirm()` being rejected because the FS overlay for the current slot has not yet been fully installed |

---

## Further Reading

- [OTA Firmware Upgrade Guide](../../userguide/ota.md)
- [OTA Usage Examples](../../example/peripheral/ota.md)
