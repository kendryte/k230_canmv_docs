# Binary Data Mapping (uctypes) API Reference

## Overview

This module provides a way to access binary data in a structured manner. It is the "external data interface" module in MicroPython, conceptually similar to CPython's `ctypes` module, but with a simplified and optimized API suitable for embedded systems requirements. By defining data structure layouts similar to C, users can use dot syntax to access subfields within them.

***Please refer to MicroPython [uctypes official documentation](https://docs.micropython.org/en/latest/library/uctypes.html#module-uctypes) for details***

> **Warning**
>
> The `uctypes` module allows access to arbitrary memory addresses of the machine (including I/O and control registers). Inadvertent use may cause system crashes, data loss, or even hardware damage.
>
> **Also refer to the `ustruct` module**
>
> The `ustruct` module is the standard way to handle binary data in Python, suitable for handling simple data structures, but not suitable for complex, nested structures.

## Structure Description

### Examples

```python
import uctypes

# 示例 1: 解析 ELF 文件头的一部分
ELF_HEADER = {
    "EI_MAG": (0x0 | uctypes.ARRAY, 4 | uctypes.UINT8),
    "EI_DATA": 0x5 | uctypes.UINT8,
    "e_machine": 0x12 | uctypes.UINT16,
}

# 假设 "f" 是一个以二进制模式打开的 ELF 文件
buf = f.read(uctypes.sizeof(ELF_HEADER, uctypes.LITTLE_ENDIAN))
header = uctypes.struct(uctypes.addressof(buf), ELF_HEADER, uctypes.LITTLE_ENDIAN)
assert header.EI_MAG == b"\x7fELF"
assert header.EI_DATA == 1, "Oops, endianness 错误。可以尝试使用 uctypes.BIG_ENDIAN。"
print("machine:", hex(header.e_machine))

# 示例 2: 内存中的数据结构（带有指针）
COORD = {
    "x": 0 | uctypes.FLOAT32,
    "y": 4 | uctypes.FLOAT32,
}

STRUCT1 = {
    "data1": 0 | uctypes.UINT8,
    "data2": 4 | uctypes.UINT32,
    "ptr": (8 | uctypes.PTR, COORD),
}

# 假设你有一个结构地址为 "addr"
struct1 = uctypes.struct(addr, STRUCT1, uctypes.NATIVE)
print("x:", struct1.ptr[0].x)

# 示例 3: 访问 CPU 寄存器， STM32F4xx WWDG 寄存器
WWDG_LAYOUT = {
    "WWDG_CR": (0, {
        "WDGA": 7 << uctypes.BF_POS | 1 << uctypes.BF_LEN | uctypes.BFUINT32,
        "T": 0 << uctypes.BF_POS | 7 << uctypes.BF_LEN | uctypes.BFUINT32,
    }),
    "WWDG_CFR": (4, {
        "EWI": 9 << uctypes.BF_POS | 1 << uctypes.BF_LEN | uctypes.BFUINT32,
        "WDGTB": 7 << uctypes.BF_POS | 2 << uctypes.BF_LEN | uctypes.BFUINT32,
        "W": 0 << uctypes.BF_POS | 7 << uctypes.BF_LEN | uctypes.BFUINT32,
    }),
}

WWDG = uctypes.struct(0x40002c00, WWDG_LAYOUT)

WWDG.WWDG_CFR.WDGTB = 0b10
WWDG.WWDG_CR.WDGA = 1
print(" 当前计数器 :", WWDG.WWDG_CR.T)
```

### Structure Layout Definition

`uctypes` uses Python dictionaries to define structure layouts. The keys in the dictionary are field names, and the values are field attributes (such as offset, data type, etc.). The offset of a field is calculated in bytes from the starting position of the structure.

**Example**

- **Scalar type**:

```python
"field_name": offset | uctypes.UINT32
```

That is, the value of the field is the result of OR-ing the offset and the scalar type.

- **Nested structure**:

```python
"sub": (offset, {
    "b0": 0 | uctypes.UINT8,
    "b1": 1 | uctypes.UINT8,
})
```

That is, the value is a 2-tuple, where the first element is an offset, and the second is a structure descriptor dictionary (note: the offset in the recursive descriptor is relative to the structure it defines). Of course, recursive structures can be specified not only through literal dictionaries, but also by referencing the name of a previously defined structure descriptor dictionary.

- **Array of basic types**:

```python
"arr": (offset | uctypes.ARRAY, size | uctypes.UINT8)
```

That is, the value is a 2-tuple, where the first element is the bitwise OR of the `ARRAY` flag and the offset, and the second is the bitwise OR of the scalar element type and the number of elements in the array.

- **Array of aggregate types**:

```python
"arr2": (offset | uctypes.ARRAY, size, {"b": 0 | uctypes.UINT8})
```

That is, the value is a 3-tuple, where the first element is the result of bitwise OR-ing the `ARRAY` flag with the offset, the second element is the number of elements in the array, and the third element is the descriptor of the element type.

- **Pointer to basic type**:

```python
"ptr": (offset | uctypes.PTR, uctypes.UINT8)
```

That is, the value is a 2-tuple, where the first element is the result of bitwise OR-ing the `PTR` flag with the offset, and the second element is the scalar element type.

- **Pointer to aggregate type**:

```python
"ptr2": (offset | uctypes.PTR, {"b": 0 | uctypes.UINT8})
```

That is, the value is a 2-tuple, where the first element is the result of bitwise OR-ing the `PTR` flag with the offset, and the second element is the descriptor of the pointed-to type.

- **Bitfield**:

```python
"bitf0": offset | uctypes.BFUINT16 | lsbit << uctypes.BF_POS | bitsize << uctypes.BF_LEN
```

That is, `value` is a scalar value type containing the given bitfield (the type name is similar to a scalar type, but prefixed with `BF`), bitwise OR-ed with the offset of the scalar value containing the bitfield, and further bitwise OR-ed with the position and length values of the bitfield within the scalar value, shifted by the `BF_POS` and `BF_LEN` bits, respectively. The position of the bitfield is counted starting from the least significant bit of the scalar (position `0`), and is the rightmost bit of the field (in other words, it is the number of bits the scalar needs to be right-shifted to extract the bitfield).

In the above example, a `UINT16` value will first be extracted from the offset `0` (which may be important when accessing hardware register because of the need for specific access sizes and alignments) and then a field will be extracted from the top right of this `UINT16` at `lsbit` with a length of `bitsize`. For example, if `lsbit` Yes. `0`, `bitsize` Yes. `8` When, in fact, it's going to visit `UINT16` is the minimum valid byte.

Note that bitfield operations are independent of target endianness, in particular the above example will access the least significant byte of `UINT16`, regardless of whether the structure is little-endian or big-endian. But this depends on the least significant bit being numbered as `0`. Some targets may use different numbering in their native ABI, but `uctypes` always uses the standardized numbering described above.

## API Reference

### struct class

```python
class uctypes.struct(addr, descriptor, layout_type=NATIVE)
```

Instantiate a structure object based on a memory address, descriptor, and layout type.

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `addr` | Memory Address |
| `descriptor` | Structure Descriptors (dictionaries) |
| `layout_type` | Optional, Default to `NATIVE` (Birth byte sequence) (see below) |

**Return Value**

Return to Structure Object

### sizeof

**Description**

Returns the size of the data structure in bytes. The struct argument can be a structure class or a specific instantiated structure object (or its aggregate fields).

**Syntax**

```python
uctypes.sizeof(struct, layout_type=NATIVE)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `struct` | Structure type or example |
| `layout_type` | Optional, Default to `NATIVE` (See below) |

**Return Value**

Size of structure

### addressof

**Description**

Returns the memory address of an object.

**Syntax**

```python
uctypes.addressof(obj)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `obj` | Object to support the buffer protocol |

**Return Value**

Memory address of the object

### bytes_at

**Description**

Captures memory at the given address and size, returning an immutable `bytes` object.

**Syntax**

```python
uctypes.bytes_at(addr, size)
```

### bytearray_at

**Description**

Captures memory at the given address and size, returning a mutable `bytearray` object.

**Syntax**

```python
uctypes.bytearray_at(addr, size)
```

### string_at

**Description**

Fetches a string from the given address, with a maximum length of the specified `size`.

**Syntax**

```python
uctypes.string_at(addr, size=1048576)
```

## Constant Definitions

### uctypes.LITTLE_ENDIAN

Represents the little-endian byte order layout type.

### uctypes.BIG_ENDIAN

Represents the big-endian byte order layout type.

### uctypes.NATIVE

Represents the layout type with native byte order and alignment.

### Integer Types

Defines integer types of various bit widths, including:

- `uctypes.UINT8`, `uctypes.INT8`
- `uctypes.UINT16`, `uctypes.INT16`
- `uctypes.UINT32`, `uctypes.INT32`
- `uctypes.UINT64`, `uctypes.INT64`

### Floating-Point Types

- `uctypes.FLOAT32`, `uctypes.FLOAT64`

### uctypes.VOID

Used to represent the void type, commonly used for pointers.

### uctypes.PTR uctypes.ARRAY

Type constants for pointers and arrays. Note that structures do not have an explicit constant; it is implicit: an aggregate type without the `PTR` or `ARRAY` flag is a structure.

## Structure Descriptors and Structure Object Instantiation

Structure objects can be instantiated at a specified memory address using `uctypes.struct()` with a structure descriptor dictionary and layout type.
