# WebRTC Communication (`webrtc`) API Reference

## Overview

`webrtc` is CanMV's native MicroPython wrapper around libpeer. It provides a background protocol worker thread that handles ICE, DTLS-SRTP, and RTP; the Python application is responsible for HTTP/other signaling, video encoding, and media sending.

The module is controlled by `CONFIG_ENABLE_MODULE_WEBRTC`, is enabled by default, and depends on libpeer. Each MicroPython runtime can create only one `PeerConnection` at a time; creating another while an existing connection has not been closed raises `OSError(EBUSY)`.

The accompanying LAN camera example can be found in [WebRTC Camera](../../example/media/webrtc.md).

## Constants

### SDP Types

| Constant | Meaning |
| :-- | :-- |
| `SDP_TYPE_OFFER` | SDP Offer |
| `SDP_TYPE_ANSWER` | SDP Answer |

### Codec Types

| Constant | Meaning |
| :-- | :-- |
| `CODEC_NONE` | The corresponding media type is disabled |
| `CODEC_H264` | H.264 video |
| `CODEC_H265` | H.265 video |
| `CODEC_OPUS` | Opus audio payload |
| `CODEC_PCMA` | G.711 A-law audio payload |
| `CODEC_PCMU` | G.711 u-law audio payload |

Setting the audio codec type does not automatically encode PCM as Opus/PCMA/PCMU; the data passed to `send_audio()` must already be encoded.

### Connection States

| Constant | Meaning |
| :-- | :-- |
| `STATE_CLOSED` | Closed |
| `STATE_NEW` | Created, but SDP negotiation has not been completed |
| `STATE_CHECKING` | ICE connectivity checks are in progress |
| `STATE_CONNECTED` | ICE is connected and the DTLS handshake is in progress |
| `STATE_COMPLETED` | DTLS-SRTP is complete and media can be sent |
| `STATE_FAILED` | ICE or DTLS failed |
| `STATE_DISCONNECTED` | Connection interrupted |

## API Reference

### PeerConnection

#### Constructor

**Description**

**Syntax**

```python
import webrtc

peer = webrtc.PeerConnection(
    video_codec=webrtc.CODEC_H265,
    audio_codec=webrtc.CODEC_NONE,
    audio_sample_rate=48000,
    ice_server=None,
    ice_username=None,
    ice_credential=None,
)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `video_codec` | `CODEC_NONE`, `CODEC_H264`, or `CODEC_H265`; default: `CODEC_H265` |
| `audio_codec` | `CODEC_NONE`, `CODEC_OPUS`, `CODEC_PCMA`, or `CODEC_PCMU`; default: `CODEC_NONE` |
| `audio_sample_rate` | Audio sample rate; must be greater than 0; default: `48000` |
| `ice_server` | Optional STUN/TURN server address; default: `None` |
| `ice_username` | Optional ICE server username; default: `None` |
| `ice_credential` | Optional ICE server credentials; default: `None` |

After construction, the module starts a background protocol thread. LAN video usually does not require configuring `ice_server`.

#### SDP and ICE

```python
offer = peer.create_offer()
answer = peer.create_answer()
peer.set_remote_description(answer_sdp, webrtc.SDP_TYPE_ANSWER)
result = peer.add_ice_candidate(candidate_sdp)
```

| Method | Description |
| :-- | :-- |
| `create_offer()` | Creates a local SDP Offer and returns a `str`. Calling it again closes the current connection and starts a new Offer. |
| `create_answer()` | Creates an SDP Answer after the remote Offer has been set and returns a `str`. |
| `set_remote_description(sdp, type=SDP_TYPE_ANSWER)` | Sets the remote SDP; candidate addresses in non-trickle scenarios can be included directly in the SDP. |
| `add_ice_candidate(candidate)` | Parses and adds a remote candidate, returning `0` on success. |

#### Media Sending

```python
peer.send_video(venc_data, timestamp_us)
peer.send_audio(encoded_audio, timestamp_us)
```

| Method | Parameters | Description |
| :-- | :-- | :-- |
| `send_video(data, timestamp_us)` | Buffer, microsecond timestamp | Sends an Annex-B H.264/H.265 VENC bitstream and returns the underlying send result. |
| `send_audio(data, timestamp_us)` | Encoded buffer, microsecond timestamp | Sends an audio payload corresponding to `audio_codec`. |

Send media only after `is_connected()` returns `True`. A new receiver requires a keyframe and codec parameter sets: H.264 sends SPS/PPS, H.265 sends VPS/SPS/PPS, followed by an I-frame.

#### State and Closing

```python
print(peer.state())       # Integer state constant
print(peer.state_name())  # For example, "COMPLETED"
if peer.is_connected():
    pass
peer.close()
```

| Method | Description |
| :-- | :-- |
| `state()` | Returns the current state as an integer. |
| `state_name()` | Returns the current state name. |
| `is_connected()` | Returns `True` only when the state is `STATE_COMPLETED`. |
| `close()` | Stops the background thread, destroys the PeerConnection, and releases libpeer resources; it can be called repeatedly. |

`PeerConnection` is also closed when garbage collected, but the application should explicitly call `close()` in a `finally` block.

## Typical Signaling Flow

The following shows the minimal device-side Offer flow. The implementation of the HTTP server is determined by the application.

```python
peer = webrtc.PeerConnection(video_codec=webrtc.CODEC_H265)
try:
    offer_sdp = peer.create_offer()
    # Return offer_sdp to the browser.
    # After receiving the answer_sdp POSTed by the browser:
    peer.set_remote_description(answer_sdp)

    while not peer.is_connected():
        time.sleep_ms(10)

    # Send the H.265 Annex-B data obtained from Encoder.GetStream().
finally:
    peer.close()
```

The complete example also handles browser mDNS candidate addresses, premature HTTP client disconnects, encoding parameter set caching, requesting IDRs when the connection is established, and network interface selection.

## Notes

- The WebRTC camera example uses H.265, `512 Kbit/s`, and no audio by default. When the browser does not support H.265, change `VIDEO_CODEC` in the example to `"h264"`.
- This module does not create a camera, VENC, or HTTP service; the application must manage these resources itself.
- `send_video()` synchronizes with the background protocol thread when sending. Do not call it while holding other long-lived locks.
- For public networks or complex NAT scenarios, configure STUN/TURN and implement an authenticated signaling service; the example's HTTP service is suitable only for trusted LANs.
