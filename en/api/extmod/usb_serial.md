# USB Serial (usb.Serial) API Reference

## Overview

The USB Serial module provides functionality for data communication over a USB serial port. This module implements the standard stream protocol interface and supports read and write operations.

This module supports communication with 4G modules via AT commands.

## API Reference

The Serial class belongs to the usb module.

### Constructor

#### Serial

**Description**

Creates a USB Serial object.

**Syntax**

```python
Serial(path, timeout_ms=300)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `path` | Type or constraint: str. Serial device path |
| `timeout_ms` | Type or constraint: int. Read and write timeout in milliseconds, defaulting to 300ms |

**Return Value**

USB Serial object

**Example**

```python
from usb import Serial

# Create a USB Serial object
serial = Serial("/dev/ttyUSB1", timeout_ms=300)
```

### Methods

#### open

**Description**

Opens the USB serial device.

**Syntax**

```python
serial.open([path])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `path` | Type or constraint: str, optional. If provided, this path will be used instead of the path specified in the constructor |

**Return Value**

- `True`: Opened successfully
- `False`: Failed to open

**Example**

```python
serial.open()  # Use the path specified in the constructor
serial.open("/dev/ttyUSB2")  # Use a new path
```

#### close

**Description**

Closes the USB serial device.

**Syntax**

```python
serial.close()
```

**Example**

```python
serial.close()
```

#### read

**Description**

Reads data from the serial port.

**Syntax**

```python
read(size)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `size` | Type or constraint: int. Number of bytes to read |

**Return Value**

The data read (bytes type)

#### readinto

**Description**

Reads data into a buffer.

**Syntax**

```python
readinto(buf)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `buf` | Type or constraint: bytearray. Destination buffer |

**Return Value**

The actual number of bytes read

#### readline

**Description**

Reads a line of data until a newline character or timeout is encountered.

**Syntax**

```python
readline()
```

**Return Value**

The line data read (bytes type)

#### write

**Description**

Writes data to the serial port.

**Syntax**

```python
write(buf)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `buf` | Type or constraint: bytes/bytearray. Data to write |

**Return Value**

The actual number of bytes written

### Properties

#### path

**Description**

Gets or sets the serial device path.

**Syntax**

```python
serial.path
```

**Example**

```python
print(serial.path)  # Get the current path
serial.path = "/dev/ttyUSB1"  # Set a new path
```

#### timeout_ms

**Description**

Gets or sets the read/write timeout in milliseconds.

**Syntax**

```python
serial.timeout_ms
```

**Example**

```python
print(serial.timeout_ms)  # Get the current timeout
serial.timeout_ms = 1000  # Set the timeout to 1 second
```

### Stream Protocol Support

The USB Serial object implements the standard stream protocol and can be used directly wherever a stream object is required.

**Example**

```python
# Read one line of data using the readline() method
line = serial.readline()

# Write data using the write() method
serial.write(b"Hello World\n")
```

## Notes

1. The `close()` method is automatically called to close the serial port when the object is destroyed
1. All read and write operations are controlled by the `timeout_ms` parameter
1. If the serial port is not open, calling a read or write method raises an OSError exception
1. The device path must be specified during construction, for example `"/dev/ttyUSB1"`; please modify it according to the actual device
