# Power Management (mpp.pm) API Reference

## Overview

The PM module, also known as the Power Management module, is specifically designed to optimize and manage device energy consumption. For a detailed description of the PM framework, please refer to the relevant documentation in the SDK ([K230_PM Framework User Guide.md](https://github.com/kendryte/k230_docs/blob/main/zh/01_software/board/mpp/K230_PM%E6%A1%86%E6%9E%B6%E4%BD%BF%E7%94%A8%E6%8C%87%E5%8D%97.md)). In the MicroPython environment, the PM module encapsulates the power management functions of both the CPU and KPU.

## API Reference

The PM class is located under the `mpp` module, and the module internally contains two instantiated objects: `cpu` and `kpu`, which are used to manage the power consumption of the central processing unit and the neural network processor, respectively.

### Example

The following code demonstrates how to use the PM module to get the current CPU frequency, list the supported frequency list, and set the CPU frequency:

```python
from mpp import pm

# 获取当前CPU频率
current_freq = pm.cpu.get_freq()

# 获取CPU支持的频率列表
supported_freqs = pm.cpu.list_profiles()

# 设置CPU频率为指定配置
pm.cpu.set_profile(1)
```

### get_freq

**Description**

Gets the current frequency of the specified utility area.

**Syntax**

```python
pm.pm_domain.get_freq()
```

**Parameters**

None.

**Return Value**

Returns the frequency value of the current specified field.

### list_profiles

**Description**

Gets a list of frequency configurations supported by the specified power domain.

**Syntax**

```python
pm.pm_domain.list_profiles()
```

**Parameters**

None.

**Return Value**

Returns a list of all frequencies that are supported by this field.

### set_profile

**Description**

Sets the frequency configuration index for the specified use area.

**Syntax**

```python
pm.pm_domain.set_profile(index)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `index` | Frequency configuration index to set |

**Return Value**

None

This API manual aims to provide developers with a clear and detailed PM module usage guide, ensuring the effective implementation and optimization of power management.
