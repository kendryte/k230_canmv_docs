# 固件升级（OTA）示例

## 简介

本示例演示如何在 CanMV MicroPython 中使用内置 `ota` 模块查询 A/B 槽位状态、校验并安装签名的 `.kota` 升级包、使用 `ota.Session` 进行流式升级，以及执行手动确认或回滚。

> SDK 与 IDE 资源中也内置了可直接运行的参考脚本 `33-OTA/`（源码位于 `src/canmv/resources/examples/33-OTA/`，板端位于 `/sdcard/examples/33-OTA/`）：`ota_info.py`、`ota_apply_file.py`、`ota_stream.py`。

---

## 示例一：查询当前 OTA 槽位状态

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

## 示例二：安装签名 `.kota` 本地升级包（带进度回调）

以下示例先在运行时锁存由 `tools/gen_ota_pkg.py --export-pubkey-bin` 导出的 ECDSA-P256 原始公钥，然后带进度回调安装升级包并安全重启：

```python
import errno
import ota

PUBKEY_PATH = "/sdcard/ota_ec.pub.bin"
PKG_PATH = "/sdcard/canmv_v2.kota"

# 1. 安装运行时公钥（单次启动仅锁存一次；若内核已内置或已安装则捕获 EBUSY）
try:
    ota.set_pubkey("ecdsa-p256", PUBKEY_PATH)
except OSError as e:
    if e.errno != errno.EBUSY:
        raise
    print("OTA public key already latched for this boot")

# 2. 定义进度回调（若在此处抛出异常或按 Ctrl+C，底层会话会自动安全中止）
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

# 3. 写入、校验并提交到非活动槽位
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

# 4. 刷新存储并重启进入新槽位
ota.reboot()
```

> 当文件系统剩余空间紧张、无法容纳 `.ota/backup` 备份时，可向 `ota.apply_file(...)` 或 `ota.Session(...)` 传入 `fs_low_space=True`，在内存中暂存并就地写入（以放弃 FS 回滚和 FS-only 试启动换取最小空间占用）。

---

## 示例三：使用 `ota.Session` 上下文管理器流式升级

适用于从网络套接字（如 HTTP 下载流）或分块数据源直接写入 Flash，避免占用额外本地存储空间。使用 `with` 语句可确保发生异常时自动中止会话、不会导致下次打开报 `EBUSY`：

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

> 如需在本次升级中同时更新 SPL，将 `allow_spl=True` 传入 `ota.Session(...)` 或 `ota.apply_file(...)`，并在返回的 `res["spl_written"]` 中确认结果。

---

## 示例四：自定义健康检查、手动确认与回滚

当在 `make menuconfig` 中关闭了 `CONFIG_OTA_AUTO_CONFIRM` 时，可在 `main.py` 顶部执行自定义自检并手动决定确认或回滚：

```python
import ota

# 若存在未完成的 KFS1 文件系统覆盖，先幂等恢复
ota.fs_recover()

info = ota.info()
if not info["confirmed"]:
    print("Running unconfirmed TRIAL boot on slot", info["booted_slot"])
    healthy = True  # 在此处执行摄像头、AI 模型、Wi-Fi 等业务自检
    if healthy:
        ota.confirm()
        print("Boot confirmed GOOD")
    else:
        print("Self-check failed, rolling back...")
        ota.rollback()
        ota.reboot()
```

---

## 延伸阅读

- [固件升级（ota）API 参考](../../api/extmod/ota.md)
- [OTA 固件升级指南](../../userguide/ota.md)
