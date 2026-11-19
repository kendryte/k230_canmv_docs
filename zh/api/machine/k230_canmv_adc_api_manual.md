# 模数转换（machine.ADC）API 参考

## 概述

K230 处理器内部集成了一个 ADC（模数转换）硬件模块，提供 6 个独立通道。该模块的采样分辨率为 12 位，即输出范围为 0-4095，采样速率为 1 MHz。

## API 参考

ADC 类属于 `machine` 模块。

### 示例

```python
from machine import ADC

# 实例化 ADC 通道 0
adc = ADC(0)

# 获取 ADC 通道 0 的采样值
print(adc.read_u16())

# 获取 ADC 通道 0 的电压值（单位为微伏）
print(adc.read_uv(), "uV")
```

### 构造函数

**语法**

```python
adc = ADC(channel)
```

**参数**

| 参数名称 | 描述 |
| --- | --- |
| `channel` | 表示要使用的 ADC 通道号，范围为 [0, 5] |

### read_u16

**描述**

获取指定通道的当前采样值。

**语法**

```python
ADC.read_u16()
```

**参数**

无。

**返回值**

返回该 ADC 通道的采样值，范围为 [0, 4095]。

### read_uv

**描述**

获取指定通道的当前电压值 (微伏)。

**语法**

```python
ADC.read_uv()
```

**参数**

无。

**返回值**

返回该 ADC 通道的电压值，单位为微伏（uV），范围为 [0, 1800000] 微伏。
