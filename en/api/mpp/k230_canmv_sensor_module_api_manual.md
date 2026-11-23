# Video Capture (media.sensor) API Reference

```{attention}
This module has undergone significant changes since firmware version V0.7. If you are using firmware prior to V0.7, please refer to the older version documentation.
```

## Overview

The `sensor` module of the CanMV K230 platform is responsible for image acquisition and data processing. This module provides a set of high-level APIs that allow developers to easily obtain images of different formats and sizes without needing to understand the underlying hardware implementation. Its architecture is shown in the figure below:

![camera-block-diagram](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/api/images/k230-canmv-camera-top.png)

In the figure, sensor 0, sensor 1, and sensor 2 represent three image input sensor devices; Camera Device 0, Camera Device 1, and Camera Device 2 correspond to the respective image processing units; output channel 0, output channel 1, and output channel 2 indicate that each image processing unit supports up to three output channels. Through software configuration, different sensor devices can be flexibly mapped to the corresponding image processing units.

The `sensor` module of CanMV K230 supports up to three image sensors connected simultaneously, each of which can independently perform image data acquisition, capture, and processing. In addition, each video channel can output three streams of image data in parallel for further processing by backend modules. In practical applications, the specific number of supported sensors, input resolution, and number of output channels will be limited by the hardware configuration and memory size of the development board, so a comprehensive evaluation based on project requirements is necessary.

## API Reference

### Constructor

**Description**

Through `csi id` and image sensor type construction `Sensor` object.

In image processing applications, users typically need to first create a `Sensor` object. The CanMV K230 software can automatically detect built-in image sensors without requiring users to manually specify a specific model; users only need to set the sensor's maximum output resolution and frame rate. For information on supported image sensors, please refer to the [Image Sensor Support List](#supported-sensor-list). If the set resolution or frame rate does not match the current sensor's default configuration, the system will automatically adjust to the optimal configuration. The final configuration can be viewed in the log, for example, `use sensor 23, output 640x480@90`.

When the same resolution/frame rate has both 2LANE and 4LANE modes available, `lane_pref` can be used to specify the detection preference; the default prioritizes matching **2LANE**.

**Syntax**

```python
sensor = Sensor(id=None, width=1920, height=1080, fps=60, lane_pref=VICAP_MIPI_2LANE, ...)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| id | `csi` port, supporting `0-2`, refer to hardware schematics for specific ports; optional, different default values for different development board models |
| width | `sensor` Maximum output image width (detection hint); optional, default `1920` |
| height | `sensor` Maximum output image height (detection tip); optional, default `1080` |
| fps | `sensor` Maximum output image frame ratio (detection tip); optional, default `60` |
| lane_pref | MIPI plane preferences for autodetection; optional, default `VICAP_MIPI_2LANE`. Take the values from [lane_pref](#lane_pref) |
| type | Fixed sensor type enumeration; skip automatic detection after designation; optional |

```{note}
`lane_pref` only accepts `VICAP_MIPI_ANY` / `VICAP_MIPI_2LANE` / `VICAP_MIPI_4LANE` (0/1/2); invalid values will raise `ValueError`.
```

**Return Value**

| Return Value | Description |
| --- | --- |
| Sensor Object | Sensor object |

**Example**

```python
from media.sensor import *
from mpp.vicap import VICAP_MIPI_2LANE, VICAP_MIPI_4LANE

sensor = Sensor(id=0)
sensor = Sensor(id=0, width=1280, height=720, fps=60)
sensor = Sensor(id=0, width=640, height=480)
# Force 2LANE at the same resolution (default behavior, can be omitted)
sensor = Sensor(id=0, width=2592, height=1944, fps=30, lane_pref=VICAP_MIPI_2LANE)
# Force 4LANE at the same resolution
sensor = Sensor(id=0, width=2592, height=1944, fps=30, lane_pref=VICAP_MIPI_4LANE)
```

### sensor.reset

**Description**

Reset the `sensor` object. After constructing a `Sensor` object, this function must be called before performing other operations.

**Syntax**

```python
sensor.reset()
```

**Parameters**

None.

**Return Value**

None.

**Example**

```python
# Initialize sensor device 0 and the OV5647 sensor
sensor.reset()
```

### sensor.set_framesize

**Description**

Set the output image size for the specified channel. Users can configure the output image size via the `framesize` parameter or by directly specifying `width` and `height`. **The width is automatically aligned to 16 pixels wide**.

**Syntax**

```python
sensor.set_framesize(framesize=FRAME_SIZE_INVALID, chn=CAM_CHN_ID_0, alignment=0, crop = None,  **kwargs)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| framesize | sensor output image size |
| chn | sensor output channel number |
| width | output image width, *kw_arg* |
| height | output image height, *kw_arg* |
| crop | output image crop region;<br> When input is `crop`=`True`, an appropriate region is automatically cropped from the center of the image;<br>When `crop` is `(crop_x, crop_y, crop_w, crop_h)`, `crop_x` and `crop_y` are the top-left coordinates of the crop region, and `crop_w` and `crop_h` are the width and height of the crop region; |

**Return Value**

None.

**Notes**

- The output image size must not exceed the actual output capability of the image sensor.
- The maximum output image size of each channel is limited by hardware.

**Example**

```python
# Configure sensor device 0, output channel 0, output image size 640x480
sensor.set_framesize(chn=CAM_CHN_ID_0, width=640, height=480)

# Configure sensor device 0, output channel 1, output image size 320x240
sensor.set_framesize(chn=CAM_CHN_ID_1, width=320, height=240)
```

### sensor.set_pixformat

**Description**

Configure the image format output by the image sensor for the specified channel.

**Syntax**

```python
sensor.set_pixformat(pix_format, chn=CAM_CHN_ID_0)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| pix_format | Output image format |
| chn | sensor output channel number |

**Return Value**

None.

**Example**

```python
# Configure sensor device 0, output channel 0, and output in NV12 format
sensor.set_pixformat(sensor.YUV420SP, chn=CAM_CHN_ID_0)

# Configure sensor device 0, output channel 1, and output in RGB888 format
sensor.set_pixformat(sensor.RGB888, chn=CAM_CHN_ID_1)
```

### sensor.set_hmirror

**Description**

Configure whether the image sensor performs horizontal mirroring.

**Syntax**

```python
sensor.set_hmirror(enable)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| enable | `True` enables horizontal mirroring<br>`False` disables horizontal mirroring |

**Return Value**

None

**Example**

```python
sensor.set_hmirror(True)
```

### sensor.set_vflip

**Description**

Configure whether the image sensor performs vertical flipping.

**Syntax**

```python
sensor.set_vflip(enable)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| enable | `True` enables vertical flipping<br>`False` disables vertical flipping |

**Return Value**

None.

**Example**

```python
sensor.set_vflip(True)
```

### sensor.run

**Description**

Start the output of the image sensor. **This operation must be performed after calling `MediaManager.init()`.**

**Syntax**

```python
sensor.run()
```

**Return Value**

None.

**Notes**

- When using multiple sensors simultaneously (up to 3), only one of them needs to call `run`.

**Example**

```python
# Start output data stream from the sensor device
sensor.run()
```

### sensor.stop

**Description**

Stop the output of the image sensor. **This method must be called before `MediaManager.deinit()`.**

**Syntax**

```python
sensor.stop()
```

**Return Value**

None.

**Notes**

- If multiple image sensors are used simultaneously (up to 3), **each sensor must call `stop` separately**.

**Example**

```python
# Stop the data stream output of sensor device 0
sensor.stop()
```

### sensor.snapshot

**Description**

Capture one frame of image data from the specified output channel.

**Syntax**

```python
sensor.snapshot(chn=CAM_CHN_ID_0, timeout = 1000, dump_frame = False)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| chn | sensor output channel number |
| timeout | sensor timeout for capturing one frame, default 1000 ms |
| dump_frame | If True returns py_video_frame_info, otherwise returns Image |

**Return Value**

| Return Value | Description |
| --- | --- |
| image object or py_video_frame_info | Captured image data |
| Other | Capture failed |

**Example**

```python
# Capture one frame of image data from channel 0 of sensor device 0
sensor.snapshot()
```

### sensor.bind_info

**Description**

Get the binding information of the sensor channel for binding with other modules (such as the display module).

**Syntax**

```python
sensor.bind_info(x=0, y=0, chn=CAM_CHN_ID_0)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| x | Horizontal starting coordinates of the bound area |
| y | Vertical starting coordinates of the bound area |
| chn | Sensor output channel number |

**Return Value**

| Return Value | Description |
| --- | --- |
| dict object | Contains the channel's source information, area size, and pixel format |

**Example**

```python
# Get the binding information of sensor channel 0
info = sensor.bind_info(chn=CAM_CHN_ID_0)
print(info)  # Output example: {'src': (0, 0, 0), 'rect': (0, 0, 640, 480), 'pix_format': 2}
```

### sensor.get_hmirror

**Description**

Get the current enable status of the horizontal mirroring function.

**Syntax**

```python
sensor.get_hmirror()
```

**Return Value**

| Return Value | Description |
| --- | --- |
| bool | `True` means enabled, `False` means disabled |

**Example**

```python
hmirror_enabled = sensor.get_hmirror()
print("Horizontal mirroring is enabled:", hmirror_enabled)
```

### sensor.get_vflip

**Description**

Get the current enable status of the vertical flip function.

**Syntax**

```python
sensor.get_vflip()
```

**Return Value**

| Return Value | Description |
| --- | --- |
| bool | `True` means enabled, `False` means disabled |

**Example**

```python
vflip_enabled = sensor.get_vflip()
print("垂直翻转已启用:", vflip_enabled)
```

### sensor.width

**Description**

Get the current output image width of the specified channel.

**Syntax**

```python
sensor.width(chn=CAM_CHN_ID_0)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| chn | Sensor output channel number |

**Return Value**

| Return Value | Description |
| --- | --- |
| int | Image width (pixels) |

**Example**

```python
current_width = sensor.width(chn=CAM_CHN_ID_0)
print("Current width:", current_width)
```

### sensor.height

**Description**

Get the current output image height of the specified channel.

**Syntax**

```python
sensor.height(chn=CAM_CHN_ID_0)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| chn | Sensor output channel number |

**Return Value**

| Return Value | Description |
| --- | --- |
| int | Image height (pixels) |

**Example**

```python
current_height = sensor.height(chn=CAM_CHN_ID_0)
print("Current height:", current_height)
```

### sensor.get_pixformat

**Description**

Get the current pixel format of the specified channel.

**Syntax**

```python
sensor.get_pixformat(chn=CAM_CHN_ID_0)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| chn | Sensor output channel number |

**Return Value**

| Return Value | Description |
| --- | --- |
| int | Pixel format enumeration value (e.g., `sensor.RGB888`) |

**Example**

```python
current_format = sensor.get_pixformat(chn=CAM_CHN_ID_0)
print("Current pixel format:", current_format)
```

### sensor.get_type

**Description**

Get the type identifier of the current sensor.

**Syntax**

```python
sensor.get_type()
```

**Return Value**

| Return Value | Description |
| --- | --- |
| int | Sensor type enumeration value |

**Example**

```python
sensor_type = sensor.get_type()
print("Sensor type:", sensor_type)
```

### sensor.again

**Description**

Get or set the analog gain value of the sensor.

**Syntax**

```python
# Get gain
gain = sensor.again()

# Set gain (pass float value directly)
sensor.again(desired_gain)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| desired_gain | Target gain value (used when setting), passed directly as a float |

**Return Value**

| Return Value | Description |
| --- | --- |
| k_sensor_gain | Current gain object (returned when getting), access gain value via `.gain[0]` |
| bool | Returns `True` if setting is successful |

**Notes**

- Only supported by certain sensors, such as `sc132gs`
- Ensure the sensor is initialized and running when setting gain
- It is recommended to call `get_again_range()` first to get the gain range

**Example**

```python
# Get current gain
current_gain = sensor.again()
print("Current gain:", current_gain.gain[0])

# Set gain to 4.0
sensor.again(4.0)
```

### sensor.auto_focus

**Description**

Get or set the enable status of the auto-focus function.

**Syntax**

```python
Sensor.auto_focus(enable = None)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| enable | Enable status of the auto-focus function (used when setting) |

**Return Value**

| Return Value | Description |
| --- | --- |
| bool | When getting: returns the current status: `True` means enabled, `False` means disabled;<br>When setting: returns the operation result: `True` means success, `False` means failure. |

**Notes**

- Only supported by certain sensors.
- The auto-focus function must be set before running.

**Example**

```python
# Get the auto-focus status
auto_focus_get = sensor.auto_focus()
print("sensor.auto_focus():", auto_focus_get)

# Set auto-focus
sensor.auto_focus(True)
```

### sensor.focus_caps

**Description**

Get the auto-focus function and its range of the sensor.

**Syntax**

```python
focus_caps_tuple = Sensor.focus_caps()
```

**Parameters**

None.

**Return Value**

| Return Value | Description |
| --- | --- |
| focus_caps_tuple | A tuple containing the auto-focus function and its range: `(isSupport, minPos, maxPos)`;<br> `isSupport` indicates whether auto-focus is supported, `minPos` indicates the minimum focus position, `maxPos` indicates the maximum focus position. |

**Example**

```python
# Get the auto-focus function and its range
focus_caps_tuple = sensor.focus_caps()
print("focus_caps_tuple:", focus_caps_tuple)
```

### sensor.focus_pos

**Description**

Get or set the current focus position of the sensor.

**Syntax**

```python
focus_pos = sensor.focus_pos(pos = None)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| pos | Focus position (used when setting) |

**Return Value**

| Return Value | Description |
| --- | --- |
| focus_pos | When getting: returns the current focus position;<br>When setting: returns the operation result: `True` means success, `False` means failure. |

**Example**

```python
# Get the current focus position
current_focus_pos = sensor.focus_pos()
print("Current focus position:", current_focus_pos)

# Set the focus position
sensor.focus_pos(300)
```

### sensor.ircut_apply

**Description**  

Gets or sets the IR-Cut mode to be used by the next `run()`. Setting it only records the request; the filter is switched during `run()`. When the mode is infrared, the ISP calibration with `-ir` for the current resolution is also loaded.

**Syntax**  

```python
sensor.ircut_apply(mode=None)
```

**Parameters**  

| Parameter | Description | Input/Output |
|----------|----------|-----------|
| mode     | `Sensor.IRCUT_COLOR` (0, color) or `Sensor.IRCUT_IR` (1, infrared). If omitted, reads the current mode | Input     |

**Return Value**  

| Return Value | Description |
|---------|----------|
| `True`  | Setting succeeded. |
| Mode value or `None` | Before `run()`, returns the mode that has been set, or `None` if it has never been set.<br>After `run()` succeeds, returns the `IRCUT_COLOR` or `IRCUT_IR` recorded by the driver.<br>After `stop()` succeeds, the request is cleared, so reading again returns `None`. |

**Example**  

```python
sensor.ircut_apply(Sensor.IRCUT_IR)   # Must be called before run()
sensor.run()
print(sensor.ircut_apply())            # Sensor.IRCUT_IR
sensor.stop()
# To use infrared again next time, call ircut_apply() once more
```

**Notes**  

- It must be set before `run()`. Setting it after streaming has started raises `RuntimeError`.
- If `mode` is neither `IRCUT_COLOR` nor `IRCUT_IR`, a `ValueError` is raised.
- If the module has no filter, or the infrared calibration does not exist, the failure occurs during `run()`, and the pin is not switched inside `ircut_apply()`.
- After `stop()` succeeds, this request is cleared. If `stop()` is called before streaming has ever started, the request is retained.

### sensor.ircut_caps

**Description**  

Queries the IR-Cut wiring of this module. Do not switch the filter.

**Syntax**  

```python
caps = sensor.ircut_caps()
```

**Parameters**  

None

**Return Value**  

| Return Value  | Description               |
|---------|----------|
| dict    | Filter capabilities. The function still returns normally when there is no filter, with `is_support` set to `False`. |

Without a filter:

```python
{"is_support": False, "type": Sensor.IRCUT_CTRL_NONE}
```

Level hold, with `type` set to `Sensor.IRCUT_CTRL_LEVEL` (1). `color_level` is the GPIO level for color mode and is inverted for infrared:

```python
{"is_support": True, "type": Sensor.IRCUT_CTRL_LEVEL, "gpio": 10, "color_level": 1}
```

Pulse, with `type` set to `Sensor.IRCUT_CTRL_PULSE` (2). After the pulse ends, both pins return to `idle_level`:

```python
{
    "is_support": True,
    "type": Sensor.IRCUT_CTRL_PULSE,
    "open_gpio": 12,
    "close_gpio": 13,
    "pulse_ms": 200,
    "idle_level": 0,
}
```

**Example**  

```python
sensor.run()
caps = sensor.ircut_caps()
print(caps["is_support"], caps["type"])
```

**Notes**  

- Must be called after `run()` succeeds. If there is no sensor fd beforehand, `RuntimeError` is raised.
- Only the fields for the current wiring are returned.

### sensor.ircut_check

**Description**  

Checks whether the IR-Cut should be switched this time. Returns only a recommendation; it does not actuate the filter, change the ISP calibration, or stop the stream. After multiple consecutive checks in the same direction, the caller should call `stop()`, `ircut_apply()`, and then `run()` itself.

**Syntax**  

```python
suggest = sensor.ircut_check(day2night, night2day, rg_min, rg_max, bg_min, bg_max, enable=True)
```

**Parameters**  

| Parameter Name | Description                 | Input/Output |
|----------|----------|-----------|
| day2night | Exposure-ratio threshold for switching from color to infrared, in the range `(0, 1]` | Input |
| night2day | Exposure-ratio threshold for switching from infrared to color, in the range `(0, 1]` and less than `day2night` | Input |
| rg_min | Lower bound of the infrared-light R/G window; must be greater than 0 | Input |
| rg_max | Upper bound of the infrared-light R/G window; must be greater than `rg_min` | Input |
| bg_min | Lower bound of the infrared-light B/G window; must be greater than 0 | Input |
| bg_max | Upper bound of the infrared-light B/G window; must be greater than `bg_min` | Input |
| enable | When `False`, the exposure is not read and `Sensor.IR_SWITCH_NONE` is returned directly. Defaults to `True` | Input |

**Return Value**  

| Return Value  | Description               |
|---------|----------|
| `Sensor.IR_SWITCH_NONE`（0） | Keep the current mode. |
| `Sensor.IR_SWITCH_TO_IR`（1） | Recommends switching to infrared. Currently in color mode, and the exposure ratio is higher than `day2night`. |
| `Sensor.IR_SWITCH_TO_COLOR`（2） | Recommends switching back to color. Currently in infrared mode, the exposure ratio is lower than `night2day`, and either R/G or B/G is outside the window. |

**Example**  

```python
suggest = sensor.ircut_check(0.75, 0.20, 1.20, 2.50, 1.20, 2.50)
if suggest == Sensor.IR_SWITCH_TO_IR:
    sensor.stop()
    sensor.reset()
    sensor.ircut_apply(Sensor.IRCUT_IR)
    sensor.run()
```

**Notes**  

- It must be called after `run()` succeeds. The current mode is read by `ircut_apply()` and does not need to be passed in.
- An invalid threshold raises `ValueError`. A failed call raises `RuntimeError`; in this case, there is no recommendation value.
- The driver does not store the thresholds. `0.75` / `0.20` are only example initial values. The application itself tracks the number of consecutive occurrences and the interval between calls.
- The infrared ISP may fix R/G and B/G at a single point that remains unchanged regardless of brightness. If the window covers this point, it cannot return to color even in bright light. The window should avoid this operating point so that the switch back depends only on the exposure ratio.

### sensor.get_exposure_time_range

**Description**

Get the exposure time range supported by the sensor.

**Syntax**

```python
sensor.get_exposure_time_range()
```

**Parameters**

None.

**Return Value**

| Return Value | Description |
| --- | --- |
| `tuple` | `(max_exposure_time_us, min_exposure_time_us)` in microseconds (us) |
| `None` | If retrieval fails |

**Notes**

- The return value unit is microseconds (us)
- Different sensors support different exposure ranges
- It is recommended to get the range before setting exposure
- **Must be called after `sensor.run()`**

**Example**

```python
from media.sensor import Sensor

sensor = Sensor()
sensor.reset()

# Get exposure range
range = sensor.get_exposure_time_range()
if range:
    max_exp, min_exp = range
    print(f"Exposure range: {min_exp:.2f} us - {max_exp:.2f} us")
    print(f"         ({min_exp/1000:.2f} ms - {max_exp/1000:.2f} ms)")
```

### sensor.auto_exposure

**Description**

Turn on/off auto exposure or get the current auto exposure status.

**Syntax**

```python
# Get the current status
status = sensor.auto_exposure()

# Set the status
sensor.auto_exposure(enable)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| enable | `True`: enable auto exposure<br>`False`: disable auto exposure (manual mode)<br>`None` or omitted: get current status |

**Return Value**

| Return Value | Description |
| --- | --- |
| `bool` | Current auto exposure status (returns `True` when enabled, `False` when disabled) |

**Exception**

- `RuntimeError`: If the sensor is not initialized

**Notes**

- **Must be called before `sensor.run()`**
- Auto exposure must be disabled before manually setting the exposure time
- Currently, dynamic enabling/disabling of auto exposure after `sensor.run()` is not supported

**Example**

```python
from media.sensor import Sensor

sensor = Sensor()
sensor.reset()

# Get the current auto exposure status
status = sensor.auto_exposure()
print(f"Auto exposure: {'On' if status else 'Off'}")

# Disable auto exposure (manual mode) - must be called before run()!
sensor.auto_exposure(False)

# Set the manual exposure time
sensor.exposure(10000)  # 10ms

# Start the sensor
sensor.run()
```

### sensor.exposure

**Description**

Get or set the sensor exposure time.

**Syntax**

```python
# Get the current exposure time
current = sensor.exposure()

# Set the exposure time
sensor.exposure(exposure_us)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| exposure_us | Exposure time, in microseconds (us)<br>Omitted or `None`: get current exposure time<br>`float`: set to the specified exposure time |

**Return Value**

| Return Value | Description |
| --- | --- |
| `float` | Current exposure time (microseconds) |
| `None` | If failed |

**Exception**

- `RuntimeError`: If sensor fd is invalid

**Notes**

- **Must be called after `sensor.run()`**
- The unit is uniformly microseconds (us)
- The underlying layer automatically performs second↔microsecond conversion
- It is recommended to disable auto exposure first before manual setting
- The set value should be within the range returned by `get_exposure_time_range()`

**Example**

```python
from media.sensor import Sensor

sensor = Sensor()
sensor.reset()

# Disable auto exposure (must be done before run)
sensor.auto_exposure(False)

# Start the sensor
sensor.run()

# Get the current exposure time
current = sensor.exposure()
print(f"Current exposure: {current:.2f} us")

# Set the exposure time to 10ms
sensor.exposure(10000)

# Use together with the exposure range
range = sensor.get_exposure_time_range()
if range:
    max_exp, min_exp = range
    # Set to the midpoint
    mid_exp = (max_exp + min_exp) / 2
    sensor.exposure(mid_exp)
    print(f"Exposure set: {mid_exp:.2f} us")
```

### Complete Example

```python
from media.sensor import Sensor

# Initialize sensor
sensor = Sensor()
sensor.reset()
sensor.set_pixformat(sensor.RGB565)
sensor.set_framesize(sensor.FHD)

# Get exposure range (cannot be called before run)
# range = sensor.get_exposure_time_range()  # Error!

# Disable auto exposure (must be before run)
sensor.auto_exposure(False)

# Start sensor
sensor.run()

# Now get_exposure_time_range and exposure can be called
range = sensor.get_exposure_time_range()
if range:
    max_exp, min_exp = range
    print(f"Exposure range: {min_exp:.2f} us - {max_exp:.2f} us")

    # Set to midpoint exposure value
    mid_exp = (max_exp + min_exp) / 2
    sensor.exposure(mid_exp)
    print(f"Exposure set: {mid_exp:.2f} us")

# Adjust exposure while running
frame_count = 0
while True:
    img = sensor.snapshot()

    # Adjust exposure every 100 frames
    if frame_count % 100 == 0:
        current = sensor.exposure()
        print(f"Current exposure: {current:.2f} us")

    frame_count += 1
```

## Data Types and Constants

### frame_size

| Image Frame Size | Resolution |
| --- | --- |
| QQCIF | 88x72 |
| QCIF | 176x144 |
| CIF | 352x288 |
| QSIF | 176x120 |
| SIF | 352x240 |
| QQVGA | 160x120 |
| QVGA | 320x240 |
| VGA | 640x480 |
| HQQVGA | 120x80 |
| HQVGA | 240x160 |
| HVGA | 480x320 |
| B64X64 | 64x64 |
| B128X64 | 128x64 |
| B128X128 | 128x128 |
| B160X160 | 160x160 |
| B320X320 | 320x320 |
| QQVGA2 | 128x160 |
| WVGA | 720x480 |
| WVGA2 | 752x480 |
| SVGA | 800x600 |
| XGA | 1024x768 |
| WXGA | 1280x768 |
| SXGA | 1280x1024 |
| SXGAM | 1280x960 |
| UXGA | 1600x1200 |
| HD | 1280x720 |
| FHD | 1920x1080 |
| QHD | 2560x1440 |
| QXGA | 2048x1536 |
| WQXGA | 2560x1600 |
| WQXGA2 | 2592x1944 |

### pixel_format

| Pixel Format | Description |
| --- | --- |
| RGB565 | 16-bit RGB format |
| RGB888 | 24-bit RGB format |
| RGBP888 | Separated 24-bit RGB |
| YUV420SP | Semi-planar YUV |
| GRAYSCALE | Grayscale |

<a id="lane-pref"></a>

### lane_pref

MIPI lane preference during auto-detection, defined in `mpp.vicap`. The underlying C API passes it explicitly through `kd_mpi_sensor_adapt_get_ex(config, info, lane_pref)`; `k_vicap_probe_config` no longer contains the `lane_pref` field:

| Constant | Value | Description |
| --- | --- | --- |
| `VICAP_MIPI_ANY` | 0 | Do not filter by lane; when same resolution, determined by firmware ordering |
| `VICAP_MIPI_2LANE` | 1 | Match non-4LANE mode (default) |
| `VICAP_MIPI_4LANE` | 2 | Match only 4LANE mode |

```{note}
`lane_pref` value can only be `VICAP_MIPI_ANY` / `VICAP_MIPI_2LANE` / `VICAP_MIPI_4LANE` (0/1/2); values out of range will raise `ValueError`.
```

### channel

| Channel Number | Description |
| --- | --- |
| CAM_CHN_ID_0 | Channel 0 |
| CAM_CHN_ID_1 | Channel 1 |
| CAM_CHN_ID_2 | Channel 2 |
| CAM_CHN_ID_MAX | Invalid channel |

<a id="supported-sensor-list"></a>

## Image Sensor Support List

The table below is based on the application layer. `mpi_sensor.c` Medium `sensor_info_list` Extract (with MicroPython) `Sensor.list_mode()`, and use each Sensor `sensor_csi*_mode_list.c` Cross-checking. Model order and code `#if CONFIG_MPP_ENABLE_SENSOR_*` The blocks are identical.

| Model | Supported Timing List |
| :-- | :-- |
| IMX335 | 1920x1080@30（2LANE）、2592x1944@30（2LANE）；CSI0 also supports 2592x1944@30（4LANE, requires `CONFIG_MPP_SENSOR_IMX335_ENABLE_4LANE_CONFIGURE`, and uses `lane_pref=VICAP_MIPI_4LANE`） |
| OV5647 | 2592x1944@15、1920x1080@30、1280x960@45、1280x720@60、640x480@90、640x480@60（all are 2LANE） |
| GC2093 | 1920x1080@30、1920x1080@60、1280x960@90、1280x720@90（all are 2LANE） |
| SC132GS | 1080x1280@120、640x480@240（all are 2LANE） |
| SC130GS | 1280x1024@90（2LANE，`color_type=SENSOR_MONO`） |
| XS9950 | 1280x720@25（2LANE，`data_type=YUV422_8`） |
| BF3238 | 1920x1080@30、1280x960@30（all are 1LANE） |
| OV13850 | 3840x2160@7（2LANE）；CSI0 4LANE（requires `CONFIG_MPP_SENSOR_OV13850_ENABLE_4LANE_CONFIGURE`, and uses `lane_pref=VICAP_MIPI_4LANE`）：3840x2160@27、1920x1080@30、1920x1080@60、2112x1568@30、2112x1568@60 |
| IMX415 | 3840x2160@30（CSI0 4LANE only; requires `CONFIG_MPP_ENABLE_SENSOR_IMX415` and `CONFIG_MPP_SENSOR_IMX415_ENABLE_4LANE_CONFIGURE`, and uses `lane_pref=VICAP_MIPI_4LANE`） |
| IMX675 | 2592x1944@30（2LANE） |
| IMX290 | 1920x1080@30（2LANE） |

```{note}
- Support lists are code-based, updated over time; on-device [`Sensor.list_mode()`](#sensorlist_mode) View the current mode of practical compilation of Fireware.
- The defconfigs of the development boards may not enable all `CONFIG_MPP_ENABLE_SENSOR_*`; models that are not enabled will not appear in `list_mode`.
- Unless otherwise specified, corresponding entries for the modes above are available on CSI0/CSI1/CSI2; **4LANE is CSI0 only**.
- If 2LANE/ 4LANE exists at the same time as the resolution, use a tectonic function or `list_mode` It's... `lane_pref` Select, for details [lane_pref](#lane_pref)。
```

### sensor.get_again_range

**Description**

Get the configurable range of the sensor's analog gain (Again).

**Syntax**

```python
sensor.get_again_range()
```

**Parameters**

None.

**Return Value**

| Return Value | Description |
| --- | --- |
| `dict` | A dictionary containing gain range information:<br>- `min`: Minimum gain<br>- `max`: Maximum gain<br>- `step`: Gain step value |
| `None` | If retrieval fails |

**Notes**

- Only supported by some sensors
- Must be called after `sensor.run()`
- It is recommended to get the range before setting the gain

**Example**

```python
from media.sensor import Sensor

sensor = Sensor()
sensor.reset()
sensor.run()

# Get the gain range
gain_range = sensor.get_again_range()
if gain_range:
    min_gain = gain_range['min']
    max_gain = gain_range['max']
    step = gain_range['step']
    print(f"Gain range: {min_gain:.2f} - {max_gain:.2f}")
    print(f"Step value: {step:.6f}")

    # Set the gain to the midpoint
    mid_gain = (min_gain + max_gain) / 2
    sensor.again(mid_gain)
```

---

<a id="sensor-list-mode"></a>

### Sensor.list_mode

**Description**

List all resolution and FPS combinations supported by the specified sensor. **This is a static method and can be called without initializing the sensor.**

**Syntax**

```python
Sensor.list_mode(id=None, lane_pref=VICAP_MIPI_2LANE)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| id | CSI bus number (0-2), defaults to the board's default sensor |
| lane_pref | The MIPI plane detection preference is the same as the construction function, defaulting `VICAP_MIPI_2LANE`. See [lane_pref](#lane_pref) |

**Return Value**

| Return Value | Description |
| --- | --- |
| `tuple` | `(sensor_name, modes)`:<br>- `sensor_name` (str): Sensor name<br>- `modes` (list): A list containing dictionaries, each dictionary includes:<br>&nbsp;&nbsp;- `width`: Width<br>&nbsp;&nbsp;- `height`: Height<br>&nbsp;&nbsp;- `fps`: Frame rate |

**Notes**

- **Static method, use `Sensor.list_mode()` to call, not `sensor.list_mode()`**
- **No need to initialize the sensor, can be called before `Sensor()`**
- Different sensors support different modes
- If there is a 2LANE/4LANE, which is ambiguous as to resolution, it should be passed on and followed up `Sensor(...)` Unanimously. `lane_pref`

**Example**

```python
from media.sensor import Sensor
from mpp.vicap import VICAP_MIPI_2LANE, VICAP_MIPI_4LANE

# Call before sensor initialization (probe with the default 2LANE preference)
sensor_name, modes = Sensor.list_mode(id=2)
print(f"Sensor: {sensor_name}")

# Probe with the 4LANE preference, then initialize
sensor_name, modes = Sensor.list_mode(id=0, lane_pref=VICAP_MIPI_4LANE)

if modes:
    print(f"{len(modes)} modes supported in total:")
    for i, mode in enumerate(modes):
        print(f"{i}: {mode['width']}x{mode['height']}@{mode['fps']}fps")

# Select an appropriate resolution based on the mode list
if modes:
    # Select the 1080P30 mode
    for mode in modes:
        if mode['width'] == 1920 and mode['height'] == 1080 and mode['fps'] == 30:
            print("Found 1080P30 mode")
            break

# Then initialize the sensor (keep lane_pref consistent with list_mode)
sensor = Sensor(id=2, lane_pref=VICAP_MIPI_2LANE)
sensor.reset()
sensor.set_framesize(width=1920, height=1080)
```

**Output Example**

```shell
Sensor Mode List (CSI 2, gc2093_csi2):
---------------------------------------------
Index  Resolution      FPS
---------------------------------------------
0      1920x1080       30
1      1920x1080       60
2      1280x960        90
3      1280x720        90
---------------------------------------------
Total: 4 modes
Sensor: gc2093_csi2
4 modes supported in total:
0: 1920x1080@30fps
1: 1920x1080@60fps
2: 1280x960@90fps
3: 1280x720@90fps
```
