# 硬件控制（machine）API 参考

## 概述

`machine` 模块包含与特定硬件板相关的功能。该模块中的大多数功能允许对系统上的硬件组件进行直接且不受限制的访问和控制。若不当使用，可能会导致主板故障、死机或崩溃，甚至在极端情况下造成硬件损坏。

## API 参考

### reset

**描述**

立即复位 SoC（系统级芯片）。

**语法**

```python
machine.reset()
```

**参数**

无。

**返回值**

无。

### bootloader

**描述**

进入引导加载程序。

**语法**

```python
machine.bootloader()
```

**参数**

无。

**返回值**

无。

### mem_copy

**描述**

将指定数量的数据从源内存地址复制到目标内存地址。

**语法**

```python
machine.mem_copy(dst, src, size)
```

**参数**

| 参数名称 | 描述 |
| --- | --- |
| `dst` | 目标地址 |
| `src` | 源地址 |
| `size` | 要复制的字节数 |

**返回值**

无。

### temperature

**描述**

获取芯片内部温度传感器结果

**语法**

```python
temp = machine.temperature()
```

**参数**

无。

**返回值**

温度值，浮点数

### chipid

**描述**

获取芯片 `ID`

**语法**

```python
chipid = machine.chipid()
```

**参数**

无。

**返回值**

`bytearray` 长度 `32`

### dht_readinto

```python
buf = bytearray(5)
machine.dht_readinto(pin, buf)
```

从连接 DHT 数据线的 `Pin` 对象读取 5 字节原始数据，写入可写缓冲区 `buf`。成功返回 `None`，不会校验数据。缓冲区不足 5 字节时抛出 `ValueError`，等待传感器响应超时时抛出 `OSError`。

### bitstream

```python
machine.bitstream(pin, 0, (t0h, t0l, t1h, t1l), data)
```

通过指定引脚发送字节缓冲区 `data`，返回 `None`。第二个参数为编码方式，目前仅支持 `0`。时序元组依次指定发送位 0 和位 1 时的高、低电平持续时间，单位为纳秒。四个参数均按位置传入。

### LSM6DSM

```python
sensor = machine.LSM6DSM(machine.LSM6DSM.ACCE)
```

`machine.LSM6DSM(type)` 打开板上已注册的传感器设备。`type` 可选 `LSM6DSM.ACCE`（加速度）、`LSM6DSM.GYRO`（角速度）、`LSM6DSM.TEMP`（温度）或 `LSM6DSM.STEP`（步数），也可传入对应的字符串 `"acce"`、`"gyro"`、`"temp"` 或 `"step"`。

使用 `sensor.read()` 读取数据，使用 `sensor.deinit()` 关闭设备。设备不存在或打开失败时，构造函数抛出 `RuntimeError`。

### ENCODER

```python
enc = machine.ENCODER(id, pin_clk, pin_dt, pin_sw=-1)
```

仅在固件启用 `CONFIG_ENABLE_ROTARY_ENCODER` 时可用。`id` 为编码器编号，`pin_clk`、`pin_dt` 和可选的 `pin_sw` 均为整数引脚编号。未连接按键时，省略 `pin_sw`。

`enc.read()` 或 `enc.read(timeout_ms)` 返回事件对象，未读到事件时返回 `None`。通过事件的 `delta` 和 `total_count` 字段获取增量和累计计数。使用 `enc.reset()` 复位计数。详见[旋转编码器示例](../../example/peripheral/rotary_encoder.md)。
