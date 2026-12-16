# Hardware Control (machine) API Reference

## Overview

The `machine` module contains functionality related to specific hardware boards. Most of the functionality in this module allows direct and unrestricted access to and control of hardware components on the system. Improper use may cause motherboard failure, freezing, or crashes, and in extreme cases, hardware damage.

## API Reference

### reset

**Description**

Immediately resets the SoC (System-on-Chip).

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

Enters the bootloader.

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

Copies a specified amount of data from a source memory address to a destination memory address.

**Syntax**

```python
machine.mem_copy(dst, src, size)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `dst` | Destination address |
| `src` | Source address |
| `size` | Number of bytes to copy |

**Return Value**

None.

### temperature

**Description**

Gets the result from the chip's internal temperature sensor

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

Gets the chip `ID`

**Syntax**

```python
chipid = machine.chipid()
```

**Parameters**

None.

**Return Value**

`bytearray` of length `32`

### dht_readinto

```python
buf = bytearray(5)
machine.dht_readinto(pin, buf)
```

Reads 5 bytes of raw data from the `Pin` object connected to the DHT data line and writes them to the writable buffer `buf`. Returns `None` on success without validating the data. Raises `ValueError` if the buffer is smaller than 5 bytes, and `OSError` if the wait for a sensor response times out.

### bitstream

```python
machine.bitstream(pin, 0, (t0h, t0l, t1h, t1l), data)
```

Sends the byte buffer `data` through the specified pin and returns `None`. The second parameter specifies the encoding method, for which only `0` is currently supported. The timing tuple specifies the high- and low-level durations for sending bit 0 and bit 1, respectively, in nanoseconds. All four parameters are passed positionally.

### LSM6DSM

```python
sensor = machine.LSM6DSM(machine.LSM6DSM.ACCE)
```

`machine.LSM6DSM(type)` opens a registered sensor device on the board. `type` can be `LSM6DSM.ACCE` (acceleration), `LSM6DSM.GYRO` (angular velocity), `LSM6DSM.TEMP` (temperature), or `LSM6DSM.STEP` (step count). The corresponding string, `"acce"`, `"gyro"`, `"temp"`, or `"step"`, can also be passed.

Use `sensor.read()` to read data and `sensor.deinit()` to close the device. The constructor raises `RuntimeError` if the device does not exist or cannot be opened.

### ENCODER

```python
enc = machine.ENCODER(id, pin_clk, pin_dt, pin_sw=-1)
```

Available only when `CONFIG_ENABLE_ROTARY_ENCODER` is enabled in the firmware. `id` is the encoder number, while `pin_clk`, `pin_dt`, and the optional `pin_sw` are integer pin numbers. Omit `pin_sw` when no push button is connected.

`enc.read()` or `enc.read(timeout_ms)` returns an event object, or `None` if no event is read. Use the event's `delta` and `total_count` fields to obtain the increment and cumulative count. Use `enc.reset()` to reset the count. See the [rotary encoder example](../../example/peripheral/rotary_encoder.md) for details.
