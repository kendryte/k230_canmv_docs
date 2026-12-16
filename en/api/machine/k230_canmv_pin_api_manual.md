# General-Purpose Input/Output (machine.Pin) API Reference

## Overview

The K230 chip contains 64 GPIO (general-purpose input/output) pins. Each pin can be configured for input or output mode and supports pull-up/pull-down resistor configuration and drive capability settings. These pins can be flexibly used for various digital input/output scenarios.

## API Reference

The `Pin` class is located in the `machine` module and is used to control the GPIO pins of the K230 chip.

**Example**

```python
from machine import Pin

# Configure pin 2 for output mode, with no pull-up/pull-down and drive capability of 7
pin = Pin(2, Pin.OUT, pull=Pin.PULL_NONE, drive=7)

# Set pin 2 to output a high level
pin.value(1)

# Set pin 2 to output a low level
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
| `index` | Pin number, ranging from [0, 63] |
| `mode` | Pin mode; input mode or output mode is supported |
| `pull` | Pull-up/pull-down configuration (optional); defaults to `Pin.PULL_NONE` |
| `drive` | Drive capability configuration (optional); defaults to 7 |
| `value` | Sets the pin's default output value |
| `alt` | Currently unused |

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
| `mode` | Pin mode (input or output) |
| `pull` | Pull-up/pull-down configuration (optional); defaults to `Pin.PULL_NONE` |
| `drive` | Drive capability (optional); defaults to 7 |

**Return Value**

None.

### value

**Description**

Gets the pin's input level or sets the pin's output level.

**Syntax**

```python
Pin.value([value])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `value` | Output value (optional). If this parameter is passed, the pin output is set to the specified value. If no argument is passed, the pin's current input level is returned |

**Return Value**

Returns nothing or the pin's current input level.

### mode

**Description**

Gets or sets the pin's mode.

**Syntax**

```python
Pin.mode([mode])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `mode` | Pin mode (input or output). If no argument is passed, the pin's current mode is returned |

**Return Value**

Returns nothing or the pin's current mode.

### pull

**Description**

Gets or sets the pin's pull-up/pull-down configuration.

**Syntax**

```python
Pin.pull([pull])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `pull` | Pull-up/pull-down configuration (optional). If no argument is passed, the current pull-up/pull-down configuration is returned |

**Return Value**

Returns nothing or the pin's current pull-up/pull-down configuration.

### drive

**Description**

Gets or sets the pin's drive capability.

**Syntax**

```python
Pin.drive([drive])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `drive` | Drive capability (optional). If no argument is passed, the current drive capability is returned |

**Return Value**

Returns nothing or the pin's current drive capability.

### on

**Description**

Sets the pin output to a high level.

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

Sets the pin output to a low level.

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

Sets the pin output to a high level.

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

Sets the pin output to a low level.

**Syntax**

```python
Pin.low()
```

**Parameters**

None.

**Return Value**

None.

### toggle

**Description**

Inverts the pin's output level. If the pin is currently at a high level, it is set to a low level; if it is at a low level, it is set to a high level.

**Syntax**

```python
pin.toggle()
```

**Parameters**

None.

**Return Value**

Returns `True` on success and `False` on failure.

### irq

**Description**

Enables the IO interrupt function.

- `handler`: Callback function; must be set
- `trigger`: Trigger mode
- `priority`: Not supported
- `wake`: Not supported
- `hard`: Not supported
- `debounce`: Minimum trigger interval for high-level and low-level triggers, in `ms`; minimum value is `5`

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

### Pull-up/Pull-down Modes

- PULL_NONE: Disable pull-up/pull-down
- PULL_UP: Enable pull-up
- PULL_DOWN: Enable pull-down

### Interrupt Trigger Modes

- IRQ_FALLING: Falling-edge trigger
- IRQ_RISING: Rising-edge trigger
- IRQ_LOW_LEVEL: Low-level trigger
- IRQ_HIGH_LEVEL: High-level trigger
- IRQ_BOTH: Edge trigger

### Drive Capability

For the current output capabilities corresponding to specific configurations, see [fpioa](./k230_canmv_fpioa_api_manual.md#io-configuration)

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
