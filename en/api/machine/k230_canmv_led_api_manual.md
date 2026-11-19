# RGB LED Strip (neopixel.NeoPixel) API Reference

## Overview

This module is an upgraded version of the original machine.LED.

The `neopixel` module is used to drive RGB LED strips based on **WS2812 / WS2812B** (also known as NeoPixel) chips. These strips communicate serially through a single data line and feature color control and daisy-chaining, making them widely used for decorative lighting, status indication, and other applications.

This module supports RGB or RGBW types, with each pixel occupying 3 or 4 bytes, and provides a buffer-based operation interface for convenient batch updates.

CanMV K230 currently supports driving WS2812 LEDs using GPIO.

```{attention}
Because GPIO is currently used to generate the timing for driving WS2812, interrupts must be disabled while data is being sent. Therefore, when controlling a large number of LEDs, the operation of other modules may be affected. Please choose the number of LEDs appropriately.
```

## API Reference

### NeoPixel Class

#### Example Code

```python
from machine import Pin
import neopixel
import time

# Define the strip data pin and number of LEDs
NEO_PIN = 42
NUM_PIXELS = 8

# Initialize the strip object
np = neopixel.NeoPixel(Pin(NEO_PIN), NUM_PIXELS)

# Set the first LED to red, the second to green, and the third to blue
np[0] = (255, 0, 0)
np[1] = (0, 255, 0)
np[2] = (0, 0, 255)

# Write data (write() must be called for it to take effect)
np.write()

# Turn off all LEDs
np.fill((0, 0, 0))
np.write()
```

#### Constructor

**Syntax**

```python
neopixel.NeoPixel(pin, n, bpp=3, timing=1)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `pin` | The data pin used to control the WS2812 LED strip. The type is a `machine.Pin` object. |
| `n` | The number of LEDs. |
| `bpp` | The number of bytes per pixel. 3 indicates RGB, 4 indicates RGBW, and the default is 3. |
| `timing` | The transmission timing configuration. It is usually 1 (WS2812). If it is 0, it is used for WS2811/800kHz mode. |

#### getitem / setitem Subscript Operations

```python
np[i] = (r, g, b)
color = np[i]
```

**Description**

Access or set the color of the `i`th LED by index. The color is a tuple `(r, g, b)` (or `(r, g, b, w)`, depending on `bpp`).

#### write() Method

```python
np.write()
```

**Description**

Writes the current color buffer to the LED strip. **This method must be called for the LED colors to be updated**.

#### fill() Method

```python
np.fill((r, g, b))
```

**Description**

Sets all LEDs to the same color. The color format is the same as `__setitem__`.

#### len() Method

```python
length = len(np)
```

**Description**

Gets the number of LEDs in the current LED strip object.

## Notes

- Before use, make sure the data pin is properly connected and configured as an output.
- For long LED strips (e.g., >30 LEDs), it is recommended to use an external power supply and add a 330Ω resistor to the data line for protection.
- Interrupts are disabled during data transmission to prevent timing errors.

## Advanced Example: Rainbow Animation

```python
import time
import neopixel
from machine import Pin

np = neopixel.NeoPixel(Pin(42), 10)

def wheel(pos):
    if pos < 85:
        return (pos * 3, 255 - pos * 3, 0)
    elif pos < 170:
        pos -= 85
        return (255 - pos * 3, 0, pos * 3)
    else:
        pos -= 170
        return (0, pos * 3, 255 - pos * 3)

while True:
    for j in range(256):
        for i in range(len(np)):
            np[i] = wheel((i * 10 + j) % 256)
        np.write()
        time.sleep_ms(20)
```
