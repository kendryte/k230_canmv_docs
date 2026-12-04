# Firmware Upgrade (OTA) Example

## Introduction

This example demonstrates how to use the built-in `ota` module in CanMV MicroPython to query A/B slot status, verify and install signed `.kota` upgrade packages, perform streaming upgrades using `ota.Session`, and perform manual confirmation or rollback.

> The SDK and IDE resources also include directly runnable reference scripts in `33-OTA/` (source code located at `src/canmv/resources/examples/33-OTA/`, and on the board at `/sdcard/examples/33-OTA/`): `ota_info.py`, `ota_apply_file.py`, `ota_stream.py`.

---

## Example 1: Querying the Current OTA Slot Status

```python
import ota

info = ota.info()
print("Booted slot   :", info["booted_slot"])
print("Target slot   :", info["target_slot"])
print("Preferred slot:", info["preferred_slot"])
print("Confirmed     :", info["confirmed"])
print("Pending update:", info["pending_update"])
print("FS trial      :", info["fs_trial"], "trial_boot:", info["fs_trial_boot"], "revert:", info["fs_revert"])
print("ATAG valid    :", info["atag_valid"])
print("WDT0 armed    :", info["wdt0_armed"], "timeout:", info["wdt_timeout_sec"], "s")
print("Meta seq      :", info["meta_seq"], "min_rollback:", info["min_rollback_index"])

for idx, name in enumerate(("A", "B")):
    slot = info["slots"][idx]
    print(
        "Slot %s: state=%s ver=%d rb=%d tries=%d str='%s'"
        % (
            name,
            slot["state_str"],
            slot["fw_version"],
            slot["rollback_index"],
            slot["tries_left"],
            slot["fw_ver_str"],
        )
    )
```

---

## Example 2: Installing a Signed `.kota` Local Upgrade Package (with Progress Callback)

The following example first latches at runtime the ECDSA-P256 raw public key exported by `tools/gen_ota_pkg.py --export-pubkey-bin`, then installs the upgrade package with a progress callback and safely restarts:

```python
import errno
import ota

PUBKEY_PATH = "/sdcard/ota_ec.pub.bin"
PKG_PATH = "/sdcard/canmv_v2.kota"

# 1. Install the runtime public key (latched only once per boot; catch EBUSY if it is already built into or installed in the kernel)
try:
    ota.set_pubkey("ecdsa-p256", PUBKEY_PATH)
except OSError as e:
    if e.errno != errno.EBUSY:
        raise
    print("OTA public key already latched for this boot")

# 2. Define the progress callback (if an exception is raised here or Ctrl+C is pressed, the underlying session aborts safely automatically)
last_pct = -1

def on_progress(prog):
    global last_pct
    total = prog["total_size"]
    if total > 0:
        pct = (prog["bytes_received"] * 100) // total
        if pct >= last_pct + 20 or pct == 100:
            last_pct = pct
            print("stage=%d progress=%d%% (%d/%d B)" % (
                prog["stage"], pct, prog["bytes_received"], total
            ))

# 3. Write, verify, and commit to the inactive slot
res = ota.apply_file(
    PKG_PATH,
    chunk_size=65536,
    require_sig=True,
    allow_spl=False,
    callback=on_progress,
)
print("Committed:", res)
if res["fs_deferred"]:
    print("Filesystem overlay staged; it will be applied on the target slot's first boot.")

# 4. Flush storage and reboot into the new slot
ota.reboot()
```

> When the remaining filesystem space is insufficient to accommodate the `.ota/backup` backup, you can pass `fs_low_space=True` to `ota.apply_file(...)` or `ota.Session(...)` to temporarily store the data in memory and write it in place (trading off FS rollback and FS-only trial boot for minimum space usage).

---

## Example 3: Streaming Upgrade Using the `ota.Session` Context Manager

This is suitable for writing directly to Flash from a network socket (such as an HTTP download stream) or a chunked data source, avoiding the use of additional local storage space. Using the `with` statement ensures that the session is automatically aborted when an exception occurs, preventing the next open from returning `EBUSY`:

```python
import ota

PKG_PATH = "/sdcard/canmv_v2.kota"

with ota.Session(allow_spl=False, require_sig=False) as session:
    with open(PKG_PATH, "rb") as f:
        while True:
            chunk = f.read(65536)
            if not chunk:
                break
            session.write(chunk)

    prog = session.progress()
    print("Written %d bytes to slot %s" % (prog["bytes_received"], prog["target_slot"]))

    res = session.commit()
    print("Commit result:", res)

ota.reboot()
```

> To update SPL during this upgrade, pass `allow_spl=True` to `ota.Session(...)` or `ota.apply_file(...)`, and confirm the result in the returned `res["spl_written"]`.

---

## Example 4: Custom Health Checks, Manual Confirmation, and Rollback

When `CONFIG_OTA_AUTO_CONFIRM` is disabled in `make menuconfig`, you can perform custom self-tests at the top of `main.py` and manually choose to confirm or roll back:

```python
import ota

# If an incomplete KFS1 filesystem overlay exists, recover it idempotently first
ota.fs_recover()

info = ota.info()
if not info["confirmed"]:
    print("Running unconfirmed TRIAL boot on slot", info["booted_slot"])
    healthy = True  # Perform business self-tests such as camera, AI model, and Wi-Fi checks here
    if healthy:
        ota.confirm()
        print("Boot confirmed GOOD")
    else:
        print("Self-check failed, rolling back...")
        ota.rollback()
        ota.reboot()
```

---

## Further Reading

- [Firmware Upgrade (ota) API Reference](../../api/extmod/ota.md)
- [OTA Firmware Upgrade Guide](../../userguide/ota.md)
