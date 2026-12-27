# OTA 固件升级指南

## 概述与架构

CanMV K230 集成 **K230 OTA v2** 掉电安全 A/B 固件升级系统，支持 **SD 卡**、**eMMC**、**SPI NOR** 和 **SPI NAND** 四种启动介质，可在 MicroPython 脚本中直接通过内置 `ota` 模块安全地完成固件与资源更新。

核心特性：

- **A/B 双槽自动回滚**：新固件写入非活动槽位后进入 `TRIAL`（试启动）状态，配合 SPL 重试计数（默认 `3` 次）与硬件看门狗 `WDT0` 保护；若新版本启动崩溃、卡死或未按期确认，系统自动回滚到上一个 `GOOD` 槽位。
- **掉电安全乒乓元数据**：`ota_meta` 分区保存两份按擦除块对齐的 512 B `ota_meta_v2` 副本（单调 64 位 `seq` + IEEE CRC32）；写入固件前先将目标槽位标记为 `EMPTY`，升级中途任意断电都不会影响当前运行槽位。
- **双副本 SPL 掉电安全升级**：利用 K230 BootROM 主/备 SPL 地址（`spl_a` / `spl_b`），仅重写并回读校验与升级包不一致的副本，且优先写入不可启动副本（双副本均有效时先 `spl_b` 后 `spl_a`）；若 `spl_a` 损坏，BootROM 自动从 `spl_b` 启动，下次带 `allow_spl=True` 升级自动修复双副本。
- **签名多组件升级包（`.kota` v2）**：支持打包 RT-Smart 内核（`rtt`）、CanMV 应用（`rtapp`）、SPL（`spl`）、可选的只读 CROMFS A/B `/bin`（SPI NOR/NAND）以及 `KFS1` 文件系统增量覆盖包（`/sdcard`、`/data`、`/bin` 下的模型、脚本与配置，支持 gzip 压缩和文件删除），并通过 K230 硬件 PUFS 校验 `ECDSA-P256`、`RSA-2048-PSS` 或 `SM2` 签名及防回滚索引。
- **FS-only 试启动与延迟 A/B 覆盖**：A/B+FS 回滚模式覆盖在重启前保持 `STAGED`（`res["fs_deferred"] == True`），直到新槽位首次启动时才切换生效；FS-only 回滚模式升级（如仅更新 `/sdcard/boot.py` 或模型而不刷写固件）会布防 FS-only 试启动（`WDT0` + `fs_tries_left`），若 `boot.py` 抛异常或多次未确认，SPL 自动触发回退（`fs_revert`）并在 `boot.py` 运行前还原 `.ota/backup/`。空间受限时可开启 `fs_low_space=True` 就地写入（无备份）。

### 启动与槽位状态流转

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

## 分区布局（SD 卡 / eMMC）

以 CanMV 开发板（如 `boards/k230_canmv_01studio/genimage-sdcard.cfg`）为例，核心 OTA 分区如下：

| 分区名 | 偏移 | 大小 | 说明 |
| --- | --- | --- | --- |
| `[TOC]` | `0xe0000` | `4 KiB` | SPL 与 RT-Smart 共用的分区表 |
| `ota_meta` | `0xf0000` | `8 KiB` | 乒乓元数据：`meta_0 @ 0xf0000`（4 KiB）、`meta_1 @ 0xf1000`（4 KiB） |
| `spl_a` | `0x100000` | `512 KiB` | 主 SPL（BootROM 槽位 0） |
| `spl_b` | `0x180000` | `512 KiB` | 备 SPL（BootROM 槽位 1） |
| `rtt_a` | `10 MiB` | `20 MiB` | 槽位 A：OpenSBI + RT-Smart 内核 |
| `rtapp_a` | `30 MiB` | `30 MiB` | 槽位 A：`rtapp.elf.gz`（CanMV 运行时） |
| `rtt_b` | `60 MiB` | `20 MiB` | 槽位 B：OpenSBI + RT-Smart 内核 |
| `rtapp_b` | `80 MiB` | `30 MiB` | 槽位 B：`rtapp.elf.gz`（CanMV 运行时） |
| `bin` | `110 MiB` | `30 MiB` | `/bin` FAT16 |
| `app` | `140 MiB` | `500 MiB` | `/sdcard` FAT16 |
| `data` | `1024 MiB` | 剩余空间 | `/data` FAT32（首次启动自动创建扩容） |

> 说明：`genimage-sdcard.cfg` 仅定义到 `app` 分区（`140 MiB + 500 MiB = 640 MiB`）；`data` 分区由首次启动时的自动扩容逻辑（`app_canmv/config.c`）按 `CONFIG_RT_AUTO_RESIZE_PARTITION_ALIGN_SIZE`（默认 `0x40000000`，即 `1024 MiB`）向上对齐后创建，因此 `640–1024 MiB` 之间 `384 MiB` 为有意保留的对齐空档。
>
> SPI NOR（32 MiB）和 SPI NAND（128 MiB）同样配置了 `spl_a`（`0x0`）/`spl_b`（`0x80000`）、`ota_meta`（`0x100000`）乒乓分区以及 `rtt_a/b`、`rtapp_a/b`（BootROM SPI 查找表中其余两个预留地址 `{0x100000, 0x180000}` 存放的是 `ota_meta` / `rtt_a`，不含合法 SPL 固件头与哈希，若前两份 SPL 均校验失败，BootROM 会自然跳过）；其中 SPI NAND 的 `/bin`（`nand0`）与 `/sdcard`（`nand1`）UFFS 分区在启动时自动挂载。

---

## CanMV 启动自动确认机制

CanMV 固件在启动阶段（`src/canmv/port/core/main.c`）自动与 OTA v2 联动：

1. **文件系统覆盖恢复**：在启动串口/IDE 调试线程与运行 `boot.py` 之前，CanMV 自动执行一次 `k230_ota_fs_recover()`，在新槽位首次启动时应用延迟的 A/B 覆盖、还原失败的 FS-only 试启动（`fs_revert`），或完成 `/sdcard`、`/data`、`/bin` 下中断的 `KFS1` 增量覆盖事务。
1. **自动确认试启动（`CONFIG_OTA_AUTO_CONFIRM=y`，CanMV 默认开启）**：处于 A/B `TRIAL` 或 FS-only 试启动（`fs_trial_boot=True`）时，待 MicroPython 启动完成且 `boot.py` 正常结束（含 `SystemExit(0)` 或无 `boot.py`），CanMV 自动调用 `k230_ota_confirm_boot()` 将槽位标记为 `GOOD`、停止 `WDT0` 并清理覆盖备份。若 `boot.py` 抛出异常、非零退出、加载失败或因 IDE 连接/Ctrl-C 被跳过或中断，试启动保持未确认；由 `boot.py` 在本次启动中安装的 FS-only 升级需等到其自身的试启动才会被自动确认。
1. **自定义业务自检确认**：若希望在用户脚本完成网络连通性、摄像头或模型加载自检后再确认新固件，可在 `make menuconfig` 中关闭 `CONFIG_OTA_AUTO_CONFIRM`，并在 `main.py` 中于 `CONFIG_OTA_CONFIRM_TIMEOUT_SEC`（默认 `120 s`）内显式调用 `ota.confirm()`；若自检失败，可调用 `ota.rollback()` 后 `ota.reboot()` 立即回退。

---

## 构建、打包与签名 `.kota` 升级包

### 1. 编译自动生成

执行常规 SDK 编译后，构建系统会自动生成对应板型的升级包：

```text
output/<defconfig>/<image_name>_ota.kota
```

可在 `make menuconfig` → `OTA v2 (A/B update) Configuration` 中配置以下选项：

| Kconfig 选项 | 默认值 | 说明 |
| --- | --- | --- |
| `CONFIG_OTA_CONFIRM_TIMEOUT_SEC` | `120`（`30..3600`） | 试启动确认截止时间（秒） |
| `CONFIG_OTA_AUTO_CONFIRM` | `y`（CanMV 默认） | `boot.py` 正常结束后自动确认 A/B 与 FS-only 试启动 |
| `CONFIG_OTA_FS_RECOVER_CMD` | CanMV 默认 `""` | 纯 RT-Smart 镜像的启动恢复命令（CanMV 由运行时直接调用 `k230_ota_fs_recover()`） |
| `CONFIG_OTA_REQUIRE_SIGNATURE` | `n` | 强制拒绝未签名 `.kota` 升级包 |
| `CONFIG_OTA_PUBKEY_FILE` | `""` | 编译期内置到内核的原始二进制公钥路径 |
| `CONFIG_OTA_PUBKEY_ALGO_*` | `ECDSA_P256` | 公钥/签名算法（`ECDSA_P256` / `RSA2048_PSS` / `SM2`） |
| `CONFIG_OTA_PKG_INCLUDE_SPL` | `n` | 是否将 SPL 打入 `.kota` |
| `CONFIG_OTA_PKG_ROLLBACK_INDEX` | `0` | 防回滚版本号（确认后拒绝更低索引的包） |
| `CONFIG_OTA_PKG_SIGN_KEY` | `""` | 打包签名使用的 PEM 私钥路径 |

生产 OTA 发布必须配置 `CONFIG_OTA_PKG_SIGN_KEY`、匹配的 `CONFIG_OTA_PUBKEY_FILE`
和 `CONFIG_OTA_PUBKEY_ALGO_*`，并建议显式设置 `CONFIG_OTA_REQUIRE_SIGNATURE=y`。
默认配置生成的是开发用的**未签名** `.kota`。私钥应保存在 SDK 工作区外（CI 从 secret 注入）；
私钥路径解析到工作区内时构建脚本会警告。公钥必须是原始字节：ECDSA-P256/SM2
为 64 字节 `x||y`，RSA-2048 为 260 字节 `n||e_le32`。标签发布流程上传的是
`.img.gz` 镜像，不是 `.kota`；分发 OTA 包前应另行确认签名策略。

### 2. 使用 `tools/gen_ota_pkg.py` 手动打包与验签

```shell
# 1. 在 SDK 工作区外生成 ECDSA-P256 签名私钥（或使用 RSA-2048）
umask 077
mkdir -p "$HOME/ota-keys"
openssl ecparam -name prime256v1 -genkey -noout -out "$HOME/ota-keys/ota_ec.pem"

# 2. 打包固件 + 脚本/模型覆盖目录，并导出原始 PUFS 公钥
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

# 3. 校验包结构、组件 SHA-256 与签名
python3 tools/gen_ota_pkg.py --inspect canmv_v2.kota --pubkey ota_ec.pub.bin
```

> 若同时需要更新 SPL，追加 `--spl output/<defconfig>/images/fn_u-boot-spl.bin`（SPI NOR/NAND 使用 `swap_fn_u-boot-spl.bin`），并在设备端升级时传入 `allow_spl=True`。可选覆盖参数：`--fs-delete /sdcard/app_assets:old.txt`（升级时删除文件）与 `--fs-compress`（对可压缩文件启用 gzip 压缩）；同样支持国密 `--sign-algo sm2` 签名。

SM2 打包和设备验签统一使用固定的 16 字节用户 ID `1234567812345678`；
外部 SM2 签名工具必须使用相同 ID。`ota_client.elf fetch` 不从 manifest
校验整包 SHA-256 或大小；尤其是明文 HTTP 下载，应在设备端配置验签公钥并强制签名。

---

## 安全与掉电恢复保障

1. **公钥单次锁存**：通过 `CONFIG_OTA_PUBKEY_FILE` 编译进内核，或在启动时调用一次 `ota.set_pubkey()` 锁存公钥。锁存后当次启动不可修改或清除，且未签名升级包会被无条件拒绝。
1. **掉电无损恢复**：升级写 Flash 中途断电时，目标槽位因预先标记为 `EMPTY`，重新上电后 SPL 会干净启动原 `GOOD` 槽位；`ota_meta` 乒乓写入同样保证任意时刻断电不丢失元数据。覆盖清理阶段会先将 `.ota/journal` 改写为 `files=0` 再删除备份，中途断电会在下次启动自动收尾。
1. **未确认与备份保护**：处于未确认的 A/B `TRIAL` 或 FS-only 试启动（`fs_trial_boot=True`）时再次发起升级会抛出 `OSError(EPERM, "NOT_CONFIRMED (-16)...")`。在已布防但尚未重启的 FS-only 试启动期间，针对**同一挂载根**的新覆盖包会返回 `OSError(EBUSY, "BUSY (-2)...")`，防止未校验的新包丢弃原有 `.ota/backup/`（请先确认或重启结算后再升级）。

---

## 常见问题排查

1. **`ota.apply_file()` 抛出 `OSError(EACCES, "BAD_SIGNATURE (-6)")`**：检查是否已通过 `CONFIG_OTA_PUBKEY_FILE` 或 `ota.set_pubkey()` 安装了公钥但传入了未签名包，或公钥与私钥不匹配。
1. **抛出 `OSError(EINVAL, "BOARD_MISMATCH (-7)")`**：检查打包时的 `--chip` / `--board` 是否与当前开发板 `CONFIG_BOARD` 一致。
1. **抛出 `OSError(EPERM, "ROLLBACK_DENIED (-8)")`**：升级包的 `--rollback-index` 低于设备当前的 `ota.info()["min_rollback_index"]`。
1. **抛出 `OSError(EBUSY, "BUSY (-2)")`**：已有活动 OTA 会话、公钥已锁存，或同一挂载根上仍有未结算的 FS-only 试启动（先调用 `ota.confirm()` 或重启结算）。
1. **抛出 `OSError(ENOSPC, "NO_SPACE (-9)")`**：目标分区容量不足，或文件系统可用空间不足以容纳暂存文件与备份；可打包时启用 `--fs-compress`，或在安装时传入 `fs_low_space=True`。
1. **升级后 SPL 未更新且输出跳过告警**：包内包含与当前不同的 SPL 时，必须显式传入 `allow_spl=True` 才会写入。
1. **串口调试**：RT-Smart 串口 MSH 默认提供 `ota_info`（`MSH_CMD_OTA_INFO`）辅助排查；`ota_confirm`（`MSH_CMD_OTA_CONFIRM`）与 `ota_rollback`（`MSH_CMD_OTA_ROLLBACK`）默认关闭，如需在串口使用可在 `make rtsmart-menuconfig → K230 MSH commands → OTA and developer tests` 中开启（也可直接在 MicroPython 中调用 `ota.confirm()` / `ota.rollback()`）。

---

## 延伸阅读

- [固件升级（ota）API 参考](../api/extmod/ota.md)
- [OTA 使用示例](../example/peripheral/ota.md)
