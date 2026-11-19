# SPI Display (machine.SPI_LCD) API Reference

## Overview

The `SPI_LCD` module provides interfaces for interacting with LCD displays via the SPI bus, including screen initialization, drawing, text display, and other operations.

## API Reference

### Constructor

**Description**

Initializes a SPI_LCD object to create a connection to the specified SPI bus and pin.

**Syntax**

```python
SPI_LCD(spi: SPI, dc: Pin, cs: Pin = None, rst: Pin = None, bl: Pin = None, type: int = SPI_LCD.ST7789)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `spi` | SPI object for communication with LCD |
| `dc` | Data/command control pin |
| `cs` | (optional) pin. Software is strongly recommended `CS` |
| `rst` | (optional) resetpin |
| `bl` | (optional) Backlight |
| `type` | LCD type (e.g. `SPI_LCD.ST7789`) |

**Return Value**

- `SPI_LCD` object.

### configure

**Description**

Configure the basic parameters of the LCD display.

**Syntax**

```python
lcd.configure(width, height, hmirror=False, vflip=False, bgr=False)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `width` | Screen width |
| `height` | Screen height |
| `hmirror` | (optional) Whether to enable horizontal mirroring, default `False` |
| `vflip` | (optional) Whether to enable vertical flipping, default `False` |
| `bgr` | (optional) Whether to enable BGR color format. When `True`, the screen is set to `BGR565`; when `False`, the screen is set to `RGB565`, default `False` |

**Return Value**

- No return value.

```{admonition} Message
Module parameters must be configured before init.
```

### init

**Description**

Initialize the LCD screen.

**Syntax**

```python
lcd.init(custom_command=False)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `custom_command` | Default to `False` will automatically send command initialization screen (HD24019C18), and if `True`, the user will need `commnand` for initialization screen |

**Return Value**

- img: `Image` object, which the user can use as a buffer for image drawing operations.

### command

**Description**

Send a command to the LCD.

**Syntax**

```python
lcd.command(cmd, data)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `cmd` | Command to send |
| `data` | Data to transmit |

**Return Value**

- No return value.

### deinit

**Description**

Shut down and release the LCD display.

**Syntax**

```python
lcd.deinit()
```

**Return Value**

- No return value.

### Display Size Retrieval Methods

```python
lcd.width()
```

Get the width of the LCD.

**Return Value**

- The width value.

```python
lcd.height()
```

Get the height of the LCD.

**Return Value**

- The height value.

### Display Direction and Properties

```python
lcd.hmirror()
lcd.vflip()
lcd.bgr()
```

These methods return whether horizontal mirroring, vertical flipping, and BGR color format are enabled, respectively.

Pass `True` or `False` as a parameter to set the property; if no parameter is passed, the current configuration is returned.

#### get_direction

**Description**

Get the current configured direction register value, usually `0x36`.

**Syntax**

```python
lcd.get_direction()
```

**Return Value**

- The value of the direction register.

### Backlight Control

```python
lcd.light(value)
```

Sets the LCD backlight brightness.

**Parameters**

| Parameter | Description |
| --- | --- |
| `value` | Brightness value (0-100). |

**Return Value**

- No return value.

### Pixel Operations

```python
lcd.get(x,y)
```

Gets the pixel value at the specified position.

```python
lcd.set(x, y, color)
lcd.pixel(x, y, color)
```

Draws a pixel at the specified position.

`get` and `set`, `pixel` It's all about the operation. `init` Back at time `Image`, need call `show` Only show on screen

**Parameters**

- `x`, `y`: Coordinates of the pixel.
- `color`: Color of the pixel.

**Return Value**

- No return value.

### Screen Fill

```python
lcd.fill(color)
```

Fills the entire screen with the specified color.

`fill` is an operation that returns `Image` when `init` is required to call `show` to display on screen

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `color` | Fills the colour. |

**Return Value**

- No return value.

### Image Display

```python
lcd.show(img=None, x = 0, y = 0)
lcd.show_image(img=None, x = 0, y = 0)
```

Displays an image on the LCD.
If `img` is not passed, the internal image buffer will be displayed.

**Parameters**

| Parameter | Description |
| --- | --- |
| `img` | (optional) the object of the image to be displayed. |
| `x` | (optional) Show the starting coordinates of the image |
| `y` | (optional) Show the starting coordinates of the image |

**Return Value**

- No return value.

## Screen Type

`SPI_LCD.ST7789`: `ST7789` controller, 4-wire `SPI` interface

## Usage Example

### Display characters on the screen

```python
import time, image
from machine import FPIOA, Pin, SPI, SPI_LCD

fpioa = FPIOA()

# 使用 gpio 19 接屏幕 cs脚
fpioa.set_function(19, FPIOA.GPIO19)
pin_cs = Pin(19, Pin.OUT, pull=Pin.PULL_NONE, drive=15)
pin_cs.value(1)

# 使用 gpio 20 接屏幕 dc 脚
fpioa.set_function(20, FPIOA.GPIO20)
pin_dc = Pin(20, Pin.OUT, pull=Pin.PULL_NONE, drive=15)
pin_dc.value(1)

# 使用 gpio 44 接屏幕 reset 脚
fpioa.set_function(44, FPIOA.GPIO44, pu = 1)
pin_rst = Pin(44, Pin.OUT, pull=Pin.PULL_UP, drive=15)

# spi
fpioa.set_function(15, fpioa.QSPI0_CLK) # scl
fpioa.set_function(16, fpioa.QSPI0_D0) # mosi

spi1 = SPI(1,baudrate=1000*1000*50, polarity=1, phase=1, bits=8)

lcd = SPI_LCD(spi1, pin_dc, pin_cs, pin_rst)

lcd.configure(320, 240, hmirror = False, vflip = True, bgr = False)

print(lcd)

img = lcd.init()
print(img)

img.clear()
img.draw_string_advanced(0,0,32, "RED, 你好世界~", color = (255, 0, 0))
img.draw_string_advanced(0,40,32, "GREEN, 你好世界~", color = (0, 255, 0))
img.draw_string_advanced(0,80,32, "BLUE, 你好世界~", color = (0, 0, 255))

lcd.show()
```

The routine shows three colours of red and blue on the screen. `Hello, world.` String

![hello-world](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/2011bf1b1263.jpg)
