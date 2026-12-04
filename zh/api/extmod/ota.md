# 固件升级（ota）API 参考

## 概述

`ota` 模块为 CanMV MicroPython 提供 **K230 OTA v2** A/B 固件升级接口（底层封装 `libk230_ota` 与 `/dev/ota`），支持：

- 查询 A/B 槽位、版本号、ATAG/`WDT0` 与元数据状态
- 本地 `.kota`（兼容旧版 `.kdimg`）文件一键升级及进度回调
- 支持上下文管理器（`with`）的流式升级会话 `ota.Session`（可用于网络流式直写、自定义分块）
- 硬件 PUFS 签名验证（`ECDSA-P256`、`RSA-2048-PSS`、`SM2`）与防回滚
- 试启动确认（`confirm`）、手动回滚（`rollback`）、`KFS1` 文件系统增量覆盖恢复（`fs_recover`）与安全重启（`reboot`）
- 阻塞式存储/校验操作自动释放 GIL，进度回调支持捕获 Python 异常及 `KeyboardInterrupt` 并安全中止会话

> CanMV 固件默认开启 `CONFIG_OTA_AUTO_CONFIRM=y`：系统启动时会先在串口/IDE 线程启动与 `boot.py` 之前自动调用一次 `k230_ota_fs_recover()`；若本次启动为 A/B `TRIAL` 或 FS-only 试启动（`fs_trial_boot=True`），待 `boot.py` 无异常结束后（或不存在 `boot.py` 时）自动确认试启动。若 `boot.py` 抛出异常、加载失败或因 IDE 连接/Ctrl-C 被跳过或中断，试启动保持未确认状态；由 `boot.py` 在本次启动中安装的 FS-only 升级需等到其自身的试启动才会被确认。如需在脚本中自行执行业务健康检查后再确认，可在 `make menuconfig` 中关闭 `CONFIG_OTA_AUTO_CONFIRM`。

相关源码：`src/canmv/port/modules/modota.c`。

---

## 常量

### 升级选项标志

| 常量 | 说明 |
| --- | --- |
| `ota.FLAG_DISABLE_WDT` | 试启动时禁用 `WDT0` 看门狗保护 |
| `ota.FLAG_ALLOW_SPL` | 允许写入升级包中的 SPL 组件（双副本 `spl_a`/`spl_b`） |
| `ota.FLAG_REQUIRE_SIG` | 强制要求验证 `.kota` 签名 |
| `ota.FLAG_ALLOW_PARTIAL` | 允许不含 `rtapp` 的部分升级包 |
| `ota.FLAG_FS_LOW_SPACE` | 在内存中暂存 `KFS1` 覆盖（上限 32 MiB）并就地写入、不保留 `.ota/backup`（无 FS 回滚和 FS-only 试启动） |

### 签名算法

| 常量 | 字符串别名 | 公钥格式 |
| --- | --- | --- |
| `ota.SIG_NONE` | `"none"` | 无（不可用于 `set_pubkey`） |
| `ota.SIG_ECDSA_P256` | `"ecdsa-p256"` | 64 字节原始公钥（`x[32] \|\| y[32]`） |
| `ota.SIG_RSA2048_PSS` | `"rsa2048-pss"` | 260 字节原始公钥（`n[256] \|\| e_le32`） |
| `ota.SIG_SM2` | `"sm2"` | 64 字节原始公钥（`x[32] \|\| y[32]`） |

### 槽位状态

| 常量 | 数值 | 说明 |
| --- | --- | --- |
| `ota.SLOT_EMPTY` | `0` | 空槽位（或擦写中断后被预置为空） |
| `ota.SLOT_TRIAL` | `1` | 待确认的试启动状态 |
| `ota.SLOT_GOOD` | `2` | 已确认可用 |
| `ota.SLOT_BAD` | `3` | 试启动失败或已手动回滚 |

---

## 模块函数

### `ota.info()`

**描述**

查询当前 A/B 槽位状态、启动信息、看门狗状态和元数据信息。

**语法**

```python
ota.info()
```

**返回值**

返回 `dict`，包含以下字段：

| 键名 | 类型 | 说明 |
| --- | --- | --- |
| `"booted_slot"` | `str` | 当前实际启动的槽位（`"A"` 或 `"B"`） |
| `"target_slot"` | `str` | 下次升级将写入的非活动目标槽位（`"B"` 或 `"A"`） |
| `"preferred_slot"` | `str` | 下次上电 SPL 优先启动的槽位（`"A"` 或 `"B"`） |
| `"boot_reason"` | `int` | 启动原因：`0`=正常、`1`=试启动、`2`=加载失败回退、`3`=试启动次数耗尽回退、`4`=出厂默认 |
| `"atag_valid"` | `bool` | `booted_slot` 是否由 SPL 通过 `ATAG_K230_OTA` 传递 |
| `"wdt0_armed"` | `bool` | 试启动 `WDT0` 看门狗保护是否处于激活状态 |
| `"wdt_timeout_sec"` | `int` | `WDT0` 超时时间（秒） |
| `"min_rollback_index"` | `int` | 当前设备允许安装的最低防回滚版本号 |
| `"meta_seq"` | `int` | 乒乓元数据单调递增序列号 |
| `"boot_medium"` | `int` | 启动介质：`0`=SPI NOR、`1`=SPI NAND、`2`=eMMC、`3`=SD 卡 |
| `"legacy_spl"` | `bool` | 当前 SPL 是否为 OTA v2 之前的旧版本 |
| `"fs_trial"` | `bool` | 元数据中是否已布防 FS-only 试启动（待重启或运行中） |
| `"fs_revert"` | `bool` | 是否存在待执行的 FS-only 回退请求（试启动耗尽或手动回滚） |
| `"fs_trial_boot"` | `bool` | **本次**启动是否为尚未确认的 FS-only 试启动 |
| `"confirmed"` | `bool` | 当前运行槽位是否为 `GOOD` 且 `fs_trial_boot` 为 `False` |
| `"pending_update"` | `bool` | 是否已提交新的 A/B 固件且等待重启生效 |
| `"slots"` | `tuple` | 包含 2 个 `dict` 的元组，依次对应槽位 A（索引 `0`）和槽位 B（索引 `1`） |

`slots[i]` 字典字段：

| 键名 | 类型 | 说明 |
| --- | --- | --- |
| `"state"` | `int` | 槽位状态值（`SLOT_EMPTY` / `SLOT_TRIAL` / `SLOT_GOOD` / `SLOT_BAD`） |
| `"state_str"` | `str` | 槽位状态字符串（`"EMPTY"` / `"TRIAL"` / `"GOOD"` / `"BAD"`） |
| `"fw_version"` | `int` | 数值固件版本号 |
| `"rollback_index"` | `int` | 防回滚索引 |
| `"tries_left"` | `int` | 剩余试启动尝试次数 |
| `"fw_ver_str"` | `str` | 固件版本字符串 |
| `"manifest_sha256"` | `str` | 该槽位已安装 `.kota` 4096 B 头部的 64 位十六进制 SHA-256 |

---

### `ota.confirm()`

**描述**

将当前处于 A/B `TRIAL` 状态的启动槽位确认为 `GOOD`，或确认当前槽位上的 FS-only 试启动（若已是 `GOOD` 且无试启动则幂等返回，不影响待重启的新 A/B 更新），提升 `min_rollback_index`，停止 `WDT0` 试启动守护并清理当前槽位的 `KFS1` 覆盖备份。调用时会先执行一次 `ota.fs_recover()`；若当前槽位的 FS 覆盖仍未完整安装，则拒绝确认并抛出 `OSError(EIO, "FS_OVERLAY_DEFERRED (-18)")`；若当前槽位已被回滚，则抛出 `OSError(EPERM, "NOT_CONFIRMED (-16)")`。

**语法**

```python
ota.confirm()
```

**返回值**

`None`。失败时抛出 `OSError`。

---

### `ota.rollback()`

**描述**

将当前槽位标记为 `BAD`，把下次启动目标切换回处于 `GOOD` 状态的对端槽位，并回退当前槽位的 `KFS1` 文件系统覆盖（重启后生效）。若当前在 `GOOD` 槽位上处于 FS-only 试启动，则直接从 `.ota/backup/` 还原该次更新的文件并清除 FS 试启动标记，不切换 A/B 槽位（对端槽位为 `EMPTY` 时同样可用）。

**语法**

```python
ota.rollback()
```

**返回值**

`None`。执行 A/B 回滚时若对端槽位不是 `GOOD`，抛出 `OSError(ENOENT, ...)`。

---

### `ota.reboot()`

**描述**

同步刷新 OTA 存储设备并复位 SoC。正常情况下不会返回。

**语法**

```python
ota.reboot()
```

---

### `ota.fs_recover()`

**描述**

根据当前槽位元数据，在新槽位首次启动时应用延迟的 A/B `KFS1` 覆盖，完成或回退 `/sdcard`、`/data`、`/bin` 下中断的覆盖事务，并清理已结束的 FS-only 日志。内部通过 `OTA_IOC_FS_LOCK` 跨进程串行化，安全幂等。

**语法**

```python
ota.fs_recover()
```

**返回值**

`None`。

---

### `ota.set_pubkey(algo, key_or_path)`

**描述**

安装用于硬件 PUFS 验签的原始二进制公钥（由 `tools/gen_ota_pkg.py --export-pubkey-bin` 导出）。每次启动周期仅可锁存一次，不可清除或替换；安装后未签名升级包会被无条件拒绝。

**语法**

```python
ota.set_pubkey(algo, key_or_path)
```

**参数**

| 参数 | 说明 |
| --- | --- |
| `algo` | 签名算法常量（如 `ota.SIG_ECDSA_P256`）或字符串（`"ecdsa-p256"`、`"rsa2048-pss"`、`"sm2"`） |
| `key_or_path` | 原始公钥文件路径（`str`），或原始公钥字节缓冲（`bytes` / `bytearray`） |

**异常**

- 传入未知算法、`SIG_NONE` 或 `None` 密钥时抛出 `ValueError`。
- 若内核已编译期内置公钥或本轮启动已调用过 `set_pubkey`，抛出 `OSError(EBUSY, ...)`。

---

### `ota.apply_file(path, *, chunk_size=65536, require_sig=False, allow_spl=False, disable_wdt=False, allow_partial=False, fs_low_space=False, callback=None)`

**描述**

一站式从本地文件安装 `.kota`（或旧版 `.kdimg`）升级包，自动完成分块写入、回读 SHA-256 校验、验签、元数据提交与 `KFS1` 文件系统覆盖处理（A/B+FS 包延迟到目标槽位首次启动时切换；回滚模式 FS-only 包立即切换并布防 FS 试启动；开启 `fs_low_space=True` 时就地写入且无备份）。

**语法**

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

**参数**

| 参数 | 类型 | 默认值 | 说明 |
| --- | --- | --- | --- |
| `path` | `str` | 必填 | 升级包文件路径（如 `"/sdcard/update.kota"`） |
| `chunk_size` | `int` | `65536` | 每次读取分块字节数，必须 `> 0`（否则抛出 `ValueError`） |
| `require_sig` | `bool` | `False` | 强制要求签名验证 |
| `allow_spl` | `bool` | `False` | 允许更新 SPL（双副本 `spl_a`/`spl_b`） |
| `disable_wdt` | `bool` | `False` | 禁用试启动 `WDT0` 保护 |
| `allow_partial` | `bool` | `False` | 允许不含 `rtapp` 的部分包 |
| `fs_low_space` | `bool` | `False` | 内存暂存 `KFS1` 覆盖并就地写入（不保留 `.ota/backup`，无 FS 回滚与 FS-only 试启动） |
| `callback` | `callable` 或 `None` | `None` | 进度回调函数 `cb(progress_dict)`；若回调中抛出异常或收到 `KeyboardInterrupt`，模块会自动中止底层会话并重新抛出异常 |

**进度回调字典（`progress_dict`）**

| 键名 | 类型 | 说明 |
| --- | --- | --- |
| `"stage"` | `int` | 当前阶段（`0`=IDLE、`1`=HEADER、`2`=WRITING、`3`=VERIFYING、`4`=COMMITTING、`5`=DONE、`6`=FAILED） |
| `"last_error"` | `int` | 最近错误码 |
| `"bytes_received"` | `int` | 已接收/写入总字节数 |
| `"total_size"` | `int` | 升级包总字节数 |
| `"rtt_written"` / `"rtt_total"` | `int` | `rtt` 已写入 / 总字节数 |
| `"rtapp_written"` / `"rtapp_total"` | `int` | `rtapp` 已写入 / 总字节数 |
| `"target_slot"` | `str` | 目标槽位（`"A"` 或 `"B"`） |

**返回值（提交结果字典）**

| 键名 | 类型 | 说明 |
| --- | --- | --- |
| `"target_slot"` | `str` | 已提交的目标槽位（`"A"` 或 `"B"`） |
| `"new_fw_version"` | `int` | 提交后的新固件数值版本号 |
| `"flags"` | `int` | 结果标志位原始掩码（内核标志加 `K230_OTA_RESULT_FLAG_FS_STAGED = 0x8`） |
| `"spl_written"` | `bool` | 本次是否写入了 SPL |
| `"spl_skipped"` | `bool` | 包内 SPL 与已安装版本不同，但未传 `allow_spl=True` 而被跳过 |
| `"legacy_meta"` | `bool` | 是否运行在旧版 SPL 上（无试启动/自动回滚） |
| `"fs_deferred"` | `bool` | A/B+FS 回滚模式覆盖已暂存，将在目标槽位首次启动时应用 |

---

## `ota.Session` 流式会话类

适用于从网络套接字（HTTP/TCP）或自定义数据源边下载边写入的场景。推荐使用 `with` 上下文管理器：若退出代码块时未调用 `commit()`（包括中途抛出异常），会自动中止会话并释放 `/dev/ota`。

### 构造函数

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

**参数范围校验**

- `flags`：`0..0xFFFFFFFF`（可按位或组合 `ota.FLAG_*`，并会与关键字布尔参数合并）。
- `max_tries`：`0..255`（`0` 表示默认 `3` 次）。
- `wdt_timeout_sec`：`0`（默认 `30 s`）或 `10..65535`。
- `total_size`：须 `>= 0`（可选，未知填 `0`）。
- `fw_ver_str`：`str` 或 `None`（最长 31 字节）。
- 任一参数越界将抛出 `ValueError`。

### 方法

#### `session.write(data)`

顺序写入 `bytes`、`bytearray` 或 `memoryview` 数据块，返回写入的字节数。若写入失败，模块会自动中止并释放底层会话（防止后续新建会话报 `EBUSY`）后抛出 `OSError`。

#### `session.progress()`

返回与 `apply_file` 回调一致的进度字典。

#### `session.commit()`

校验完整性、回读 SHA-256、提交 `ota_meta_v2` 并切换 `KFS1` 覆盖文件；无论成功与否都会关闭并释放底层会话。成功时返回与 `apply_file` 一致的提交结果字典。

#### `session.abort()`

显式中止未提交的会话并释放资源；重复调用安全幂等。

---

## 错误码与异常映射

除参数校验抛出 `ValueError` / `TypeError` 外，底层 OTA 错误均抛出 `OSError(errno, "<ERR_NAME> (<code>)[: detail]")`，可通过 `e.errno` 判断错误类别：

| `e.errno` | 对应 OTA 错误 | 常见原因 |
| --- | --- | --- |
| `errno.EINVAL` | `INVALID_ARG` / `BAD_MAGIC` / `BAD_CRC` / `BOARD_MISMATCH` | 包损坏、板型不匹配或 SPL 介质格式不符 |
| `errno.EBUSY` | `BUSY` | 已有活动 OTA 会话、未决 FS 覆盖事务（含同挂载点尚未结束的 FS-only 试启动）、待执行的 FS 回退，或公钥已锁存 |
| `errno.ENOSPC` | `NO_SPACE` | 目标分区容量不足、文件系统可用空间不足或低空间模式超出 32 MiB 内存上限 |
| `errno.EOPNOTSUPP` | `UNSUPPORTED` | 当前启动介质不支持 |
| `errno.EACCES` | `BAD_SIGNATURE` | 未签名、公钥不匹配或 PUFS 验签失败 |
| `errno.EPERM` | `ROLLBACK_DENY` / `NOT_CONFIRMED` | 升级包版本触发防回滚，或当前槽位尚未确认 / 已回滚 |
| `errno.ENOENT` | `NO_GOOD_PEER` | 对端槽位不是 `GOOD`，无法回滚 |
| `errno.EBADF` | `NOT_STARTED` | 对已提交或已中止的 `Session` 继续操作 |
| `errno.ECANCELED` | `CANCELLED` | 进度回调中断或 `KeyboardInterrupt` |
| `errno.EIO` | `IO` / `TRUNCATED` / `SHA256` / `META_COMMIT` / `FS_DEFERRED` | 读写失败、包截断、回读校验失败，或 `confirm()` 因当前槽位 FS 覆盖尚未安装完成而被拒绝 |

---

## 延伸阅读

- [OTA 固件升级指南](../../userguide/ota.md)
- [OTA 使用示例](../../example/peripheral/ota.md)
