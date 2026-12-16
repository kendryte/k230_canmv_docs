# Audio Acquisition, Playback, and Encoding/Decoding API Reference

## Overview

This manual aims to provide a detailed introduction to the CanMV audio module and guide developers on how to implement audio acquisition and playback by calling Python API interfaces.

## API Reference

### wave

The `wave` module provides a convenient way to read and process WAV files.

- The `wave.open` function can open a WAV file and return the corresponding class object.
- The `wave.Wave_read` class provides methods for obtaining WAV file metadata (such as sample rate, sample points, number of channels, and sampling precision) and reading WAV audio data from a file.
- The `wave.Wave_write` class provides methods for setting WAV file metadata (such as sample rate, sample points, number of channels, and sampling precision) and saving PCM audio data to a WAV file.

This module can be used in conjunction with the `pyaudio` module to easily play and capture WAV file audio and save WAV audio files.

#### open

**Description**

Opens a WAVE file to read or write audio data.

**Syntax**

```python
open(f, mode=None)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| f | File name |
| mode | Open mode ('r', 'rb', 'w', 'wb') |

**Return Value**

| Return Value | Description |
| --- | --- |
| Wave_read or Wave_write class object | Success |
| Other | Failure; an exception is raised |

#### wave.Wave_read

The `Wave_read` class provides methods for obtaining WAV file metadata (such as sample rate, sample points, number of channels, and sampling precision) and reading WAV audio data from a file.

##### get_channels

**Description**

Gets the number of channels.

**Syntax**

```python
get_channels()
```

**Parameters**

None.

**Return Value**

| Return Value | Description |
| --- | --- |
| >0 | Success |
| 0 | Failure |

##### get_sampwidth

**Description**

Gets the sampling byte length.

**Syntax**

```python
get_sampwidth()
```

**Parameters**

None.

**Return Value**

| Return Value | Description |
| --- | --- |
| >0 (the valid range [1, 2, 3, 4] corresponds to sampling precisions [8, 16, 24, 32], respectively) | Success |
| 0 | Failure |

##### get_framerate

**Description**

Gets the sampling frequency.

**Syntax**

```python
get_framerate()
```

**Parameters**

None.

**Return Value**

| Return Value | Description |
| --- | --- |
| >0 (the valid range is (8000~192000)) | Success |
| 0 | Failure |

##### read_frames

**Description**

Reads frame data.

**Syntax**

```python
read_frames(nframes)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| nframes | Frame length to read (number of channels × sampling precision per sample point / 8) |

**Return Value**

| Return Value | Description |
| --- | --- |
| bytes byte sequence | |

#### wave.Wave_write

The `Wave_write` class provides methods for setting metadata for WAV files (such as sample rate, number of samples, number of channels, and sample precision) and for saving PCM audio data to WAV files.

##### set_channels

**Description**

Sets the number of channels.

**Syntax**

```python
set_channels(nchannels)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| nchannels | Number of channels |

**Return Value**

None.

##### set_sampwidth

**Description**

Sets the sample byte length.

**Syntax**

```python
set_sampwidth(sampwidth)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| sampwidth | Sample byte length. The valid range [1, 2, 3, 4] corresponds to sample precisions [8, 16, 24, 32], respectively |

**Return Value**

None.

##### set_framerate

**Description**

Sets the sampling frequency.

**Syntax**

```python
set_framerate(framerate)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| framerate | Sampling frequency [8000~192000] |

**Return Value**

None.

##### write_frames

**Description**

Writes audio data.

**Syntax**

```python
write_frames(data)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| data | Audio data (bytes byte sequence) |

**Return Value**

None.

### pyaudio

The `pyaudio` module is used for audio processing and is responsible for capturing and playing binary PCM audio data. To play WAV files or save captured data as WAV files, it must be used in conjunction with the `wave` library. See the [example programs](#examples) section for details.

#### pyaudio.PyAudio

Manages multiple audio input and output channels, with each channel represented by a stream ( Stream) class object.

##### open

**Description**

Opens a stream ( Stream).

**Syntax**

```python
open(*args, **kwargs)
```

**Parameters**

Variable arguments. Refer to [`Stream.__init__`].

**Return Value**

| Return Value | Description |
| --- | --- |
| py:class:`Stream` | Success |
| Other | Failure; raises an exception |

##### close

**Description**

Closes a stream ( Stream).

**Syntax**

```python
close(stream)
```

**Parameters**

None.

**Return Value**

None.

**Notes**

This function calls the `close` method of the Stream object and removes the Stream object from the PyAudio object. Therefore, this function does not need to be called; you can call the Stream.close method directly instead.

##### terminate

**Description**

Releases audio resources. When PyAudio is no longer needed, this function must be called to release audio resources. If a vb block was allocated in the default constructor, it should be released in this function.

**Syntax**

```python
terminate()
```

**Parameters**

None.

**Return Value**

None.

**Notes**

This function calls the `close` method of the Stream object and removes the Stream object from the PyAudio object. Therefore, this function does not need to be called; you can call the Stream.close method directly instead.

#### pyaudio.Stream

When `output=True`, `PyAudio.open()` returns a `Write_stream`; otherwise, it returns a `Read_stream`. Both inherit from `Stream`.

##### `__init__`

**Description**

Constructor.

**Syntax**

```python
__init__(
            PA_manager,
            rate,
            channels,
            format,
            input=False,
            output=False,
            input_device_index=None,
            output_device_index=None,
            enable_codec=True,
            frames_per_buffer=1024,
            start=True,
            stream_callback=None,
            avsync=False)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| PA_manager | PyAudio class object |
| rate | Sampling rate |
| channels | Number of channels |
| format | Number of bytes per sample |
| input | Whether it is audio input. The default is False |
| output | Whether it is audio output. The default is False |
| input_device_index | Input path index [0,1]. The default is None (uses default path 0). 0: I2S path (the specific chain is determined by enable_codec: when enabled, it is the analog path of the built-in audio codec; when disabled, it is the I2S digital path); 1: PDM digital path |
| output_device_index | Output path index [0,1]. The default is None (uses default path 0). 0: I2S path (the specific chain is determined by enable_codec: when enabled, it is the analog path of the built-in audio codec; when disabled, it is the I2S digital path); 1: fixed to the I2S digital path |
| enable_codec | Whether to enable the built-in audio codec. The default is True |
| frames_per_buffer | Number of frames in each buffer |
| start | Whether to start immediately. The default is True |
| stream_callback | Input / output callback function |
| avsync | Hardware playback clock tracking for the output stream. The default is `False`. When obtaining playback timestamps, set `avsync=True` when opening the output stream. |

**Return Value**

None.

##### start_stream

**Description**

Starts the stream.

**Syntax**

```python
start_stream()
```

**Parameters**

None.

**Return Value**

None.

##### stop_stream

**Description**

Stops the stream.

**Syntax**

```python
stop_stream()
```

**Parameters**

None.

**Return Value**

None.

##### read（input stream）

```python
data = stream.read(chn=0, block=True)
```

Reads one frame of audio and returns `bytes`. `chn` specifies the PDM channel, while I2S uses the configured channels. When `block=True`, it waits for up to 1000 milliseconds; when `False`, it waits for up to 10 milliseconds. Returns `None` if the stream has not started or no frame is obtained.

##### last_timestamp（input stream）

**Description**

Returns the hardware capture timestamp of the most recently read frame, in microseconds.

**Syntax**

```python
last_timestamp()
```

**Parameters**

None.

**Return Value**

Timestamp value in microseconds.

##### write（output stream）

**Description**

Writes audio data to the output stream. The method splits the data into frames matching the audio frame size and sends each frame through the AO (audio output) subsystem.

**Syntax**

```python
write(data, pts_ms=None, timeout_ms=1000, cancel_cb=None)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| data | Audio data (bytes or bytearray) |
| pts_ms | Optional presentation timestamp (milliseconds) used for audio-video synchronization. When set, each frame's timestamp is calculated relative to `pts_ms`. |
| timeout_ms | AO transmission timeout for each frame (milliseconds). The default is `1000`. |
| cancel_cb | Optional callable with no arguments. If it returns `True`, the write is aborted and 0 is returned. |

**Return Value**

Returns `0` on success or cancellation, a nonzero error code if transmission fails, and `None` if the stream has not started.

##### get_play_pts（output stream）

**Description**

Set `output=True, avsync=True` when opening the output stream, and submit timestamped audio using `write(data, pts_ms=...)`. A valid playback clock is available only after the hardware begins playing these frames. Note: milliseconds are used when writing, while query results are in microseconds.

**Syntax**

```python
get_play_pts()
```

**Parameters**

None.

**Return Value**

Current playback position in microseconds, or `None` if the stream has not started or the query fails.

##### reset（output stream）

**Description**

Flushes AO audio from the queue and resets the hardware playback clock.

**Syntax**

```python
reset()
```

**Parameters**

None.

**Return Value**

None.

##### swap_left_right

**Description**

Swaps the left and right audio channels. Available for both input and output streams.

**Syntax**

```python
swap_left_right(state=True)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| state | `True` swaps the channels, and `False` restores them. The default is `True`. |

**Return Value**

None.

##### volume

**Description**

Gets or sets the volume.

**Syntax**

```python
volume(vol = None, channel = LEFT_RIGHT)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| vol | Volume value to set |
| channel | Channel selection: LEFT (left channel), RIGHT (right channel), LEFT_RIGHT (left and right channels) |

**Return Value**

When setting the volume, return value: None
When getting the volume, return value: ‌tuple

##### enable_audio3a（input stream）

**Description**

Enables audio 3A.

**Syntax**

```python
enable_audio3a(audio3a_value)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| audio3a_value | Audio 3A enable option: AUDIO_3A_ENABLE_ANS (audio noise reduction), AUDIO_3A_ENABLE_AGC (automatic gain control), AUDIO_3A_ENABLE_AEC (echo cancellation) |

**Return Value**

None.

<a id="examples"></a>

## Usage Examples

### Example of Capturing Audio and Saving It as a WAV File

```python
import os
from media.media import *   #Import the media module to initialize the vb buffer
from media.pyaudio import * #Import the pyaudio module to capture and play audio
import media.wave as wave   #Import the wav module to save and load wav audio files

def exit_check():
    try:
        os.exitpoint()
    except KeyboardInterrupt as e:
        print("user stop: ", e)
        return True
    return False

def record_audio(filename, duration):
    CHUNK = 44100//25  #Set the audio chunk value
    FORMAT = paInt16       #Set the sampling precision; supports 16bit(paInt16)/24bit(paInt24)/32bit(paInt32)
    CHANNELS = 2           #Set the number of channels; supports mono(1)/stereo(2)
    RATE = 44100           #Set the sampling rate

    try:
        p = PyAudio()
        MediaManager.init()    #Initialize the vb buffer

        #Create an audio input stream
        stream = p.open(format=FORMAT,
                        channels=CHANNELS,
                        rate=RATE,
                        input=True,
                        frames_per_buffer=CHUNK)

        stream.volume(vol=70, channel=LEFT)
        stream.volume(vol=85, channel=RIGHT)
        print("volume :",stream.volume())

        #Enable the audio 3A function: automatic noise suppression (ANS)
        stream.enable_audio3a(AUDIO_3A_ENABLE_ANS)

        frames = []
        #Capture audio data and store it in a list
        for i in range(0, int(RATE / CHUNK * duration)):
            data = stream.read()
            frames.append(data)
            if exit_check():
                break
        #Save the data in the list to a wav file
        wf = wave.open(filename, 'wb') #Create a wav file
        wf.set_channels(CHANNELS) #Set the number of wav channels
        wf.set_sampwidth(p.get_sample_size(FORMAT))  #Set the wav sampling precision
        wf.set_framerate(RATE)  #Set the wav sampling rate
        wf.write_frames(b''.join(frames)) #Store the wav audio data
        wf.close() #Close the wav file
    except BaseException as e:
            print(f"Exception {e}")
    finally:
        stream.stop_stream() #Stop capturing audio data
        stream.close()#Close the audio input stream
        p.terminate()#Release the audio object
        MediaManager.deinit() #Release the vb buffer

if __name__ == "__main__":
    os.exitpoint(os.EXITPOINT_ENABLE)
    print("Audio example started")
    record_audio('/sdcard/examples/test.wav', 5)  # Record a WAV file
```

### Example of Playing a WAV File

```python
import os
from media.media import *   #Import the media module to initialize the vb buffer
from media.pyaudio import * #Import the pyaudio module to capture and play audio
import media.wave as wave   #Import the wav module to save and load wav audio files

def exit_check():
    try:
        os.exitpoint()
    except KeyboardInterrupt as e:
        print("user stop: ", e)
        return True
    return False

def play_audio(filename):
    try:
        wf = wave.open(filename, 'rb')#Open the wav file
        CHUNK = int(wf.get_framerate()/25)#Set the audio chunk value

        p = PyAudio()
        MediaManager.init()    #Initialize the vb buffer

        #Create an audio output stream; all audio parameters are obtained from the wave
        stream = p.open(format=p.get_format_from_width(wf.get_sampwidth()),
                    channels=wf.get_channels(),
                    rate=wf.get_framerate(),
                    output=True,frames_per_buffer=CHUNK)

        #Set the volume of the audio output stream
        stream.volume(vol=85)

        data = wf.read_frames(CHUNK)#Read one frame of data from the wav file

        while data:
            stream.write(data)  #Write the frame data to the audio output stream
            data = wf.read_frames(CHUNK) #Read one frame of data from the wav file
            if exit_check():
                break
    except BaseException as e:
            print(f"Exception {e}")
    finally:
        stream.stop_stream() #Stop the audio output stream
        stream.close()#Close the audio output stream
        p.terminate()#Release the audio object
        wf.close()#Close the wav file

        MediaManager.deinit() #Release the vb buffer

if __name__ == "__main__":
    os.exitpoint(os.EXITPOINT_ENABLE)
    print("Audio example started")
    play_audio('/sdcard/examples/test.wav')  # Play the WAV file
```

## Summary

Through this manual, developers can easily use the CanMV audio module to implement audio playback and capture. This module combines the advantages of the `wave` and `pyaudio` libraries, providing convenient interfaces and clear API documentation to facilitate the rapid development of audio-related projects.
