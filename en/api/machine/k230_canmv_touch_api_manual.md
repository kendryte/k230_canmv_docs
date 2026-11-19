# Touch Input (machine.TOUCH) API Reference

## Overview

The touch module is based on RTT's touch framework, supporting single-point and multi-point capacitive touch screens as well as resistive touch screens.

## API Reference

The TOUCH class is located under the `machine` module.

**Example**

```python
from machine import TOUCH

# Instantiate TOUCH device 0 (system default touch)
tp = TOUCH(0)
# Retrieve TOUCH data (returns a tuple, with each element being a TOUCH_INFO object)
p = tp.read()
print(p)
# Print touch point coordinates
# print(p[0].x)
# print(p[0].y)
# print(p[0].event)
```

### Constructor

**Syntax**

```python
# System default touch
touch = TOUCH(dev)

# Custom touch device (dev != 0, need to specify i2c, resolution, etc.)
touch = TOUCH(dev, i2c=my_i2c, range_x=800, range_y=480, rotate=TOUCH.ROTATE_0)
```

**Parameters**

- `dev`: Touch device number 0 is system default and non-0 is custom equipment.
- `rotate`: Coordinate rotation, see [Constants](#constants), default -1 (use device default).
- `range_x`, `range_y`: Only valid for custom devices, specifies touch screen resolution.
- `i2c`: Only valid for custom devices, I2C bus object, required.
- `rst`, `int`: Only valid for custom devices, reset/interrupt pin objects, optional.
- Other parameters (such as type, slave_addr) are deprecated.

### read

**Description**

Get touch data.

**Syntax**

```python
TOUCH.read([count])
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `count` | Maximum number of touch points read, range [1, maximum support], default 1 |

**Return Value**

Returns touch-point data as a tuple of `TOUCH_INFO` instances.

### deinit

**Description**

Release TOUCH resources.

**Syntax**

```python
TOUCH.deinit()
```

**Parameters**

None.

**Return Value**

None.

## TOUCH_INFO Class

The TOUCH_INFO class is used to store information about touch points. Users can access it through the relevant read-only properties:

- `event`: Event code, see [Constants](#constants)
- `track_id`: Touch point ID, used for multi-touch.
- `width`: Touch point width.
- `x`: The x coordinate of the touch point.
- `y`: The y coordinate of the touch point.
- `timestamp`: Touch point timestamp.

<a id="constants"></a>

## Constants

### Touch Events

- `TOUCH.EVENT_NONE`: No event
- `TOUCH.EVENT_UP`: Lift up
- `TOUCH.EVENT_DOWN`: Press down
- `TOUCH.EVENT_MOVE`: Move

### Coordinate Rotation

- `TOUCH.ROTATE_0`: No rotation
- `TOUCH.ROTATE_90`: Rotate 90 degrees
- `TOUCH.ROTATE_180`: Rotate 180 degrees
- `TOUCH.ROTATE_270`: Rotate 270 degrees
- `TOUCH.ROTATE_SWAP_XY`: Swap XY

### Touch Types (Kept for compatibility, actual values are all 0)

- `TOUCH.TYPE_CST226SE`
- `TOUCH.TYPE_CST328`
- `TOUCH.TYPE_GT911`
