# Serial Communication (machine.UART) API Reference

## Overview

K230 integrates five UART (Universal Asynchronous Receiver/Transmitter) hardware modules internally, where UART0 is occupied by the small-core SH, UART3 is occupied by the large-core SH, and the remaining UART1, UART2, and UART4 are available for users. For UART I/O configuration, refer to the IOMUX module.

```{warning}
Before physically connecting UART pins, you must confirm whether the corresponding I/O domain of the development board uses **1.8 V** or **3.3 V** to ensure external device level matching. Do not connect 5 V UART signals. Do not use the low-quality CH340G modules shown in the documentation. For wiring requirements, prohibited module images, and voltage check methods, see [Serial Port Level and Adapter Module Safety](../../example/peripheral/uart.md).
```

## API Reference

The UART class is located in the `machine` module.

### Example Code

```python
from machine import UART

# 配置 UART1: 波特率 115200, 8 位数据位, 无奇偶校验, 1 个停止位
u1 = UART(UART.UART1, baudrate=115200, bits=UART.EIGHTBITS, parity=UART.PARITY_NONE, stop=UART.STOPBITS_ONE)

# 写入数据到 UART
u1.write("UART1 test")

# 从 UART 读取数据
r = u1.read()

# 读取一行数据
r = u1.readline()

# 将数据读入字节缓冲区
b = bytearray(8)
r = u1.readinto(b)

# 释放 UART 资源
u1.deinit()
```

### Constructor

**Syntax**

```python
uart = UART(id, baudrate=115200, bits=UART.EIGHTBITS, parity=UART.PARITY_NONE, stop=UART.STOPBITS_ONE, timeout = 0)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `id` | UART module number, valid value as `UART1`, `UART2`, `UART4` |
| `baudrate` | UART port rate, optional parameter, default value of 115200 |
| `bits` | Number of data places per character, valid as `FIVEBITS`, `SIXBITS`, `SEVENBITS`, `EIGHTBITS`, optional parameter with default value `EIGHTBITS` |
| `parity` | Odds check, valid as `PARITY_NONE`, `PARITY_ODD`, `PARITY_EVEN`, optional parameter with default value `PARITY_NONE` |
| `stop` | Stop the number of digits, valid as `STOPBITS_ONE`, `STOPBITS_TWO`, optional parameter with default value `STOPBITS_ONE` |
| `timeout` | Timeout for reading data in units `ms` |

### init

**Description**

Configure UART parameters.

**Syntax**

```python
UART.init(baudrate=115200, bits=UART.EIGHTBITS, parity=UART.PARITY_NONE, stop=UART.STOPBITS_ONE)
```

**Parameters**

Refer to the constructor.

**Return Value**

None.

### read

**Description**

Read characters. If `nbytes` is specified, at most that many bytes are read; otherwise, as much data as possible is read.

**Syntax**

```python
UART.read([nbytes])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `nbytes` | The number of bytes to read, optional parameters |

**Return Value**

Returns a bytes object containing the read bytes.

### readline

**Description**

Read one line of data, ending with a newline character.

**Syntax**

```python
UART.readline()
```

**Parameters**

None.

**Return Value**

Returns a bytes object containing the read bytes.

### readinto

**Description**

Read bytes into `buf`. If `nbytes` is specified, at most that many bytes are read; otherwise, at most `len(buf)` bytes are read.

**Syntax**

```python
UART.readinto(buf[, nbytes])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `buf` | A buffer object |
| `nbytes` | The number of bytes to read, optional parameters |

**Return Value**

Returns the number of bytes read and stored in `buf`.

### write

**Description**

Write a byte buffer to the UART.

**Syntax**

```python
UART.write(buf)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `buf` | A buffer object |

**Return Value**

Returns the number of bytes written.

### deinit

**Description**

Release UART resources.

**Syntax**

```python
UART.deinit()
```

**Parameters**

None.

**Return Value**

None.
