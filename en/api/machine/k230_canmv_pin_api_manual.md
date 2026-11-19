# General-Purpose Input/Output (machine.Pin) API Reference

## Overview

The K230 chip contains 64 GPIO (General Purpose Input/Output) pins internally, each of which can be configured as input or output mode, and supports pull-up/pull-down resistor configuration and drive capability settings. These pins can be flexibly used in various digital input and output scenarios.

## API Reference

The `Pin` class is located in the `machine` module and is used to control the GPIO pins of the K230 chip.

**Example**

```python
from machine import Pin

# Configure pin 2 as output mode, with no pull-up or pull-down, and drive capability of 7
pin = Pin(2, Pin.OUT, pull=Pin.PULL_NONE, drive=7)

# Set pin 2 to output high level
pin.value(1)

# Set pin 2 to output low level
pin.value(0)
```

### Constructor

**Syntax**

```python
pin = Pin(index, mode, pull=Pin.PULL_NONE, value = -1, drive=7, alt = -1)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `index` | pin number, range [0, 63] |
| `mode` | pin mode, supporting input mode or output mode |
| `pull` | Up pull-down configuration (optional), default to `Pin.PULL_NONE` |
| `drive` | Driver Capabilities Configuration (optional), default value 7 |
| `value` | Set pin default output value |
| `alt` | Not currently used |

### init

**Description**

Used to initialize the pin's mode, pull-up/pull-down configuration, and drive capability.

**Syntax**

```python
Pin.init(mode, pull=Pin.PULL_NONE, drive=7)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `mode` | pin mode (input or output) |
| `pull` | Up pull-down configuration (optional), default is `Pin.PULL_NONE` |
| `drive` | Driver (optional), default 7 |

**Return Value**

None.

### value

**Description**

Get the input level value of the pin or set the output level of the pin.

**Syntax**

```python
Pin.value([value])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `value` | Output value (optional), if this parameter is passed, sets the pin output as the specified value. Returns the current input level value of the pin if no reference is given. |

**Return Value**

Returns empty or the current input level value of the pin.

### mode

**Description**

Get or set the pin mode.

**Syntax**

```python
Pin.mode([mode])
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `mode` | pin mode (input or output), if no argument is passed, returns the current pin mode |

**Return Value**

Returns empty or the current pin mode.

### pull

**Description**

Get or set the pin's pull-up/pull-down configuration.

**Syntax**

```python
Pin.pull([pull])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `pull` | Pull-up/pull-down configuration (optional); if no argument is passed, returns the current pull-up/pull-down configuration |

**Return Value**

Returns empty or the current pull-up/pull-down configuration of the pin.

### drive

**Description**

Get or set the pin's drive capability.

**Syntax**

```python
Pin.drive([drive])
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `drive` | Drive capability (optional); if no argument is provided, returns the current drive capability |

**Return Value**

Returns empty or the current drive capability of the pin.

### on

**Description**

Set the pin output to high level.

**Syntax**

```python
Pin.on()
```

**Parameters**

None.

**Return Value**

None.

### off

**Description**

Set the pin output to low level.

**Syntax**

```python
Pin.off()
```

**Parameters**

None.

**Return Value**

None.

### high

**Description**

Set the pin output to high level.

**Syntax**

```python
Pin.high()
```

**Parameters**

None.

**Return Value**

None.

### low

**Description**

Set the pin output to low level.

**Syntax**

```python
Pin.low()
```

**Parameters**

None.

**Return Value**

None.

### irq

**Description**

Enable the IO interrupt function

- `handler`: Callback function, must be set
- `trigger`: Trigger mode
- `priority`: Not supported
- `wake`: Not supported
- `hard`: Not supported
- `debounce`: For high level and low level triggers, the minimum trigger interval, in `ms`, minimum value is `5`

**Syntax**

```python
Pin.irq(handler=None, trigger=Pin.IRQ_FALLING | Pin.IRQ_RISING, *, priority=1, wake=None, hard=False, debounce = 10)
```

**Return Value**

mq_irq object

## Constant Definitions

### Mode

- Pin.IN: Input mode
- Pin.OUT: Output mode

### Pull-up/Pull-down Mode

- PULL_NONE: Disable pull-up/pull-down
- PULL_UP: Enable pull-up
- PULL_DOWN: Enable pull-down

### Interrupt Trigger Mode

- IRQ_FALLING: Falling edge trigger
- IRQ_RISING: Rising edge trigger
- IRQ_LOW_LEVEL: Low level trigger
- IRQ_HIGH_LEVEL: High level trigger
- IRQ_BOTH: Edge trigger

### Drive Strength

For the specific current output capability corresponding to each configuration, refer to [fpioa](./k230_canmv_fpioa_api_manual.md#io-configuration)

- DRIVE_0
- DRIVE_1
- DRIVE_2
- DRIVE_3
- DRIVE_4
- DRIVE_5
- DRIVE_6
- DRIVE_7
- DRIVE_8
- DRIVE_9
- DRIVE_10
- DRIVE_11
- DRIVE_12
- DRIVE_13
- DRIVE_14
- DRIVE_15
