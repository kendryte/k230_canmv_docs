# Opus 音频编解码 API 参考

## 概述

`media.opus` 通过 MPP 音频通道将 PCM 采样编码为 Opus 数据包，或将数据包解码为 PCM。

**导入：**

```python
from media import opus
```

## Encoder（编码器）

### 描述

`Encoder` 用于创建音频编码（AENC）通道。

### 生命周期

1. 创建编码器实例并调用 `create()` 分配资源并打开通道。
2. 使用 `encode()` 编码应用提供的 PCM 帧。如果通过绑定通道接收音频输入，则改用 `get_stream()`。
3. 调用 `destroy()` ***销毁*** 并释放所有资源。

### `Encoder.__init__`

**语法**

```python
opus.Encoder(channels, sample_rate, bitrate, frames_per_buffer)
```

**参数**

| 参数名称 | 描述 |
| --- | --- |
| `channels` | 音频通道数（如 1 或 2） |
| `sample_rate` | 采样率，单位 Hz。支持 8000、12000、16000、24000 或 48000 |
| `bitrate` | 目标编码比特率，单位 bps |
| `frames_per_buffer` | 每个音频缓冲区帧的采样数 |

**返回值**

返回一个 `Encoder` 实例（尚未初始化；需调用 `create()` 分配资源）。

### Encoder.create

**描述**

分配媒体资源并创建音频编码通道。必须在编码前调用。

**语法**

```python
encoder.create()
```

**参数**

无。

**返回值**

无。如果没有可用通道或通道创建失败，则抛出 `ValueError`。

### Encoder.encode

**描述**

编码一块 PCM 音频数据并立即返回 Opus 压缩输出（同步发送 + 接收）。

**语法**

```python
encoded_data = encoder.encode(frame_data)
```

**参数**

| 参数名称 | 描述 |
| --- | --- |
| `frame_data` | 要编码的 PCM 音频数据（bytes） |

**返回值**

Opus 编码的音频数据（bytes）。

### Encoder.get_stream

**描述**

从已绑定音频输入的编码通道获取一个数据包。`encode()` 已取回对应的数据包，随后调用 `get_stream()` 会等待下一个数据包，超时抛出 `ValueError`。

**语法**

```python
encoded_data = encoder.get_stream(timeout=1000)
```

**参数**

| 参数名称 | 描述 |
| --- | --- |
| `timeout` | 获取操作的超时时间（毫秒）。默认 `1000`。 |

**返回值**

Opus 编码的音频数据（bytes）。

### Encoder.destroy

**描述**

销毁编码器通道并释放所有已分配的媒体资源。

**语法**

```python
encoder.destroy()
```

**参数**

无。

**返回值**

无。

## Decoder（解码器）

### 描述

`Decoder` 用于创建音频解码（ADEC）通道。

### 生命周期

1. 创建解码器实例并调用 `create()` 分配资源并打开通道。
2. 在应用中使用 `decode()` 获取 PCM 字节，或使用 `send_stream()` 将音频送往绑定的输出通道。
3. 调用 `destroy()` ***销毁*** 并释放所有资源。

### `Decoder.__init__`

**语法**

```python
opus.Decoder(channels, sample_rate, frames_per_buffer)
```

**参数**

| 参数名称 | 描述 |
| --- | --- |
| `channels` | 音频通道数 |
| `sample_rate` | 采样率，单位 Hz。支持 8000、12000、16000、24000 或 48000 |
| `frames_per_buffer` | 每个音频缓冲区帧的采样数 |

**返回值**

返回一个 `Decoder` 实例（尚未初始化；需调用 `create()` 分配资源）。

### Decoder.create

**描述**

分配媒体资源并创建音频解码通道。必须在解码前调用。

**语法**

```python
decoder.create()
```

**参数**

无。

**返回值**

无。如果没有可用通道或通道创建失败，则抛出 `ValueError`。

### Decoder.decode

**描述**

解码 Opus 压缩音频帧并立即返回 PCM 输出（同步发送 + 接收）。

**语法**

```python
pcm_data = decoder.decode(stream_data)
```

**参数**

| 参数名称 | 描述 |
| --- | --- |
| `stream_data` | 要解码的 Opus 编码音频数据（bytes） |

**返回值**

解码后的 PCM 音频数据（bytes）。

### Decoder.send_stream

**描述**

提交一个 Opus 数据包，不取回 PCM 帧。此方法适用于已绑定音频输出的场景。通道绑定方式参见 `resources/examples/02-Media/acodec.py` 中的 `MediaManager.link()`。

**语法**

```python
decoder.send_stream(stream_data)
```

**参数**

| 参数名称 | 描述 |
| --- | --- |
| `stream_data` | 要发送的 Opus 编码音频数据（bytes） |

**返回值**

无。

### Decoder.destroy

**描述**

销毁解码器通道并释放所有已分配的媒体资源。

**语法**

```python
decoder.destroy()
```

**参数**

无。

**返回值**

无。

## 使用示例

```python
from media import opus

# --- 编码 ---
enc = opus.Encoder(channels=1, sample_rate=16000, bitrate=32000, frames_per_buffer=320)
enc.create()
try:
    pcm_chunk = b'\x00' * 640  # 320 个采样 * 每采样 2 字节（16 位 PCM）
    opus_frame = enc.encode(pcm_chunk)
    print(f"编码了 {len(opus_frame)} 字节的 Opus 数据")
finally:
    enc.destroy()

# --- 解码 ---
dec = opus.Decoder(channels=1, sample_rate=16000, frames_per_buffer=320)
dec.create()
try:
    pcm_out = dec.decode(opus_frame)
    print(f"解码了 {len(pcm_out)} 字节的 PCM 数据")
finally:
    dec.destroy()
```

## 相关参考

- `resources/examples/02-Media/ogg.py` — OGG 容器与 Opus 音频
- `resources/examples/02-Media/acodec.py` — 音频编解码示例
- [音频模块 API](k230_canmv_audio_module_api_manual.md) — MicroPython 音频流 API
