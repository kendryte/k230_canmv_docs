# SPI Bus (machine.SPI) API Reference

## Overview

The K230 integrates three SPI hardware modules internally, supporting chip select polarity configuration and adjustable clock rates. The I/O configuration for channel output can refer to the IOMUX module.

## API Reference

The SPI class is located in the `machine` module.

### Example Code

```python
from machine import SPI

# 初始化 SPI，时钟速率 5 MHz，极性 0，相位 0，数据位宽 8 位
spi = SPI(id, baudrate=5000000, polarity=0, phase=0, bits=8)

# 向从设备发送数据
spi.write(buf)

# 发送数据的同时将接收到的数据读入变量
spi.write_readinto(write_buf, read_buf)

# 关闭 SPI
spi.deinit()
```

### Constructor

**Syntax**

```python
spi = machine.SPI(id, baudrate=20, polarity=0, phase=0, bits=8)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `id` | SPI module ID, range [0~2] (corresponding to `spi.SPI0` to `spi.SPI2`) |
| `baudrate` | SPI clock rate, calculated using the formula \( F_{sclk\_out} = \frac{F_{ssi\_clk}}{BAUDR} \) |
| `polarity` | Clock polarity |
| `phase` | Clock |
| `bits` | Data Bit Wide |

### read

**Description**

Reads the specified number of bytes of data.

**Syntax**

```python
spi.read(nbytes)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `nbytes` | Number of bytes to read |

**Return Value**

Returns a `bytes` object.

### readinto

**Description**

Reads data into the specified buffer.

**Syntax**

```python
spi.readinto(buf)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `buf` | Type `bytearray` Buffer |

**Return Value**

None.

### write

**Description**

Sends data.

**Syntax**

```python
spi.write(buf)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `buf` | Data type `bytearray` defines the data to be sent and its length |

**Return Value**

None.

### write_readinto

**Description**

Sends data while reading received data into the specified variable.

**Syntax**

```python
spi.write_readinto(write_buf, read_buf)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `write_buf` | Data type `bytearray` defines the data to be sent and its length |
| `read_buf` | Type `bytearray` buffer to store the data received |

**Return Value**

None.

### deinit

**Description**

Deinitializes the SPI module.

**Syntax**

```python
spi.deinit()
```

**Parameters**

None.

**Return Value**

None.
