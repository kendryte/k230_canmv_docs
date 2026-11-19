# Serial Periodic Transmission (`uart_periodic_tx`) API Reference

## Overview

`uart_periodic_tx` is an optional native module that periodically transmits prepared complete UART frames using a hardware timer and can also request immediate transmission when a new frame is published. The timer callback only performs native UART write operations; it does not execute Python code or allocate GC memory in the callback.

It is suitable for scenarios requiring stable periodic transmission of data frames of varying lengths, such as sending a status frame every 50 ms. The application calls `update()` in a normal Python context to publish the next frame; the data length may differ with each publication, but must not exceed the `max_len` set during construction.

```{note}
This module is a UART periodic transmitter, not a general-purpose hardware timer task framework. It cannot schedule arbitrary Python functions in the timer, nor can it be used directly for network, SPI, or I2C transmission. The three internal buffers are used to prevent updates and transmissions from overwriting each other and do not constitute a FIFO queue; the module only guarantees transmission of the most recently published data, and rapid consecutive calls to `update()` may cause unsent old data to be replaced by new data.
```

## Enabling the Module

This feature is disabled by default. Before compiling the firmware, run the configuration command corresponding to the build environment in the source root directory:

```bash
# When using k230-builder
k230 make menuconfig

# When compiling directly on the local machine
make menuconfig
```

Enable the following option and recompile the firmware:

```text
CanMV Micropython Components Configurations
    Enable UART periodic TX module
```

Importing the module in firmware where this option is not enabled will result in an `ImportError`.

## Importing the Module

```python
from machine import FPIOA, UART
from uart_periodic_tx import UARTPeriodicTx
```

## Quick Start

The following example maps the TX of UART3 to IO50 and sends one frame every 50 ms. Select a UART and pins that are not occupied by the REPL or other system functions according to the development board and board-level configuration.

```python
from machine import FPIOA, UART
from uart_periodic_tx import UARTPeriodicTx
import time

fpioa = FPIOA()
fpioa.set_function(50, FPIOA.UART3_TXD)

tx = UARTPeriodicTx(
    UART.UART3,
    0,
    50,
    max_len=64,
    baudrate=115200,
    bits=UART.EIGHTBITS,
    parity=UART.PARITY_NONE,
    stop=UART.STOPBITS_ONE,
    repeat_last=True,
)

try:
    tx.update(b"\x01\x02\x03")
    tx.start()

    time.sleep_ms(1000)
    sent_now = tx.update(b"\x10\x20\x30\x40\x50", send_now=True)
    print("immediate submitted:", sent_now)
    print("latest packet submitted:", tx.is_sent())
    time.sleep_ms(1000)
finally:
    tx.deinit()
```

The FPIOA UART TX pin mapping must be completed before calling `start()`. In the example above, the two publications contain 3 bytes and 5 bytes of data, respectively. `update()` copies the supplied buffer, so modifying the original `bytearray` after the call returns will not modify the published frame.

## API Reference

### UARTPeriodicTx Class

#### Constructor

**Description**

Creates a periodic transmitter. The constructor allocates three transmission buffers, but does not claim the UART or hardware timer until `start()` is called.

**Syntax**

```python
UARTPeriodicTx(
    uart_id,
    timer_id,
    period=50,
    *,
    max_len=64,
    baudrate=115200,
    bits=UART.EIGHTBITS,
    parity=UART.PARITY_NONE,
    stop=UART.STOPBITS_ONE,
    repeat_last=True,
)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `uart_id` | UART hardware number, such as `UART.UART3`. The value passed is the number rather than a `machine.UART` object. The UART must be available and its TX pin must be properly multiplexed |
| `timer_id` | Hardware timer number. The software timer number `-1` cannot be used. The current K230 timer numbers range from `0` to `5` |
| `period` | Transmission period in ms, default `50`, minimum `1` |
| `max_len` | Maximum frame length, default `64`, range `1` to `4096` bytes. The module allocates three buffers for this capacity |
| `baudrate` | UART baud rate, default `115200` |
| `bits` | Number of data bits, using the same constants as `machine.UART`, such as `UART.EIGHTBITS`. Supports 5 to 9 bits |
| `parity` | Parity mode, such as `UART.PARITY_NONE`, `UART.PARITY_ODD`, or `UART.PARITY_EVEN` |
| `stop` | Number of stop bits, such as `UART.STOPBITS_ONE` or `UART.STOPBITS_TWO` |
| `repeat_last` | Whether to repeatedly transmit the last frame when there is no new `update()`, default `True`. When set to `False`, each non-empty frame from a successful `update()` is transmitted only once after being completely written to the UART; subsequent timer triggers are skipped until a new `update()` occurs |

`period` may be passed as the third positional argument; all other UART configuration parameters must be passed as keyword arguments.

#### update

**Description**

Copies and publishes one frame of complete data. By default, it is transmitted by the hardware timer on a subsequent trigger; when `send_now=True` is set, an immediate attempt is also made to transmit the frame after publication.

**Syntax**

```python
tx.update(data, send_now=False)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `data` | Type: buffer object; for example, `bytes`, `bytearray`, or `memoryview`. A different length may be used for each call, and the length must not exceed `max_len`. Empty data may be published but will not be transmitted |
| `send_now` | Type: `bool`; keyword-only parameter indicating whether to immediately attempt transmission after publication, default `False`. When set to `True`, the transmitter must already have been started with `start()` |

**Return Value**

`bool`

- When `send_now=False`, returns `False`, indicating that no immediate transmission was performed; this return value does not mean that the frame will not be transmitted by a subsequent timer.
- When `send_now=True`, returns `True` if the newly published frame was completely written to the UART. If the UART is busy, a short write occurs, or a write error occurs, returns `False`; the data remains the most recently published frame, and the timer may attempt to transmit it again subsequently.

**Exceptions**

- `ValueError`: The object has been deinitialized, or the data length exceeds `max_len`.
- `RuntimeError`: `send_now=True` was set, but the transmitter has not been started or has already been stopped.
- `OSError(EBUSY)`: All three buffers are temporarily unwritable. You may retry later in a normal Python context; do not call this method from a `machine.Timer` callback.

`update()` does not wait for the UART to complete transmission on the wire, nor does it guarantee that the new frame will appear exactly on the next hardware trigger. If the transmission path has already taken the current buffer, the new frame takes effect on a subsequent trigger. When `repeat_last=True`, the timer continuously transmits the most recently successfully published complete frame; when `repeat_last=False`, that frame waits for the next `update()` after being completely written once.

When `repeat_last=True` is used together with `send_now=True`, the new frame is transmitted immediately, and the timer continues to repeat the most recent frame on every periodic trigger. If you want each update to be transmitted only once and want the timer to retry when immediate transmission fails, use `repeat_last=False`.

#### start

**Description**

Claims the hardware timer and UART and begins periodic transmission. At least one successful call to `update()` should occur before calling this method; otherwise, timer triggers will be recorded as skipped transmissions.

The same `timer_id` cannot be used by `machine.Timer` or another `UARTPeriodicTx` simultaneously. Resource conflicts raise `OSError(EBUSY)`.

**Syntax**

```python
tx.start()
```

#### stop

**Description**

Stops periodic transmission and releases the runtime resources of the hardware timer and UART, but retains the object and allocated transmission buffers. `start()` may subsequently be called again.

**Syntax**

```python
tx.stop()
```

#### deinit

**Description**

Stops transmission and releases all native resources and buffers. The object cannot be used again after this call. It is recommended to call this method in a `try` / `finally` block to ensure that the hardware timer is released even on exceptional paths.

**Syntax**

```python
tx.deinit()
```

#### active

**Description**

Returns a Boolean value indicating whether the hardware timer is running.

**Syntax**

```python
tx.active()
```

#### is_sent

**Description**

Returns whether the most recently published non-empty frame has been successfully and completely written to the UART at least once:

- Returns `False` after the object is created and before the first successful transmission.
- Returns `False` while a newly published frame has not yet been transmitted.
- Returns `True` after an immediate or timer-based transmission has been completely written.
- Returns `False` after empty data is published.

This state corresponds to the UART driver's `write()` having accepted the complete frame. It does not indicate that the final bit has left the TX pin, nor that the receiver has received or acknowledged the frame. Calling this method after `deinit()` raises `ValueError`.

**Syntax**

```python
tx.is_sent()
```

#### last_error

**Syntax**

```python
tx.last_error()
```

**Return Value**

`int`

Returns the `errno` saved when the most recent UART `write()` returned a negative value. Returns `0` if no write error has occurred; a subsequent successful write does not clear an already recorded error code. A short write is not a negative-value error and does not update this error code; check the `short_write` count returned by `stats()` instead.

Printing logs or raising Python exceptions is not safe in a hardware timer callback, so the module atomically records the error code for ordinary Python code to query by calling this method.

#### stats

**Description**

Returns a tuple of cumulative statistics:

| Return Value | Description |
| --- | --- |
| `sent` | Number of times a UART write returned the complete frame length, including timer-based transmissions, immediate transmissions, and repeated transmissions when `repeat_last=True`. |
| `short_write` | Number of times the UART wrote only part of a frame. |
| `errors` | Number of times a UART write returned a negative value. Call `last_error()` to query the `errno` of the most recent error. |
| `skipped` | Number of transmission attempts for which no UART write was performed, such as when the UART is busy, no transmittable frame has yet been published, or there is no new data when `repeat_last=False`. This value counts both skipped timer triggers and immediate transmission attempts that were not performed because the UART was busy. |

The statistics accumulate over the lifetime of the object and are not cleared by `stop()` or a subsequent `start()`.

**Syntax**

```python
sent, short_write, errors, skipped = tx.stats()
```

## Resources and Timing Constraints

- `UARTPeriodicTx` holds the native UART driver used for transmission. During operation, do not send data through the same UART via `machine.UART.write()`, and do not reconfigure or release the same UART.
- Multiple `UARTPeriodicTx` instances may use the same UART, but the UART configurations must be exactly identical. If two transmission times overlap, one trigger will be skipped and counted in `skipped`. When predictable timing is required, create only one periodic transmitter for each UART.
- Timer triggers are driven by a hardware timer, avoiding transmission trigger delays caused by the Python VM, GC, and Python callbacks. Actual completion of a frame on the wire is still affected by the baud rate, frame length, and UART driver state.
- The serial transmission time of a frame should be significantly less than `period`. If the frame is too long, the baud rate is too low, or the UART is busy, `short_write`, `errors`, or `skipped` may occur.
- When `repeat_last=True`, a logic analyzer will see the most recently successfully updated frame being transmitted continuously. When `repeat_last=False`, each successful `update()` generates at most one complete frame transmission; a trigger with no new data is counted in `skipped`.
- `send_now=True` only initiates one immediate write attempt and does not pause or realign the hardware timer. When the immediate transmission time is close to a timer trigger, two frames may appear consecutively on the wire.

See [UARTPeriodicTx Hardware Timer Transmission](../../example/peripheral/uart_periodic_tx.md) for a complete loopback validation example.
