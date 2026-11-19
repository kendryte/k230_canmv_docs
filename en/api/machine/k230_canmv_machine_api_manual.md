# Hardware Control (machine) API Reference

## Overview

The `machine` module contains functions related to specific hardware boards. Most of the functions in this module allow direct and unrestricted access to and control over hardware components on the system. Improper use may cause board malfunction, deadlock, or crash, and may even result in hardware damage in extreme cases.

## API Reference

### reset

**Description**

Immediately reset the SoC (System on Chip).

**Syntax**

```python
machine.reset()
```

**Parameters**

None.

**Return Value**

None.

### bootloader

**Description**

Enter the bootloader.

**Syntax**

```python
machine.bootloader()
```

**Parameters**

None.

**Return Value**

None.

### mem_copy

**Description**

Copy a specified amount of data from the source memory address to the destination memory address.

**Syntax**

```python
machine.mem_copy(dst, src, size)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `dst` | Target Address |
| `src` | Source Address |
| `size` | Bytes to Copy |

**Return Value**

None

### temperature

**Description**

Get the result from the chip's internal temperature sensor

**Syntax**

```python
temp = machine.temperature()
```

**Parameters**

None.

**Return Value**

Temperature value, floating-point number

### chipid

**Description**

Get the chip `ID`

**Syntax**

```python
chipid = machine.chipid()
```

**Parameters**

None.

**Return Value**

`bytearray` of length `32`
