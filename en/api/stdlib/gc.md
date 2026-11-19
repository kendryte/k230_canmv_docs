# Garbage Collection and Memory Management (`gc`) API Reference

## Overview

This module implements a subset of the functionality of the CPython memory management module. For detailed information, please refer to the original CPython documentation: [gc](https://docs.python.org/3.5/library/gc.html#module-gc).

On `K230`, the following interfaces have been added to obtain memory information from the `RT-Smart` system:

- `sys_total`: Total system memory size
- `sys_heap`: Memory management for kernel applications.
- `sys_page`: Memory management for user applications.
- `sys_mmz`: Memory management for multimedia drivers, applicable to modules such as `Sensor` and `Display`.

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

Disables the automatic garbage collection mechanism. When disabled, heap memory can still be allocated, and garbage collection can be performed by manually calling `gc.collect()`.

**Syntax**

```python
gc.disable()
```

### collect

**Description**

Manually runs the garbage collection process to reclaim memory that is no longer in use.

**Syntax**

```python
gc.collect()
```

### mem_alloc

**Description**

Returns the number of heap memory bytes currently allocated.

```{admonition} Differences from CPython
This feature is an extension of MicroPython and is not included in CPython.
```

**Syntax**

```python
gc.mem_alloc()
```

### mem_free

**Description**

Returns the number of heap memory bytes currently available. Returns `-1` if the amount of remaining heap memory cannot be determined.

```{admonition} Differences from CPython
This feature is an extension of MicroPython and is not included in CPython.
```

**Syntax**

```python
gc.mem_free()
```

### threshold

**Description**

Sets or queries the allocation threshold for garbage collection. Garbage collection is typically triggered when heap memory becomes insufficient. If a threshold is set, garbage collection is also triggered after a total of more than the specified number of bytes has been allocated. The `amount` parameter is typically smaller than the entire heap size, with the aim of triggering collection early before the heap is exhausted, thereby reducing memory fragmentation. The effect of this value varies by application, and the optimal value must be adjusted according to the application scenario.

When called without parameters, this function returns the current threshold setting. A return value of `-1` indicates that the allocation threshold has been disabled.

```{admonition} Differences from CPython
This function is an extension of MicroPython. CPython has a similar `set_threshold()` function, but its signature and semantics differ due to differences in the garbage collection mechanisms.
```

**Syntax**

```python
gc.threshold([amount])
```

### sys_total

**Description**

Queries the system memory size in bytes (Bytes).

**Syntax**

```python
gc.sys_total()
```

### sys_heap

**Description**

Queries the system `heap` memory usage and returns a tuple containing 3 elements, representing `total` (total memory), `used` (used memory), and `free` (available memory), respectively, in bytes (Byte).

**Syntax**

```python
gc.sys_heap()
```

### sys_page

**Description**

Queries the system `page` memory usage and returns a tuple containing 3 elements, representing `total` (total memory), `used` (used memory), and `free` (available memory), respectively, in bytes (Byte).

**Syntax**

```python
gc.sys_page()
```

### sys_mmz

**Description**

Queries the system `mmz` memory usage and returns a tuple containing 3 elements, representing `total` (total memory), `used` (used memory), and `free` (available memory), respectively, in bytes (Byte).

**Syntax**

```python
gc.sys_mmz()
```
