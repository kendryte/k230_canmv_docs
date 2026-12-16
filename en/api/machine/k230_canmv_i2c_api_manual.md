# I2C Host (`machine.I2C`) API Reference

## Overview

The K230 chip features 5 built-in I2C hardware modules that support Standard (100 kb/s), Fast (400 kb/s), and High-speed (3.4 Mb/s) communication modes.
In addition, K230 also implements 5 software I2C controllers for users to choose from.

## API Reference

The `I2C` class is located in the `machine` module.

### Example Code

```python
import time
from machine import I2C

# C32 parameters
EEPROM_ADDR = 0x50  # I2C address of the 24C32
PAGE_SIZE = 32      # Page size of the 24C32 (bytes)
MEM_SIZE = 4096     # Total capacity of the 24C32 (4KB)

# Initialize I2C
i2c = I2C(2, scl=11, sda=12, freq=40000)

def test_24c32():
    print("24C32 EEPROM test starting...")

    # Test data - generate a cyclic pattern from 0x00-0xFF
    test_data = bytearray([x & 0xFF for x in range(PAGE_SIZE)])
    test_addr = 0x0000  # Starting test address

    print("Writing data: [{}]".format(", ".join("0x{:02x}".format(x) for x in test_data)))

    # Write one page of data (the 24C32 supports page writes)
    i2c.writeto_mem(EEPROM_ADDR, test_addr, test_data, addrsize=16)
    print("Write completed, address: 0x{:04x}".format(test_addr))

    # Wait for the EEPROM write to complete (important!)
    time.sleep_ms(10)  # Typical 24C32 page write time is 5ms

    # Read the data back
    read_data = i2c.readfrom_mem(EEPROM_ADDR, test_addr, len(test_data), addrsize=16)
    print("Data read: [{}]".format(", ".join("0x{:02x}".format(x) for x in read_data)))

    # Verify the data
    if test_data == read_data:
        print("Test successful! The written and read data match")
    else:
        print("Test failed! The data does not match")

    # Random-address read/write test
    print("\nRandom-address read/write test...")
    import urandom
    test_addr = urandom.getrandbits(12)  # Generate a random 12-bit address (0-0xFFF)
    test_byte = urandom.getrandbits(8)   # Generate a random test byte

    print("Writing byte 0x{:02x} at address 0x{:04x}".format(test_byte, test_addr))
    i2c.writeto_mem(EEPROM_ADDR, test_addr, bytearray([test_byte]), addrsize=16)
    time.sleep_ms(5)  # Wait for the write to complete

    read_byte = i2c.readfrom_mem(EEPROM_ADDR, test_addr, 1, addrsize=16)[0]
    print("Byte read: 0x{:02x}".format(read_byte))

    if test_byte == read_byte:
        print("Random-address test successful!")
    else:
        print("Random-address test failed!")

# Run the test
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
| `id` | I2C device ID; hardware I2C is [0~4], software I2C is [5~9] |
| `scl` | I2C scl pin |
| `sda` | I2C sda pin |
| `freq` | I2C clock frequency; software I2C may not be able to set all frequencies, so use the actual frequency as the reference |
| `timeout` | I2C communication timeout |

### scan

**Description**

Scans for slave devices on the current I2C bus and returns a list of the addresses of devices that respond.

**Syntax**

```python
i2c.scan()
```

**Parameters**

None.

**Return Value**

Returns a list containing the addresses of all slave devices found.

### readfrom

**Description**

Reads data of a specified length from the slave at a specified I2C address.

**Syntax**

```python
i2c.readfrom(addr, len, True)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `addr` | Slave address |
| `len` | Length of the data to read |
| `stop` | Whether to send a stop signal; currently, only the default value `True` is supported |

**Return Value**

Returns the data read, of type `bytes`.

### readfrom_into

**Description**

Reads data from the slave at a specified I2C address into a buffer, based on the buffer's length.

**Syntax**

```python
i2c.readfrom_into(addr, buf, True)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `addr` | Slave address |
| `buf` | Type `bytearray`; defines the length and stores the data read |
| `stop` | Whether to send a stop signal; currently, only the default value `True` is supported |

**Return Value**

None.

### writeto

**Description**

Sends data from a buffer to the slave at a specified I2C address.

**Syntax**

```python
i2c.writeto(addr, buf, True)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `addr` | Slave address |
| `buf` | Data to send |
| `stop` | Whether to send a stop signal; currently, only the default value `True` is supported |

**Return Value**

The number of bytes successfully sent.

### readfrom_mem

**Description**

Reads data of a specified length from a specified memory address in memory. Used for I2C communication with memory-type devices.

**Syntax**

```python
i2c.readfrom_mem(addr, memaddr, nbytes, addrsize=8)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `addr` | I2C slave address |
| `memaddr` | Memory address in memory |
| `nbytes` | Number of bytes to read |
| `addrsize` | Memory address width; defaults to 8 bits |

**Return Value**

Returns the data read, of type `bytes`.

### readfrom_mem_into

**Description**

Reads data from a specified memory address in memory into a buffer, based on the buffer's length. Used for I2C communication with memory-type devices.

**Syntax**

```python
i2c.readfrom_mem_into(addr, memaddr, buf, addrsize=8)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `addr` | I2C slave address |
| `memaddr` | Memory address in memory |
| `buf` | Type `bytearray`; defines the length and stores the data read |
| `addrsize` | Register address width; defaults to 8 bits |

**Return Value**

None.

### writeto_mem

**Description**

Writes data from a specified buffer to a specified memory address in memory. Used for I2C communication with memory-type devices.

**Syntax**

```python
i2c.writeto_mem(addr, memaddr, buf, addrsize=8)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `addr` | I2C slave address |
| `memaddr` | Memory address in memory |
| `buf` | Data to write |
| `addrsize` | Memory address width; defaults to 8 bits |

**Return Value**

None.

### readinto

```python
i2c.readinto(buf)
i2c.readinto(buf, False)
```

Low-level read operation. The first parameter is a writable buffer, and the optional second positional parameter is `nack`, which defaults to `True`. The K230 low-level read function ignores `nack`.

> **Known issue:** In the current K230 firmware, `readinto()` still raises `OSError` even if the driver successfully reads one or more bytes. `readinto()` returns `None` only when the low-level read function returns 0. To read data from a specified address, use `readfrom_into(addr, buf)` instead.

### write

```python
count = i2c.write(buf)
```

Writes the buffer directly to the device and returns the number of bytes written by the low-level layer. This method does not accept a slave address or stop flag. To write data to a specified slave, use `writeto(addr, buf)`.

### writevto

```python
count = i2c.writevto(addr, [header, payload])
```

Submits a group of buffers (a list or tuple) to the same slave address. The optional third positional parameter, `stop`, defaults to `True` and indicates whether to send a stop signal. On success, returns the total number of bytes transferred.

> **K230 limitation:** Configure the bus through the constructor. Calling `init()`, `start()`, or `stop()` raises `OSError("I2C operation not supported")`.
