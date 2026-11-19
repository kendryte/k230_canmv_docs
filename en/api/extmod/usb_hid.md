# USB Input Devices (`usb.Keyboard/Mouse/Touch`) API Reference

## Overview

The `usb` module provides 3 USB HID input classes:

- `Keyboard`
- `Mouse`
- `Touch`

These classes are based on the system input HAL wrapper and support:

- Automatically finding and opening HID nodes by device type
- Opening a specific node by specifying a path
- Timed reads
- Automatic reconnection after the device is unplugged
- Keyboard character parsing and modifier key state tracking

## Import

```python
from usb import Keyboard, Mouse, Touch
```

## API Reference

### Common Constructor

#### Keyboard

**Syntax**

```python
Keyboard(path=None, timeout_ms=300, auto_reconnect=True)
```

#### Mouse

**Syntax**

```python
Mouse(path=None, timeout_ms=300, auto_reconnect=True)
```

#### Touch

**Description**

Creates the corresponding USB HID object.

**Syntax**

```python
Touch(path=None, timeout_ms=300, auto_reconnect=True)
```

**Parameters**

- `path`: Optional, device node path, e.g. `"/dev/hidk0"`
- `timeout_ms`: Default timeout in milliseconds
- `auto_reconnect`: Whether to reconnect automatically after the device is disconnected; defaults to `True`

If `path` is not provided, the object automatically finds the first matching device by type.

### General Methods

#### open

**Description**

Opens the HID device.

**Syntax**

```python
open([path])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `path` | Optional; when supplied, overrides the current object path |

**Return Value**

- `True`: Successfully opened

**Exceptions**

- Raises `OSError` on failure

#### close

**Description**

Closes the current device and releases the handle.

After closing, the object can still call `open()` or `reconnect()` again.

**Syntax**

```python
close()
```

#### is_open

**Description**

Returns whether the device instance is currently held.

**Syntax**

```python
is_open()
```

**Return Value**

- `True`: Opened
- `False`: Not opened

#### poll

**Description**

Waits for HID input events.

**Syntax**

```python
poll([timeout_ms])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `timeout_ms` | Optional; overrides the object's default timeout |

**Return Value**

- `True`: Data is available to read
- `False`: Timed out

If `auto_reconnect=True` is enabled, the device will attempt to reconnect automatically after disconnection instead of failing immediately.

#### info

**Description**

Queries the current device information.

**Syntax**

```python
info()
```

**Return Value**

Returns a `dict` containing the following fields:

- `kind`: Device type, a string such as `"keyboard"`
- `name`: Device name
- `path`: Current device path
- `ev_bits`: Event type bitmap
- `key_bits`: Key capability bitmap
- `rel_bits`: Relative coordinate capability bitmap
- `abs_bits`: Absolute coordinate capability bitmap
- `auto_reconnect`: Whether automatic reconnection is currently enabled

**Example**

```python
from usb import Keyboard

kbd = Keyboard(auto_reconnect=True)
kbd.open()
print(kbd.info())
```

#### reconnect

**Description**

Immediately attempts to reconnect to the current HID device.

If the object was created using automatic type matching, it will search for another device of the same type; if the object was created with an explicit `path`, it will attempt to reopen the same path.

**Syntax**

```python
reconnect()
```

### Keyboard Class

#### read

**Description**

Reads a frame of keyboard events.

**Syntax**

```python
read([timeout_ms])
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `timeout_ms` | Optional; overrides the object's default timeout in milliseconds |

**Return Value**

- Returns `dict` on success
- Returns `None` on timeout

The returned dictionary contains the following fields:

- `events`: Event tuples, with each element in the form `(keycode, value)`
- `count`: Number of key-value pairs in this frame
- `complete`: Whether an end-of-frame synchronization event was encountered
- `chars`: Tuple of parsed character encodings, e.g., `(97, 98)`
- `text`: Parsed byte string, e.g., `b"ab"`
- `shift`: Current Shift state
- `ctrl`: Current Ctrl state
- `alt`: Current Alt state
- `meta`: Current Meta/Win state
- `caps_lock`: Current Caps Lock state

**Event Value Constants:**

- `Keyboard.VALUE_RELEASED`
- `Keyboard.VALUE_PRESSED`
- `Keyboard.VALUE_REPEAT`

**Example**

```python
from usb import Keyboard

kbd = Keyboard(timeout_ms=1000, auto_reconnect=True)
kbd.open()

while True:
    frame = kbd.read(1000)
    if not frame:
        continue

    print(frame["events"])
    print(frame["text"])
```

#### Keyboard Character Parsing

`Keyboard.read()` parses characters based on the current modifier key state and supports:

- Regular letter and number keys
- `Shift` case switching
- `Caps Lock` case switching
- `Ctrl + A` through `Ctrl + Z`
- Common symbol keys, such as `-=[]\\;',./`

If you only care about raw key presses, use the `events` field.

### Mouse Class

#### read

**Description**

Reads one frame of mouse data.

**Syntax**

```python
read([timeout_ms])
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `timeout_ms` | Optional. Overrides the object's default timeout, in milliseconds |

**Return Value**

- Returns `dict` on success
- Returns `None` on timeout

The returned dictionary contains the following fields:

- `kind`
- `complete`
- `has_rel`
- `has_abs`
- `touch_seen`
- `touch_down`
- `rel_x`
- `rel_y`
- `wheel`
- `hwheel`
- `abs_x`
- `abs_y`
- `pressure`
- `buttons`
- `pressed_mask`
- `released_mask`

**Button Bit Constants:**

- `Mouse.BTN_LEFT_MASK`
- `Mouse.BTN_RIGHT_MASK`
- `Mouse.BTN_MIDDLE_MASK`
- `Mouse.BTN_TOUCH_MASK`

**Example**

```python
from usb import Mouse

mouse = Mouse(timeout_ms=1000, auto_reconnect=True)
mouse.open()

while True:
    frame = mouse.read(1000)
    if frame:
        print(frame)
```

### Touch Class

#### read

**Description**

Reads one frame of USB touch input.

**Syntax**

```python
read([timeout_ms])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `timeout_ms` | Optional; overrides the object's default timeout, in milliseconds |

The return structure is similar to `Mouse.read()`, but the following fields are more commonly used:

- `has_abs`
- `abs_x`
- `abs_y`
- `pressure`
- `touch_seen`
- `touch_down`
- `buttons`

**Example**

```python
from usb import Touch

tp = Touch(timeout_ms=1000, auto_reconnect=True)
tp.open()

while True:
    frame = tp.read(1000)
    if frame:
        print(frame["touch_down"], frame["abs_x"], frame["abs_y"])
```

### Properties

All HID objects support reading and writing the following properties:

- `path`
- `timeout_ms`
- `auto_reconnect`

**Example**

```python
from usb import Keyboard

kbd = Keyboard()
print(kbd.timeout_ms)
kbd.timeout_ms = 1000
kbd.auto_reconnect = True
```

## FAQ

### What happens to read() / poll() after the device is unplugged?

If `auto_reconnect=True`, the object checks the device status during timeout polling and attempts to reconnect automatically; it can continue working after the same type of device is plugged back in.

### Why is text bytes rather than str?

This field directly represents the raw ASCII result and is more suitable for use in serial terminals, protocol processing, and low-level event streams; if a string is needed, you can manually `decode()` it.

### Why are chars sometimes empty while events are not?

This is because some events are modifier keys, function keys, or navigation keys. They appear in `events` but do not generate printable characters.

## Related Documentation

- [USB HID Example](../../example/peripheral/usb_hid.md)
