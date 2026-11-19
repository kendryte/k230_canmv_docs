# AI Collection and Display Pipeline (PipeLine) API Reference

## Overview

This manual is intended to guide developers in building a complete Media pipeline when developing AI Demos with MicroPython, implementing the functionality of capturing images from a Camera and displaying AI inference results. This module encapsulates the default configuration of a single-camera dual-channel setup: one channel sends the Camera image directly to the Display module for display; the other channel uses the `get_frame` interface to obtain a frame of image for use by the AI program.

## API Reference

<a id="pipeline-constructor"></a>

### Constructor

**Description**

PipeLine constructor that initializes the resolution for the AI program to obtain images and display-related parameters.

**Syntax**

```python
from libs.PipeLine import PipeLine

pl=PipeLine(rgb888p_size=[1920,1080],display_mode='hdmi',display_size=None,osd_layer_num=1,debug_mode=0)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| rgb888p_size | AI program input image resolution, type of list, including width, e. g. 1920,1080; default [224,224], determined under AI procedure |
| display_mode | Display mode, type of str, values taken in the table below; default `hdmi`. Suggested use `auto`, select automatically from the development board model |
| display_size | Display resolution, list type, including width, such as 1920,1080, if it is Noone, based on the screen; otherwise it is based on input settings; default Noone, based on the screen |
| osd_layer_num | Osd displays layers, the number of layers that the user program has superimposed on the original painting; default is 1 |
| debug_mode | Debug timer mode, int type, 0 is no time, 1 is time; default is 0 |

💡 **display_mode values**:

| Value | Corresponding Display Driver | Description |
| --- | --- | --- |
| `auto` | Determined by the development board model | **Recommended**. According to the last item of the tuple returned by `os.uname()`, look up the table to select the default screen driver for the development board, enabling cross-board operation without modifying the code. If the board model is not included, a `ValueError` will be raised; in this case, explicitly specify the driver |
| `hdmi` / `lt9611` | LT9611 | HDMI output, default 1920x1080 |
| `lcd` / `st7701` | ST7701 | Common MIPI LCD, default 800x480 |
| `hx8399` | HX8399 | |
| `nt35516` | NT35516 | This screen will force the sensor frame rate to be limited to 30fps |
| `nt35532` | NT35532 | |
| `gc9503` | GC9503 | |
| `aml020t` | AML020T | |
| `jd9852` | JD9852 | |
| `ili9806` | ILI9806 | |
| `virt` | VIRT | Virtual display, only displayed in CanMV IDE, customizable resolution via `display_size` |

```{admonition} Note
:class: note
Passing an unrecognized string will not throw an error and will fall back to ST7701. This behavior is preserved for backward compatibility with old code; please use the values in the table above or `auto` for new code.
```

**Return Value**

| Return Value | Description |
| --- | --- |
| PipeLine | PipeLine instance |

### create

**Description**

PipeLine initialization function, initializes Sensor/Display/OSD configuration in the Media pipeline.

**Syntax**

```python
# Default configuration
pl.create()
# Users can also create an instance themselves and pass it in
from media.sensor import *
sensor=Sensor()
pl.create(sensor=sensor)
```

```{admonition} Message
:class: note
It is recommended to use it with `display_mode="auto"`, so that the same script can produce correct output on different development boards:

    pl = PipeLine(rgb888p_size=[1280,720], display_mode="auto")
    pl.create()
    display_size = pl.get_display_size()   # Obtain the actual display resolution after create
```

**Parameters**

| Parameter | Description |
| --- | --- |
| sensor | Sensor instance; the user can create a sensor instance externally and pass it in; optional, different development boards have default configurations |
| sensor_id | Sensor ID; the user can configure this parameter to set the camera; optional, different development boards have default configurations |
| hmirror | Horizontal mirror parameter; optional, defaults to `None`, and uses the default configuration for different development boards; when set, the type is bool, set to True or False |
| vflip | Vertical flip parameter; optional, defaults to `None`, and uses the default configuration for different development boards; when set, the type is bool, set to True or False |
| fps | sensor frame rate parameter; optional, defaults to 60. Some development boards (`k230d_canmv_bpi_zero`, `k230_canmv_lckfb`, `k230d_canmv_atk_dnk230d`) and `nt35516` screens force the use of 30fps, so this parameter does not take effect |
| to_ide | Whether to transfer the screen display to the IDE display; occupies more memory when enabled |
| crop_vertical | Whether to adapt to portrait display; when the sensor output is a landscape image and the display is portrait, portrait display is achieved through cropping |

**Return Value**

None.

```{admonition} Note
:class: warning
- **Cannot be called repeatedly**. If PipeLine has already been initialized, calling `create()` again will raise `RuntimeError: PipeLine must be destroyed before create`. If you need to reconfigure, please call [`destroy`](#destroy) first, then `create`.
- The passed-in `sensor` instance will be taken over by PipeLine and will be stopped along with `destroy()`.
- After `create()` has succeeded, the `display_size` set in the construction function will be **Show driver 's actual resolution overlay**, So, please. `create()` We'll use it later. [`get_display_size`](#get_display_size) Gets the display resolution and does not directly follow the values passed on when the construction is made.
- If any step fails during the initialization process, PipeLine will automatically roll back the requested sensor/display resources before throwing an exception, no manual cleanup is required.
```

### get_frame

**Description**

Obtain a frame of image for use by the AI program. The obtained image resolution is the rgb888p_size set by the PipeLine constructor, the image format is Sensor.RGBP888, and it is converted to the ulab.numpy.ndarray format when returned.

**Syntax**

```python
img=pl.get_frame()
```

**Parameters**

None.

**Return Value**

| Return Value | Description |
| --- | --- |
| img | `ulab.numpy.ndarray` type,**CHW 3D** Data, Shape is `[3, height, width]`, where width is determined by `rgb888p_size` at the time of construction (the width has been aligned by 16). Note that `[1,3,H,W]` is not a 4-D |

```{admonition} Note
:class: warning
What is returned is a **reference** to the current frame, not a copy. It must be processed before the next `get_frame()` or `destroy()`; if you need to retain it across frames, please `copy()` it yourself first.
```

### show_image

**Description**

The AI results that will be drawn on `pl.osd_img` are shown in a stack on Display. `pl.osd_img` is a blank image in the `create` interface format that was initialized in a `image.ARGB8888` format, used to draw the AI results.

**Syntax**

```python
pl.show_image()
```

**Parameters**

| Parameter | Description |
| --- | --- |
| flag | Passover to `Display.show_image()` marker; optional, default `None` means no pass |

**Return Value**

None.

### get_display_size

**Description**

Obtain the width and height of the current screen configuration.

**Syntax**

```python
display_size=pl.get_display_size()
```

**Parameters**

None.

**Return Value**

| Return Value | Description |
| --- | --- |
| list | Returns the configured display width and height [display_width,display_height] |

### destroy

**Description**

De-initialize the PipeLine instance.

**Syntax**

```python
pl.destroy()
```

**Parameters**

None.

**Return Value**

None.

## Usage Example

The following is an example program:

```python
from libs.PipeLine import PipeLine
from libs.Utils import ScopedTiming
from media.media import *
import gc
import sys,os

if __name__ == "__main__":
    # Display mode. It is recommended to use "auto" to automatically select the screen driver based on the development board model; you can also explicitly specify "hdmi"/"lcd"/"st7701", etc.
    display_mode="auto"
    # None indicates the default resolution of the screen driver; fill in [width, height] when specifying a resolution
    display_size=None

    # Initialize PipeLine for the image processing pipeline
    pl = PipeLine(rgb888p_size=[1920,1080], display_mode=display_mode, display_size=display_size)
    pl.create()  # Create PipeLine instance
    display_size = pl.get_display_size()    # Get the actual display resolution after create
    while True:
        with ScopedTiming("total",1):
            img = pl.get_frame()            # Get current frame data
            print(img.shape)                # CHW 3D data, shape is [3, height, width]
            gc.collect()                    # Garbage collection
    pl.destroy()                            # Destroy PipeLine instance
```

In the above code, the `pl.get_frame()` interface is used to obtain a frame of image with resolution rgb888p_size, of type ulab.numpy.ndarray, arranged in CHW format. Based on this code, you can focus on the AI inference operations.

For the complete recommended writing method (including AI model creation and release), see [Two Main Loop Patterns](../../ai_dev_doc.md#main-loop-patterns).
