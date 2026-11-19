# RTSP Service and Client API Reference

## Overview

`media.rtspserver.RtspServer` provides a high-level wrapper for `Sensor -> VENC -> RTSP`. The current default configuration is H.265, `1280 x 720`, `512 Kbit/s`, with audio disabled to reduce encoding and network resource usage. The underlying `multimedia.rtsp_server` object can also be used to let applications manage the encoder and media transmission themselves. Stream pulling and decoding use the firmware type `multimedia.RtspClient`. Display is still handled by `Display.bind_layer`, as described at the end.

The example script is located at `/sdcard/examples/02-Media/rtsp_server.py` in the development board firmware,
and at `src/canmv/resources/examples/02-Media/rtsp_server.py` in the SDK source code. It includes the same
camera streaming mode as the high-level wrapper, while adding LAN/Wi-Fi configuration, error checking, and configurable parameters.

```{important}
The RTSP service itself does not handle networking. Before calling `start()`, the application must first connect to a LAN, Wi-Fi STA, or Wi-Fi AP. It is recommended to use `libs.Network` to select the interface and set the default uplink.
```

## API Reference

### RtspServer

#### Constructor

**Description**

**Syntax**

```python
from media.rtspserver import RtspServer
import multimedia as mm

server = RtspServer(
    session_name="test",
    port=8554,
    video_type=mm.multi_media_type.media_h265,
    enable_audio=False,
    width=1280,
    height=720,
    bit_rate=512,
    gop_len=30,
)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `session_name` | RTSP session name, which is also the URL path; default value: `"test"` |
| `port` | RTSP listening port; default value: `8554` |
| `video_type` | `mm.multi_media_type.media_h265` or `media_h264`; default value: `media_h265` |
| `enable_audio` | Declares audio in the RTSP Session; default value: `False` |
| `width` | Encoding width; automatically rounded up to a multiple of 16 internally; default value: `1280` |
| `height` | Encoding height; default value: `720` |
| `bit_rate` | VENC CBR target bit rate, in Kbit/s, ranging from `100` to `20000`; default value: `512` |
| `gop_len` | Number of frames in the GOP; default value: `30` |

The constructor raises a `ValueError` when `video_type` is not H.264/H.265 or when `bit_rate` is outside the valid range.

#### start

**Description**

Initializes the RTSP service and Session, creates the Sensor/VENC pipeline, starts encoding, and sends video in a background thread. Use the `multimedia.rtsp_server` API below, or the accompanying example's `RtspServer` class, when you need to directly inspect the port binding and Session creation return statuses.

**Syntax**

```python
server.start()
```

#### stop

**Description**

Stops the background streaming thread, stops VENC and Sensor, destroys the media link, and closes the RTSP service. The application should call this method before exiting to release hardware resources.

**Syntax**

```python
server.stop()
```

#### get_rtsp_url

**Description**

Returns the RTSP URL of the current session. For example, when the network address is `192.168.1.108`, the default URL is:

```text
rtsp://192.168.1.108:8554/test
```

**Syntax**

```python
url = server.get_rtsp_url()
```

## Usage Example

The following example uses low-bitrate H.265; if the client does not support H.265, switch to H.264.

```python
import multimedia as mm
from libs.Network import connect_network
from media.rtspserver import RtspServer

# Only LAN configuration is shown; for Wi-Fi connection methods, see /sdcard/examples/02-Media/rtsp_server.py.
lan, ip = connect_network("lan")

server = RtspServer(
    session_name="camera",
    video_type=mm.multi_media_type.media_h265,
    width=1280,
    height=720,
    bit_rate=512,
    gop_len=30,
)

started = False
try:
    server.start()
    started = True
    print(server.get_rtsp_url())
    # Keep the script running so that clients can connect.
finally:
    if started:
        server.stop()
```

## Audio and Compatibility

`enable_audio=False` is used by default. The bundled `RtspServer` wrapper and example only establish the video capture, encoding, and transmission pipeline; merely setting `enable_audio` to `True` does not automatically capture or transmit audio.

H.265 is generally more efficient at low bitrates, but compatibility with some RTSP clients is weaker. When compatibility with VLC, older NVRs, or browser plugins is a priority, use:

```python
video_type=mm.multi_media_type.media_h264
```

## Performance Recommendations

- `512 Kbit/s` is suitable for the default preview and resource-constrained scenarios. For higher quality, gradually increase `bit_rate` while monitoring the encoding and Wi-Fi load.
- Reducing the resolution is usually more effective than merely reducing the bitrate; for example, `640 x 360` or `800 x 480` can be selected when the network is weak.
- A shorter `gop_len` can reduce the time new clients wait for a key frame, but increases key frame overhead. In typical real-time, low-bitrate scenarios, keep it at `30`; when building a custom VENC streaming pipeline, `Encoder.RequestIDR()` can be used to reduce the initial frame wait.

### Low-Level multimedia.rtsp_server API

When you need to manage the camera, VENC, or audio yourself, you can use the native RTSP object directly:

```python
import multimedia as mm

server = mm.rtsp_server()
```

The constructor already creates the object; usually, there is no need to call `rtspserver_create()` again. All methods that take `session_name` use the name specified when the Session was created.

#### Lifecycle

| Method | Return Value | Description |
| :-- | :-- | :-- |
| `rtspserver_init(port)` | Status code | Initializes the service and listens on the RTSP port. `0` indicates success. |
| `rtspserver_createsession(name, video_type, enable_audio)` | Status code | Creates an RTSP Session; `video_type` uses `mm.multi_media_type.media_h264`, `media_h265`, or a type supported by the underlying implementation. |
| `rtspserver_getrtspurl(name)` | `str` | Returns the RTSP URL of the Session; throws a `RuntimeError` if the Session does not exist. |
| `rtspserver_start()` | None | Starts the RTSP service. |
| `rtspserver_stop()` | None | Stops the RTSP service. |
| `rtspserver_destroysession(name)` | Status code | Destroys the specified Session. |
| `rtspserver_deinit()` | None | Deinitializes the service. |
| `rtspserver_destroy()` | None | Releases the object; safe to call repeatedly. |

A typical manual workflow is as follows:

```python
import multimedia as mm

session = "camera"
server = mm.rtsp_server()
if server.rtspserver_init(8554) != 0:
    raise RuntimeError("RTSP port bind failed")
if server.rtspserver_createsession(
        session, mm.multi_media_type.media_h265, False) != 0:
    server.rtspserver_deinit()
    raise RuntimeError("RTSP session creation failed")

try:
    server.rtspserver_start()
    print(server.rtspserver_getrtspurl(session))
    # Call rtspserver_sendvideodata() after obtaining encoded data from VENC.
finally:
    server.rtspserver_stop()
    server.rtspserver_deinit()
    server.rtspserver_destroy()
```

#### Media Transmission

| Method | Return Value | Description |
| :-- | :-- | :-- |
| `rtspserver_sendvideodata(name, data, size, timestamp)` | Status code | Sends encoded video data in memory. |
| `rtspserver_sendaudiodata(name, data, size, timestamp)` | Status code | Sends encoded audio data. |
| `rtspserver_sendvideodata_byphyaddr(name, phy_addr, size, timestamp)` | Status code | Sends encoded video data from a physical address. |
| `rtspserver_sendaudiodata_byphyaddr(name, phy_addr, size, timestamp)` | Status code | Sends encoded audio data from a physical address. |

`data`/`phy_addr`, `size`, and `timestamp` must match the output of the VENC or audio encoder. The native RTSP service does not handle PCM or raw image encoding. New video clients generally need to receive parameter sets and a key frame before they can begin decoding; H.264 requires SPS/PPS, and H.265 requires VPS/SPS/PPS.

The high-level `RtspServer` and the bundled `rtsp_server.py` example only establish the video capture, encoding, and transmission pipeline. Although the low-level API supports `rtspserver_sendaudiodata()`, the application must implement audio capture, encoding, and timestamp management itself.

For low-level encoding parameters and IDR requests, see [VENC Module API](k230_canmv_venc_module_api_manual.md).

### RtspClient

`multimedia.RtspClient` receives H.264 or H.265 from an RTSP address, decodes it in firmware, and then passes the picture to the existing `Display`. The class is implemented in firmware and is called with `from multimedia import RtspClient`. The client does not open the screen and does not perform face detection or scaling to the model input. The RGB data required for detection is obtained separately with `get_frame()`, while letterboxing is completed by AI preprocessing.

The display connection method is the same as for Sensor: `bind_info()` provides the binding parameters, and the caller calls `Display.bind_layer` itself. The video layer accepts only NV12. Detection boxes are drawn on an ARGB OSD and overlaid on the video using `Display.show_image`.

```{important}
Before pulling the stream, you must first connect to LAN, Wi-Fi STA, or Wi-Fi AP. It is recommended to use `libs.Network`. The client is not responsible for networking. The transport is fixed to TCP interleaving and does not use UDP. Audio is discarded. When authentication is required, put the account in the address, or pass it in `username` and `password`.
```

The display-only example is located at `/sdcard/examples/02-Media/rtsp_client_display.py` in the development board firmware, and its SDK source is located at `src/canmv/resources/examples/02-Media/rtsp_client_display.py`. The example with face detection is located at `/sdcard/examples/21-AI-With-Others/rtsp_client_face_detect.py`, and its SDK source is located at `src/canmv/resources/examples/21-AI-With-Others/rtsp_client_face_detect.py`. The class is in the `multimedia` module of the CanMV firmware. A firmware containing this module must be flashed before it can be `import`ed.

#### Constructor

**Description**

The constructor connects to the server and completes DESCRIBE, records the stream width and height, and allocates buffers according to the parameters. It does not decode or produce a picture at this point. An `OSError` is raised if the connection fails or the output size is greater than the stream size. There can also be at most 4 clients that have not yet called `deinit()`; constructing the 5th client also raises an `OSError`. This limit is consistent with the number of VDEC channels. A client that is not bound for display still occupies a slot.

When authentication is required, use either of the following forms. After the server returns 401, resend the request with the account using Digest or Basic:

```python
client = RtspClient("rtsp://user:password@192.168.1.108:8554/test")
client = RtspClient("rtsp://192.168.1.108:8554/test", username="user", password="password")
```

Characters in `username` and `password` other than letters, digits, and `-._~` are percent-encoded in UTF-8 before being written into the address. A `ValueError` is raised if only `password` is provided without `username`. A `ValueError` is also raised if `username` is passed when the address already contains `user:password@`.

**Syntax**

```python
from multimedia import RtspClient

client = RtspClient(
    "rtsp://192.168.1.108:8554/test",
    cache_count=60,
    buffer_count=6,
    width=800,
    height=480,
)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `url` | `rtsp://host[:port]/path`, or with an account as `rtsp://user:password@host[:port]/path`. Must start with `rtsp://`; default: required |
| `username` | Username. Combined with `password` and inserted into the address. Do not pass it when the address already contains an account; default: not specified |
| `password` | Password. Used only when `username` is provided. May be an empty string; default: not specified |
| `cache_count` | Number of compressed access units cached between the stream receiving thread and the decoding thread, ranging from `1` to `120`. The cache is also considered full when the total amount of compressed data exceeds 4 MB. When the queue is full, subsequent frames are discarded until the next keyframe; default: `60` |
| `buffer_count` | Number of YUV buffer blocks in the decoding output, ranging from `3` to `8`; default: `6` |
| `width` | Decoding output width. When both `height` and `width` are `0`, the original stream size is used; default: `0` |
| `height` | Decoding output height; default: `0` |

`width` and `height` must either both be `0`, or both be even numbers greater than 0. Providing only one, an odd number, or a negative number raises a `ValueError`. A `ValueError` is also raised when `cache_count` or `buffer_count` is out of range, or when `url` does not start with `rtsp://`.

The specified width and height can only reduce the size; they cannot enlarge it. If either dimension is greater than the visible size of the stream, the constructor raises an `OSError`. No scaling is performed when the specified size is the same as the stream size. This size is the decoder's only output: both `get_frame()` and the NV12 data sent to the display use it. Scaling is performed by VDEC, and the player does not perform CPU scaling.

After `stop()`, call `init(url, ...)` with the same parameters to reconnect. Calling `init()` while playback is in progress raises an `OSError`. An `OSError` is raised when `init()`, `start()`, or `stop()` fails, and `0` is returned on success.

#### video_size

**Description**

Returns the stream picture size obtained through DESCRIBE, for example `(1920, 1080)`. Returns `(0, 0)` when the size is not yet known. This is the stream size, not the output size specified during construction, nor the screen window size.

**Syntax**

```python
width, height = client.video_size()
```

#### bind_info

**Description**

Returns the parameters for `Display.bind_layer`. The fields are the same as those of `Sensor.bind_info`.

| Field | Meaning |
| :-- | :-- |
| `src` | The player's own display channel `(mod, dev, chn)`, not the VDEC |
| `rect` | `(x, y, width, height)`. `x, y` are the layer position, while `width, height` are the image size passed to the layer |
| `pix_format` | The NV12 used by the video layer |

When `width` and `height` are omitted, the decoding output size is used: the output size specified by `init()` if there is one, or `video_size()` otherwise. The window must be the same size as the decoding output. When the sizes differ, the frame is not sent for display.

`x` and `y` must be non-negative even numbers. `width` and `height` may be omitted; when provided, they must be positive even numbers. An `OSError` is raised if `init()` has not been called, or if the picture size is not yet known.

Call this before `start()`. The order is the same as in the camera display example: first `bind_layer`, then `Display.init`, and then `start()`. To change the position or size after playback has started, first call `stop()`, then `Display.disable_layer`, and then call `bind_info` again. `start()` can also be called without calling `bind_info()`, in which case decoding is performed only for `get_frame()`.

**Syntax**

```python
info = client.bind_info(x=0, y=0, width=800, height=480)
Display.bind_layer(**info, layer=Display.LAYER_VIDEO1)
```

#### start

**Description**

Starts receiving the stream and decoding it. If a display layer has been bound, the picture is also sent to it. Returns `0` on success. An `OSError` is raised if `init()` has not been called, or if the previous `start()` has not yet been followed by `stop()`. `start()` can also be called without binding the display. The encoding is determined by SDP, and both H.264 and H.265 are accepted.

If the session is closed after the constructor returns but before the first `PLAY`, the receiving thread does not reconnect. `start()` first closes this session and then performs DESCRIBE again. An `OSError` is raised if this step fails. An initial DESCRIBE failure also does not trigger a reconnect; the constructor directly raises an `OSError`.

If the connection is broken after `PLAY` succeeds, the client retains the decoder and display binding, and the receiving thread reconnects. The interval starts at 1 second and doubles each time, up to a maximum of 5 seconds, with at most 3 attempts. After a successful `PLAY`, both the attempt count and the interval are reset. If all 3 attempts fail, reconnection is stopped, after which `get_frame()` and `check()` raise an `OSError`.

**Syntax**

```python
ret = client.start()
```

#### get_frame

**Description**

Obtains an image for use by AI. `timeout_ms` is the wait time in milliseconds. Returns an `image`, or `None` on timeout. An `OSError` is raised if `start()` has not been called. An `OSError("rtsp connection closed")` is raised when the connection has been closed and reconnection has been abandoned. The interpreter lock is released while waiting.

The image borrows the decoder's only RGB buffer. Its format is an RGB plane at the decoding output resolution. The shape of `to_numpy_ref()` is `(3, out_h, out_w)`, where `out_w` and `out_h` are the output dimensions of `init()`; when no output size is specified, they are the stream dimensions. The next `get_frame()` that waits, as well as `stop()` and `deinit()`, release this buffer. The `image` and the array obtained from it become invalid. Discard it after use within the loop, and do not retain it until the next `get_frame()`.

The client does not perform letterboxing or scale the image to the model input. RGB conversion is performed only when someone is waiting for `get_frame()`. Display uses `bind_layer` and does not send this RGB image to the video layer. If `get_frame()` is not called, a bound display continues to produce pictures.

**Syntax**

```python
frame = client.get_frame(timeout_ms=100)
if frame is not None:
    data = frame.to_numpy_ref()  # (3, out_h, out_w)
    # Read data here
frame = None
```

#### check

**Description**

Does not obtain a frame. Returns directly while reconnection is in progress. Raises `OSError("rtsp connection closed")` when reconnection has been abandoned. Programs that only bind the display and do not call `get_frame()` in their loop should call it periodically and exit after a failure.

**Syntax**

```python
check()
```

#### stop

**Description**

Stops receiving the stream and decoding, and releases the VDEC. Returns `0` on success. Returns `0` even if the client was not started. An `OSError` is raised if the underlying `stop` returns a nonzero value. It does not close `Display` or unbind the video layer. The client can subsequently be started again with `start()`.

**Syntax**

```python
ret = client.stop()
```

#### deinit

**Description**

Releases the client after `stop()` and frees a slot. Repeated calls have no effect. After release, this object can no longer call `init()` or `start()`. To change the address, call `init(url, ...)` after `stop()`; do not call `deinit()` first. Do not call `Display.deinit()`. The resources are also released when the object is garbage collected.

**Syntax**

```python
client.deinit()
```

#### Exit Sequence

First stop the player, then unbind the video layer, then release the client, and finally close the display:

```python
client.stop()
Display.disable_layer(Display.LAYER_VIDEO1)
client.deinit()
Display.deinit()
```

#### Usage Example

Display only, without obtaining frames:

```python
import time
from media.display import Display
from multimedia import RtspClient
from libs.Network import connect_network

_, ip = connect_network("lan")

client = None
started = False
display_inited = False
try:
    client = RtspClient(
        "rtsp://192.168.1.108:8554/test",
        cache_count=60,
        buffer_count=6,
        width=800,
        height=480)

    Display.bind_layer(
        **client.bind_info(x=0, y=0, width=800, height=480),
        layer=Display.LAYER_VIDEO1)
    Display.init(Display.ST7701, width=800, height=480, to_ide=False, osd_num=1)
    display_inited = True

    client.start()
    started = True
    while True:
        time.sleep(1)
        client.check()
except OSError as exc:
    print("rtsp failed:", exc)
finally:
    if started:
        client.stop()
    if display_inited:
        Display.disable_layer(Display.LAYER_VIDEO1)
    if client is not None:
        client.deinit()
    if display_inited:
        Display.deinit()
```

When the decoded picture must be sent to detection, call `get_frame()` within the loop. The width and height of the returned image are the `800 x 480` shown above, and AI then scales it to the model input itself. The boxes are drawn on an ARGB image of the same size as the window and displayed with `Display.show_image(..., layer=Display.LAYER_OSD0)`. See `src/canmv/resources/examples/21-AI-With-Others/rtsp_client_face_detect.py` for the complete process.

#### Multiple Streams

Up to 4 `RtspClient` instances can run simultaneously, aligned with the 4 VDEC channels. The 5th constructor raises an `OSError`. After one client calls `deinit()`, its slot becomes available and another client can be created. `start()` can be called without calling `bind_info()` and `Display.bind_layer`. In this case, the client only decodes and obtains images with `get_frame()`. It does not occupy a video layer, but still occupies a client slot.

For display, the available video layers are `Display.LAYER_VIDEO1`, `LAYER_VIDEO2`, and `LAYER_VIDEO3`. `LAYER_VIDEO0` cannot be used. Do not bind streams for which there are not enough layers; continue to use `get_frame()` for those streams. The `x + width` and `y + height` of each window must be within the screen, and the window width and height must equal that stream's decoding output.

Each stream is assigned separate input and output VBs. Multiple 1080p streams consume considerable resources, so set `width` and `height` to the window size for display and let VDEC reduce the size.

```python
left = RtspClient("rtsp://192.168.1.108:8554/cam0", width=400, height=480)
right = RtspClient("rtsp://192.168.1.108:8554/cam1", width=400, height=480)
detect = RtspClient("rtsp://192.168.1.108:8554/cam2", width=320, height=320)
Display.bind_layer(**left.bind_info(x=0, y=0, width=400, height=480), layer=Display.LAYER_VIDEO1)
Display.bind_layer(**right.bind_info(x=400, y=0, width=400, height=480), layer=Display.LAYER_VIDEO2)
Display.init(Display.ST7701, width=800, height=480, to_ide=False, osd_num=1)
left.start()
right.start()
detect.start()
frame = detect.get_frame(timeout_ms=100)
```

Call `stop()` and `deinit()` separately for each object. Call `Display.disable_layer` for each bound layer.

#### Limitations

- Up to 4 clients can run simultaneously. The 5th constructor raises an `OSError`. Another client can be created only after `deinit()` is called. Display binding is optional, but a client still occupies a slot even when it is not bound. The video layers are only `LAYER_VIDEO1` through `LAYER_VIDEO3`.
- UDP is not used, and audio is not played.
- Put the account in the address, or pass it through `username` and `password`. When the server returns 401, resend the request using Digest or Basic.
- The `width` and `height` specified during construction can only reduce the size or retain the stream size; they cannot enlarge it.
- The display window must be the same size as the decoding output; otherwise, the picture is not sent to the video layer.
- `get_frame()` does not scale the image to the detection model's input size.
- If playback is interrupted, it automatically reconnects. The interval starts at 1 second and doubles each time, up to a maximum of 5 seconds, with at most 3 attempts. After a successful `PLAY`, the attempt count and interval are reset. If it still fails, `get_frame()` and `check()` raise an `OSError`. An initial DESCRIBE failure does not trigger a reconnect; the constructor directly raises an `OSError`. If the connection is broken before `PLAY`, the subsequent `start()` reconnects.
