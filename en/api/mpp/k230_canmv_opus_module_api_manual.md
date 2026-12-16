# Opus Audio Codec API Reference

## Overview

`media.opus` encodes PCM samples into Opus packets or decodes packets into PCM through the MPP audio channel.

**Import:**

```python
from media import opus
```

## Encoder

### Description

`Encoder` is used to create an audio encoding (AENC) channel.

### Lifecycle

1. Create an encoder instance and call `create()` to allocate resources and open the channel.
2. Use `encode()` to encode PCM frames provided by the application. If audio input is received through a bound channel, use `get_stream()` instead.
3. Call `destroy()` to ***destroy*** the encoder and release all resources.

### `Encoder.__init__`

**Syntax**

```python
opus.Encoder(channels, sample_rate, bitrate, frames_per_buffer)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `channels` | Number of audio channels (e.g., 1 or 2) |
| `sample_rate` | Sample rate in Hz. Supports 8000, 12000, 16000, 24000, or 48000 |
| `bitrate` | Target encoding bitrate in bps |
| `frames_per_buffer` | Number of samples per audio buffer frame |

**Return Value**

Returns an `Encoder` instance (not yet initialized; `create()` must be called to allocate resources).

### Encoder.create

**Description**

Allocates media resources and creates an audio encoding channel. It must be called before encoding.

**Syntax**

```python
encoder.create()
```

**Parameters**

None.

**Return Value**

None. Raises `ValueError` if no channels are available or channel creation fails.

### Encoder.encode

**Description**

Encodes a block of PCM audio data and immediately returns the compressed Opus output (synchronous send + receive).

**Syntax**

```python
encoded_data = encoder.encode(frame_data)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `frame_data` | PCM audio data to encode (bytes) |

**Return Value**

Opus-encoded audio data (bytes).

### Encoder.get_stream

**Description**

Gets a packet from an encoding channel with a bound audio input. `encode()` has already retrieved the corresponding packet; subsequently calling `get_stream()` waits for the next packet and raises `ValueError` on timeout.

**Syntax**

```python
encoded_data = encoder.get_stream(timeout=1000)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `timeout` | Timeout for the get operation (milliseconds). Defaults to `1000`. |

**Return Value**

Opus-encoded audio data (bytes).

### Encoder.destroy

**Description**

Destroys the encoder channel and releases all allocated media resources.

**Syntax**

```python
encoder.destroy()
```

**Parameters**

None.

**Return Value**

None.

## Decoder（Decoder）

### Description

`Decoder` is used to create an audio decoding (ADEC) channel.

### Lifecycle

1. Create a decoder instance and call `create()` to allocate resources and open the channel.
2. Use `decode()` in the application to obtain PCM bytes, or use `send_stream()` to send audio to the bound output channel.
3. Call `destroy()` to ***destroy*** the decoder and release all resources.

### `Decoder.__init__`

**Syntax**

```python
opus.Decoder(channels, sample_rate, frames_per_buffer)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `channels` | Number of audio channels |
| `sample_rate` | Sampling rate in Hz. Supports 8000, 12000, 16000, 24000, or 48000 |
| `frames_per_buffer` | Number of samples per audio buffer frame |

**Return Value**

Returns a `Decoder` instance (not yet initialized; `create()` must be called to allocate resources).

### Decoder.create

**Description**

Allocates media resources and creates an audio decoding channel. Must be called before decoding.

**Syntax**

```python
decoder.create()
```

**Parameters**

None.

**Return Value**

None. Raises `ValueError` if no channel is available or channel creation fails.

### Decoder.decode

**Description**

Decodes Opus-compressed audio frames and immediately returns PCM output (synchronous send + receive).

**Syntax**

```python
pcm_data = decoder.decode(stream_data)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `stream_data` | Opus-encoded audio data to decode (bytes) |

**Return Value**

Decoded PCM audio data (bytes).

### Decoder.send_stream

**Description**

Submits an Opus packet without retrieving PCM frames. This method is suitable for scenarios where audio output is already bound. For channel binding, see `MediaManager.link()` in `resources/examples/02-Media/acodec.py`.

**Syntax**

```python
decoder.send_stream(stream_data)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `stream_data` | Opus-encoded audio data to send (bytes) |

**Return Value**

None.

### Decoder.destroy

**Description**

Destroys the decoder channel and releases all allocated media resources.

**Syntax**

```python
decoder.destroy()
```

**Parameters**

None.

**Return Value**

None.

## Usage Example

```python
from media import opus

# --- Encoding ---
enc = opus.Encoder(channels=1, sample_rate=16000, bitrate=32000, frames_per_buffer=320)
enc.create()
try:
    pcm_chunk = b'\x00' * 640  # 320 samples * 2 bytes per sample (16-bit PCM)
    opus_frame = enc.encode(pcm_chunk)
    print(f"Encoded {len(opus_frame)} bytes of Opus data")
finally:
    enc.destroy()

# --- Decoding ---
dec = opus.Decoder(channels=1, sample_rate=16000, frames_per_buffer=320)
dec.create()
try:
    pcm_out = dec.decode(opus_frame)
    print(f"Decoded {len(pcm_out)} bytes of PCM data")
finally:
    dec.destroy()
```

## Related References

- `resources/examples/02-Media/ogg.py` — OGG container and Opus audio
- `resources/examples/02-Media/acodec.py` — Audio codec example
- [Audio Module API](k230_canmv_audio_module_api_manual.md) — MicroPython audio stream API
