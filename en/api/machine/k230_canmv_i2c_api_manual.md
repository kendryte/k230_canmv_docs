# I2C Host (machine.I2C) API Reference

## Overview

The K230 chip is equipped with 5 I2C hardware modules internally, supporting standard 100 kb/s, fast 400 kb/s, and high-speed 3.4 Mb/s communication modes.
In addition, K230 also implements 5 software I2C modules for users to choose from.

## API Reference

The `I2C` class is located in the `machine` module.

### Example Code

```python
import time
from machine import I2C

# C32参数
EEPROM_ADDR = 0x50  # 24C32的I2C地址
PAGE_SIZE = 32      # 24C32的页大小(字节)
MEM_SIZE = 4096     # 24C32总容量(4KB)

# 初始化I2C
i2c = I2C(2, scl=11, sda=12, freq=40000)

def test_24c32():
    print("24C32 EEPROM测试开始...")

    # 测试数据 - 生成0x00-0xFF的循环模式
    test_data = bytearray([x & 0xFF for x in range(PAGE_SIZE)])
    test_addr = 0x0000  # 测试起始地址

    print("写入数据: [{}]".format(", ".join("0x{:02x}".format(x) for x in test_data)))

    # 写入一页数据 (24C32支持页写入)
    i2c.writeto_mem(EEPROM_ADDR, test_addr, test_data, addrsize=16)
    print("写入完成，地址: 0x{:04x}".format(test_addr))

    # 等待EEPROM完成写入(重要!)
    time.sleep_ms(10)  # 24C32页写入典型时间5ms

    # 读取回数据
    read_data = i2c.readfrom_mem(EEPROM_ADDR, test_addr, len(test_data), addrsize=16)
    print("读取数据: [{}]".format(", ".join("0x{:02x}".format(x) for x in read_data)))

    # 验证数据
    if test_data == read_data:
        print("测试成功! 写入和读取数据匹配")
    else:
        print("测试失败! 数据不匹配")

    # 随机地址读写测试
    print("\n随机地址读写测试...")
    import urandom
    test_addr = urandom.getrandbits(12)  # 生成12位随机地址(0-0xFFF)
    test_byte = urandom.getrandbits(8)   # 生成随机测试字节

    print("在地址0x{:04x}写入字节: 0x{:02x}".format(test_addr, test_byte))
    i2c.writeto_mem(EEPROM_ADDR, test_addr, bytearray([test_byte]), addrsize=16)
    time.sleep_ms(5)  # 等待写入完成

    read_byte = i2c.readfrom_mem(EEPROM_ADDR, test_addr, 1, addrsize=16)[0]
    print("读取到的字节: 0x{:02x}".format(read_byte))

    if test_byte == read_byte:
        print("随机地址测试成功!")
    else:
        print("随机地址测试失败!")

# 运行测试
test_24c32()

```

### Constructor

**Syntax**

```python
i2c = I2C(id, scl , sda, freq=400000, timeout = 50000)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `id` | I2C Device ID, Hardware I2C is [0~4], Software I2C is [5~9] |
| `scl` | Scl foot of I2C |
| `sda` | The sda foot of the I2C |
| `freq` | I2C clock frequencies, software I2C may not be able to set all frequencies, whichever is actually the case |
| `timeout` | I2C communication timeout |

### scan

**Description**

Scans the slave devices on the current I2C bus and returns a list of 7-bit addresses of responding devices.

**Syntax**

```python
i2c.scan()
```

**Parameters**

None.

**Return Value**

Returns a list containing all scanned slave addresses.

### readfrom

**Description**

Reads data of the specified length from the slave at the specified I2C address.

**Syntax**

```python
i2c.readfrom(addr, len, True)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `addr` | From machine address |
| `len` | Length of data to read |
| `stop` | Whether to send a stop signal, only default is currently supported `True` |

**Return Value**

Returns the read data, type is `bytes`.

### readfrom_into

**Description**

Reads data from the slave at the specified I2C address into the buffer according to the buffer length.

**Syntax**

```python
i2c.readfrom_into(addr, buf, True)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `addr` | Slave address |
| `buf` | `bytearray` type, defines length and uses it to store read data |
| `stop` | Whether to send a stop signal, only default is currently supported `True` |

**Return Value**

None.

### writeto

**Description**

Sends the data in the buffer to the slave at the specified I2C address.

**Syntax**

```python
i2c.writeto(addr, buf, True)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `addr` | Slave address |
| `buf` | Data to send |
| `stop` | Whether to send a stop signal, only default is currently supported `True` |

**Return Value**

Number of bytes successfully sent.

### readfrom_mem

**Description**

Reads data of the specified length from the specified memory address of the memory. Used for I2C operations on memory-type devices.

**Syntax**

```python
i2c.readfrom_mem(addr, memaddr, nbytes, addrsize=8)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `addr` | I2C slave address |
| `memaddr` | Storage address of the memory |
| `nbytes` | Bytes read |
| `addrsize` | Memory address width, default 8 bits |

**Return Value**

Returns the read data, type is `bytes`.

### readfrom_mem_into

**Description**

Reads data from the specified memory address of the memory into the buffer according to the buffer length. Used for I2C operations on memory-type devices.

**Syntax**

```python
i2c.readfrom_mem_into(addr, memaddr, buf, addrsize=8)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `addr` | I2C from machine address |
| `memaddr` | Storage address of the memory |
| `buf` | `bytearray` type, defines length and uses it to store read data |
| `addrsize` | Archiving address width, default 8 bits |

**Return Value**

None.

### writeto_mem

**Description**

Writes the data in the specified buffer to the specified memory address of the memory. Used for I2C operations on memory-type devices.

**Syntax**

```python
i2c.writeto_mem(addr, memaddr, buf, mem_size=8)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `addr` | I2C slave address |
| `memaddr` | Memory storage address |
| `buf` | Data to write |
| `mem_size` | Storage address width, default 8 bits |

**Return Value**

None.
