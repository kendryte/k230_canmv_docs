# 操作系统服务（os/uos）API 参考

## 概述

该模块提供了部分 CPython 操作系统模块的功能子集。有关详细信息，请参阅原始 CPython 文档：[os](https://docs.python.org/3.5/library/os.html#module-os)。

`uos` 模块包含用于文件系统的访问与挂载、终端重定向与复制，以及诸如 `uname` 和 `urandom` 等系统信息和随机数生成函数。

## API 参考

### 基础功能

#### errno

`uos.errno()` 返回当前的错误号。`uos.errno(value)` 设置错误号并返回 `None`。

#### log

`uos.log(message)` 将字符串输出到控制台，带有 `[py]:` 前缀，返回 `None`。

#### sep

**描述**

用于分隔路径中各元素的字符串。在此移植版本中为 `/`。

**语法**

```python
uos.sep
```

#### tid

**描述**

返回当前线程的整数 ID。

**语法**

```python
uos.tid()
```

#### uname

**描述**

返回一个包含有关底层机器及其操作系统信息的元组。该元组包含以下五个字段，每个字段均为字符串：

- `sysname`  – 底层操作系统名称。
- `nodename`  – 节点名称（可能与 `sysname` 相同）。
- `release`  – 操作系统的版本号。
- `version`  – MicroPython 版本及构建日期。
- `machine`  – 硬件标识符（如主板型号、CPU 类型等）。

**语法**

```python
uos.uname()
```

#### urandom

**描述**

生成并返回包含 `n` 个随机字节的字节对象。随机字节尽可能由硬件随机数生成器提供。

**语法**

```python
uos.urandom(n)
```

#### cpu_usage

**描述**

返回当前系统 CPU 的使用率，范围为 `0` 到 `100`。

**语法**

```python
uos.cpu_usage()
```

#### exitpoint

`uos.exitpoint()` 和 `uos.exitpoint(mode)` 仅用于兼容旧脚本。可选参数 `mode` 为整数。调用始终返回 `0`，不会改变线程退出或中断行为。

`EXITPOINT_DISABLE`、`EXITPOINT_ENABLE` 和 `EXITPOINT_ENABLE_SLEEP` 的值均为 `0`。

### 文件系统操作

#### chdir

**描述**

更改当前工作目录。

**语法**

```python
uos.chdir(path)
```

#### getcwd

**描述**

获取当前工作目录的路径。

**语法**

```python
uos.getcwd()
```

#### ilistdir

**描述**

返回指定目录（或当前目录）的条目信息。该函数生成一个元组迭代器，其中每个元组的形式为 `(name, type, inode [, size])`。

- `name`：条目名称，字符串类型。
- `type`：条目类型，目录为 `0x4000`，普通文件为 `0x8000`。
- `inode`：文件系统的 inode 值，对于不支持 inode 的文件系统则为 `0`。
- `size`（可选）：文件大小，若无法获取则为 `-1`。

**语法**

```python
uos.ilistdir([dir])
```

#### listdir

**描述**

列出指定目录中的所有条目。如果未指定目录，则列出当前目录。

**语法**

```python
uos.listdir([dir])
```

#### mkdir

**描述**

在指定路径创建一个新目录。

**语法**

```python
uos.mkdir(path)
```

#### mkfs

**描述**

格式化指定挂载点的文件系统。当前仅支持已经挂载的 `/data`。

该操作会删除文件系统中的所有目录和文件。格式化前请关闭 `/data` 上打开的文件；格式化完成后建议重启设备。该操作只重建文件系统元数据，不保证覆盖分区中的全部数据，不能用于安全擦除。

成功时返回 `None`。如果挂载点未挂载、参数不是 `/data` 或底层格式化失败，函数会抛出 `OSError`（例如 `EIO`）。

```python
try:
    uos.mkfs("/data")
except OSError as e:
    print("格式化失败:", e)
```

**语法**

```python
uos.mkfs(mount_path)
```

#### remove

**描述**

删除指定路径的文件。

**语法**

```python
uos.remove(path)
```

#### unlink

**描述**

删除指定路径的文件。这是 `remove` 的别名。

**语法**

```python
uos.unlink(path)
```

#### mount

**描述**

在指定的挂载点挂载文件系统。

**语法**

```python
uos.mount(device, mount_point)
```

#### umount

**描述**

卸载指定挂载点的文件系统。

**语法**

```python
uos.umount(mount_point)
```

#### rmdir

**描述**

删除指定路径的目录。

**语法**

```python
uos.rmdir(path)
```

#### rename

**描述**

重命名指定路径的文件或目录。

**语法**

```python
uos.rename(old_path, new_path)
```

#### stat

**描述**

返回指定路径的文件或目录的状态信息。

**语法**

```python
uos.stat(path)
```

#### statvfs

**描述**

获取指定路径文件系统的状态，返回一个元组，包含以下字段：

- `f_bsize` – 文件系统块大小。
- `f_frsize` – 片段大小。
- `f_blocks` – 文件系统总大小，以 `f_frsize` 为单位。
- `f_bfree` – 空闲块数。
- `f_bavail` – 非特权用户可用的空闲块数。
- `f_files` – inode 总数。
- `f_ffree` – 可用 inode 数量。
- `f_favail` – 非特权用户可用的 inode 数量。
- `f_flag` – 挂载标志。
- `f_namemax` – 最大文件名长度。

> 目前仅 `f_bsize`， `f_blocks` 和 `f_bfree` 有效

**语法**

```python
uos.statvfs(path)
```

#### dupterm

**描述**

在指定的 `stream` 对象上复制或切换 MicroPython 终端（REPL）。`stream_object` 必须实现 `readinto()` 和 `write()` 方法。`stream` 应以非阻塞模式运行，`readinto()` 在没有可读数据时应返回 `None`。

调用后，所有终端输出将被复制到该流对象，同时该流上提供的任何输入也将被传递到终端。`index` 参数应为非负整数，指定要设置的复制槽。

如果 `stream_object` 为 `None`，则取消指定槽的终端复制。

返回先前在指定槽中的流对象。

**语法**

```python
uos.dupterm(stream_object, index = 0)
```

## 已禁用的函数

以下函数在此移植版本中已禁用，不可使用：

- `getenv` – 检索环境变量的值
- `putenv` – 设置环境变量的值
- `unsetenv` – 移除环境变量
- `system` – 执行系统命令
- `sync` – 同步文件系统
