# Garbage Collection and Memory Management (`gc`) API Reference

## Overview

This module implements a subset of the functionality of the CPython memory management module. For details, see the original CPython documentation: [gc](https://docs.python.org/3.5/library/gc.html#module-gc).

On `K230`, the following interfaces have been added to obtain memory information from the `RT-Smart` system:

- `sys_total`: Total system memory size
- `sys_heap`: Used for kernel application memory management.
- `sys_page`: Used for user application memory management.
- `sys_mmz`: Used for multimedia driver memory management, applicable to modules such as `Sensor` and `Display`.

## API Reference

### enable

**Description**

Enables the automatic garbage collection mechanism.

**Syntax**

```python
gc.enable()
```

### disable

**Description**

Disables the automatic garbage collection mechanism. While disabled, heap memory can still be allocated, and garbage collection can be performed by manually calling `gc.collect()`.

**Syntax**

```python
gc.disable()
```

### isenabled

**Description**

Returns `True` if automatic garbage collection is enabled, or `False` otherwise.

**Syntax**

```python
gc.isenabled()
```

**Return Value**

Returns a Boolean value indicating whether garbage collection is enabled.

### collect

**Description**

Manually runs the garbage collection process to reclaim memory that is no longer in use.

**Syntax**

```python
gc.collect()
```

### mem_alloc

**Description**

Returns the number of currently allocated heap memory bytes.

```{admonition} Differences from CPython
This feature is an extension in MicroPython; CPython does not include this method.
```

**Syntax**

```python
gc.mem_alloc()
```

### mem_free

**Description**

Returns the number of currently available heap memory bytes. Returns `-1` if the amount of remaining heap memory cannot be determined.

```{admonition} Differences from CPython
This feature is an extension in MicroPython; CPython does not include this method.
```

**Syntax**

```python
gc.mem_free()
```

### threshold

**Description**

Sets or queries the allocation threshold for garbage collection. Garbage collection is typically triggered when heap memory is insufficient. If a threshold is set, garbage collection is also triggered after a total of more than the specified number of bytes has been allocated. The `amount` parameter is typically smaller than the entire heap size, with the aim of triggering collection early before the heap is exhausted, thereby reducing memory fragmentation. The effect of this value varies by application, and the optimal value must be adjusted according to the application scenario.

When called without arguments, this function returns the current threshold setting. A return value of `-1` indicates that the allocation threshold is disabled.

```{admonition} Differences from CPython
This function is a MicroPython extension. CPython has a similar `set_threshold()` function, but its signature and semantics differ due to the different garbage collection mechanisms.
```

**Syntax**

```python
gc.threshold([amount])
```

### sys_total

**Description**

Queries the total system memory size in bytes (Bytes)

**Syntax**

```python
gc.sys_total()
```

### sys_heap

**Description**

Queries the usage of system `heap` memory and returns a tuple containing 3 elements, representing `total` (total memory), `used` (used memory), and `free` (available memory), in bytes (Byte).

**Syntax**

```python
gc.sys_heap()
```

### sys_page

**Description**

Queries the usage of system `page` (4 KiB buddy page pool) memory and returns a tuple containing 3 elements, representing `total` (total memory), `used` (used memory), and `free` (available memory), in bytes (Byte). In addition to userspace process pages, power-of-2 kernel/LWP thread stacks `>= 64 KiB` are allocated from the buddy page pool; for peak usage, largest contiguous free blocks, or fragmentation diagnostics, run `free -h`, `list_page`, or `list_heap` on the RT-Smart serial console.

**Syntax**

```python
gc.sys_page()
```

### sys_mmz

**Description**

Queries the usage of system `mmz` memory and returns a tuple containing 3 elements, representing `total` (total memory), `used` (used memory), and `free` (available memory), in bytes (Byte).

**Syntax**

```python
gc.sys_mmz()
```
