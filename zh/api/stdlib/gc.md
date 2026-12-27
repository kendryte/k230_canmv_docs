# 垃圾回收与内存管理（gc）API 参考

## 概述

该模块实现了部分 CPython 内存管理模块的功能子集。有关详细信息，请参阅 CPython 原始文档：[gc](https://docs.python.org/3.5/library/gc.html#module-gc)。

在 `K230` 上，新增了以下接口来获取 `RT-Smart` 系统的内存信息：

- `sys_total`: 系统内存大小
- `sys_heap`: 用于内核应用的内存管理。
- `sys_page`: 用于用户应用的内存管理。
- `sys_mmz`: 用于多媒体驱动内存管理，适用于 `Sensor`、`Display` 等模块。

## API 参考

### enable

**描述**

启用自动垃圾回收机制。

**语法**

```python
gc.enable()
```

### disable

**描述**

禁用自动垃圾回收机制。在禁用状态下，仍可进行堆内存的分配，并且可以通过手动调用 `gc.collect()` 来执行垃圾回收。

**语法**

```python
gc.disable()
```

### isenabled

**描述**

如果自动垃圾回收已启用则返回 `True`，否则返回 `False`。

**语法**

```python
gc.isenabled()
```

**返回值**

返回一个布尔值，表示垃圾回收是否已启用。

### collect

**描述**

手动运行垃圾回收过程，回收不再使用的内存。

**语法**

```python
gc.collect()
```

### mem_alloc

**描述**

返回当前已分配的堆内存字节数。

```{admonition} 与 CPython 的差异
此功能为 MicroPython 的扩展功能，CPython 并不包含此方法。
```

**语法**

```python
gc.mem_alloc()
```

### mem_free

**描述**

返回当前可用的堆内存字节数。如果堆剩余的内存数量无法确定，则返回 `-1`。

```{admonition} 与 CPython 的差异
此功能为 MicroPython 的扩展功能，CPython 并不包含此方法。
```

**语法**

```python
gc.mem_free()
```

### threshold

**描述**

设置或查询垃圾回收的分配阈值。当堆内存不足时，通常会触发垃圾回收。如果设置了阈值，则在总共分配了超过设定值的字节后，也会触发垃圾回收。`amount` 参数通常小于整个堆的大小，目的是在堆耗尽之前提前触发回收，减少内存碎片。此值的效果因应用而异，最佳值需要根据应用场景调整。

不传入参数时，此函数将返回当前的阈值设置。返回值为 `-1` 表示分配阈值已禁用。

```{admonition} 与 CPython 的差异
此函数为 MicroPython 的扩展。CPython 中有类似的 `set_threshold()` 函数，但由于垃圾回收机制的不同，其签名和语义有所差异。
```

**语法**

```python
gc.threshold([amount])
```

### sys_total

**描述**

查询系统内存大小，单位为字节（Bytes）

**语法**

```python
gc.sys_total()
```

### sys_heap

**描述**

查询系统 `heap` 内存的使用情况，返回一个包含 3 个元素的元组，分别表示 `total`（总内存）、`used`（已用内存）和 `free`（可用内存），单位为字节（Byte）。

**语法**

```python
gc.sys_heap()
```

### sys_page

**描述**

查询系统 `page`（4 KiB 伙伴页池）内存的使用情况，返回一个包含 3 个元素的元组，分别表示 `total`（总内存）、`used`（已用内存）和 `free`（可用内存），单位为字节（Byte）。除用户态进程页外，大小为 2 的幂且 `>= 64 KiB` 的内核/LWP 线程栈也由伙伴页池分配；如需排查堆与页池峰值、最大连续空闲块或碎片分布，可在 RT-Smart 串口控制台执行 `free -h`、`list_page` 或 `list_heap`。

**语法**

```python
gc.sys_page()
```

### sys_mmz

**描述**

查询系统 `mmz` 内存的使用情况，返回一个包含 3 个元素的元组，分别表示 `total`（总内存）、`used`（已用内存）和 `free`（可用内存），单位为字节（Byte）。

**语法**

```python
gc.sys_mmz()
```
