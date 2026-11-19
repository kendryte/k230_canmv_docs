# Image Preprocessing (Ai2d) API Reference

## Overview

This manual is intended to guide developers using MicroPython to develop AI Demos, building preprocessing pipelines to configure and execute preprocessing on input images using `nncase_runtime.ai2d`. This module encapsulates the preprocessing methods supported by `ai2d` and provides methods to build and run the preprocessing process.

## API Reference

### Constructor

**Description**

Ai2d constructor.

**Syntax**

```python
from libs.AI2D import Ai2d

my_ai2d = Ai2d(debug_mode=0)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| debug_mode | Debug timer mode, int type, 0 is no time, 1 is time; default is 0 |

**Return Value**

| Return Value | Description |
| --- | --- |
| Ai2d | Ai2d instance |

### set_ai2d_dtype

**Description**

Sets the data type and data format of ai2d preprocessing input and output.

**Syntax**

```python
import ulab.numpy as np

my_ai2d.set_ai2d_dtype(input_format=nn.ai2d_format.NCHW_FMT,output_format=nn.ai2d_format.NCHW_FMT,input_type=np.uint8,output_type=np.uint8)

my_ai2d.set_ai2d_dtype(nn.ai2d_format.RGB_packed, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| input_format | Preprocessing input data format; mandatory, see [ai2d_format](#ai2d_format) for available values |
| output_format | Preprocessing output data format; mandatory, see [ai2d_format](#ai2d_format) for available values |
| input_type | Preprocessing input data type; mandatory, select `np.uint8` and `np.float` according to the data type |
| output_type | Preprocessing output data type; mandatory, select `np.uint8` and `np.float` according to the data type |

**Return Value**

None.

### crop

**Description**

crop preprocessing configuration method.

**Syntax**

```python
my_ai2d.crop(0,0,200,300)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| start_x | Starting pixel in the width direction, int type; required |
| start_y | Starting pixel in the height direction, int type; required |
| width | Crop length in the width direction, int type; required |
| height | Crop length in the height direction, int type; required |

**Return Value**

None.

### shift

**Description**

shift preprocessing configuration method.

**Syntax**

```python
my_ai2d.shift(shift_val=2)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| shift_val | Number of bits to shift right, int type; required |

**Return Value**

None.

### pad

**Description**

padding preprocessing configuration method.

**Syntax**

```python
my_ai2d.pad(paddings=[0,0,0,0,5,5,15,15],pad_mode=0,pad_val=[114,114,114])
```

**Parameters**

| Parameter | Description |
| --- | --- |
| paddings | List type, specifying the padding on both sides of each dimension. For a 4-dimensional NCHW image, pass 8 values: before and after for N, C, H, and W. Typically only H and W are padded; required |
| pad_mode | Only constant padding is supported; set this to 0; required |
| pad_val | List type, three-channel values filled with each pixel location, such as [114,114,114], [0,0,0]; required |

**Return Value**

None.

### resize

**Description**

resize preprocessing configuration method.

**Syntax**

```python
my_ai2d.resize(interp_method=nn.interp_method.tf_bilinear, interp_mode=nn.interp_mode.half_pixel)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| interp_method | resize interpolation method; mandatory, determined based on `interp_method` |
| interp_mode | resize mode; mandatory, determined based on `interp_mode` |

**Return Value**

None.

### affine

**Description**

affine preprocessing configuration method.

**Syntax**

```python
affine_matrix=[0.2159457, -0.031286, -59.5312, 0.031286, 0.2159457, -35.30719]
my_ai2d.affine(interp_method=nn.interp_method.cv2_bilinear,crop_round=0, bound_ind=0, bound_val=127, bound_smooth=1,M=affine_matrix)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| interp_method | resize interpolation method; required |
| crop_round | Coordinate rounding method, 0 or 1, uint32_t type; required, usually set to 0 |
| bound_ind | Border pixel processing mode, 0 or 1, uint32_t type; required, usually set to 0 |
| bound_val | Boundary fill value, uint32_t type; required, set to 127 |
| bound_smooth | Border smoothing, 0 or 1, uint32_t type; required, set to 1 |
| M | List obtained from the vector corresponding to the affine transformation matrix, transformed by a 2*3 matrix, see the example above; required |

**Return Value**

None.

### build

**Description**

Constructs the preprocessor according to the configured preprocessing methods.

**Syntax**

```python
my_ai2d=Ai2d(debug_mode=0)
my_ai2d.resize(nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)
my_ai2d.build([1,3,512,512],[1,3,640,640])
```

**Parameters**

| Parameter | Description |
| --- | --- |
| ai2d_input_shape | ai2d input data shape; mandatory |
| ai2d_output_shape | ai2d output data shape; mandatory |

**Return Value**

None.

### run

**Description**

Executes the preprocessing process using the configured ai2d preprocessor, and returns `nncase_runtime.tensor`.

**Syntax**

```python
ai2d_output_tensor=my_ai2d.run(img)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| input_np | Pre-process input data, `ulab.numpy.ndarray` type; mandatory |

**Return Value**

| Return Value | Description |
| --- | --- |
| ai2d_output_tensor | Data after ai2d preprocessing |

```{admonition} Note
:class: warning
`run` returns the output tensor **reused** by the `Ai2d` instance; the next `run` will directly overwrite its contents. Therefore, do not `release()` the tensor yourself, and do not save its reference across frames; if you need to keep the result of a certain frame, please copy it out first.
```

### deinit

**Description**

Releases the builder, input/output tensors, and ai2d native objects held by the `Ai2d` instance. Must be called when the AI program exits or when the preprocessing configuration needs to be rebuilt.

**Syntax**

```python
my_ai2d.deinit()
```

**Parameters**

None.

**Return Value**

None.

```{admonition} Message
:class: note
- Successfully released resources can have `deinit()` called repeatedly without error.
- If a resource fails to be released, `Ai2d` will retain it for the next `deinit()` retry and throw the first failed exception; the remaining resources will still be attempted to be released.
- Custom AI classes that inherit `AIBase` and create **multiple** `Ai2d` instances (e.g., detection + alignment two-level preprocessing) need to override `deinit()` to release them one by one, then call `super().deinit()`, refer to [AI Demo Documentation](../../example/ai/ai_demo_user_manual.md).
```

## Data Types and Constants

### ai2d_format

`set_ai2d_dtype` It's... `input_format` / `output_format` Parameter value, 6 in total, all located `nn.ai2d_format` Bottom:

| Constant | Meaning | Can be Input | Can be Output |
| --- | --- | --- | --- |
| `nn.ai2d_format.YUV420_NV12` | YUV420 NV12 format | ✅ | ✅ |
| `nn.ai2d_format.YUV420_NV21` | YUV420 NV21 format | ✅ | ✅ |
| `nn.ai2d_format.YUV420_I420` | YUV420 I420 format | ✅ | ✅ |
| `nn.ai2d_format.NCHW_FMT` | NCHW planar layout (RGB planar) | ✅ | ✅ |
| `nn.ai2d_format.RGB_packed` | HWC packed layout (RGB packed) | ✅ | ✅ |
| `nn.ai2d_format.RAW16` | 16-bit single channel, scenarios such as depth maps | ✅ | ✅ |

Common input/output combinations:

| Input Format | Output Format | Description |
| --- | --- | --- |
| `YUV420_NV12` | `NCHW_FMT` / `YUV420_NV12` | Camera YUV data directly converted to model input |
| `YUV420_NV21` | `NCHW_FMT` / `YUV420_NV21` | |
| `YUV420_I420` | `NCHW_FMT` / `YUV420_I420` | |
| `NCHW_FMT` | `NCHW_FMT` | **Most commonly used**, the RGBP888 data obtained by `pl.get_frame()` is in this layout |
| `RGB_packed` | `NCHW_FMT` / `RGB_packed` | HWC data (such as RGB888 obtained by `to_numpy_ref()`) converted to planar layout |
| `RAW16` | `RAW16` / `NCHW_FMT` | Used with `shift` to handle 16-bit data such as depth maps |

```{admonition} Note
:class: warning
The constant names in the table must be written exactly as shown. There is no constant such as `nn.ai2d_format.RGB_planar`; please use `NCHW_FMT` for planar layout.
```

### interp_method

The interpolation method in the resize preprocessing method. Listed as follows:

| Method | Description | Notes |
| --- | --- | --- |
| nn.interp_method.tf_nearest | tf's nearest neighbor interpolation | |
| nn.interp_method.tf_bilinear | tf's bilinear interpolation | |
| nn.interp_method.cv2_nearest | cv2's nearest neighbor interpolation | |
| nn.interp_method.cv2_bilinear | cv2's bilinear interpolation | |

### interp_mode

| Mode | Description | Notes |
| --- | --- | --- |
| nn.interp_mode.none | No special alignment strategy | |
| nn.interp_mode.align_corner | Forced corner alignment | |
| nn.interp_mode.half_pixel | Center alignment | |

## Usage Example

```{attention}
(1) Affine and Resize functions are mutually exclusive and cannot be enabled simultaneously;
(2) The input format for the Shift function can only be Raw16;
(3) Pad value is configured per channel, and the number of corresponding list elements must equal the number of channels;
(4) When multiple functions are configured, the execution order is Crop->Shift->Resize/Affine->Pad, and parameter configuration should match this order; if this order is not met, multiple Ai2d instances need to be initialized to implement the preprocessing process;
```

The following is the example program:

```python
from libs.PipeLine import PipeLine
from libs.Utils import *
from libs.AI2D import Ai2d
from media.media import *
import nncase_runtime as nn
import ulab.numpy as np
import gc
import sys,os

if __name__ == "__main__":
    # Display mode, "auto" automatically selects the display driver according to the development board model; you can also explicitly specify "hdmi"/"lcd"/"st7701", etc.
    display_mode="auto"
    # None indicates using the default resolution of the display driver; enter [width, height] when specifying one
    display_size=None

    # Initialize PipeLine for the image processing pipeline
    pl = PipeLine(rgb888p_size=[512,512], display_size=display_size, display_mode=display_mode)
    pl.create()  # Create a PipeLine instance
    display_size = pl.get_display_size()    # Obtain the actual display resolution after create
    my_ai2d=Ai2d(debug_mode=0) # Initialize an Ai2d instance
    # The input and output formats and data types must be explicitly set; Ai2d does not provide default values
    my_ai2d.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)
    # Configure the resize preprocessing method
    my_ai2d.resize(nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)
    # Build the preprocessing process
    my_ai2d.build([1,3,512,512],[1,3,640,640])
    try:
        while True:
            os.exitpoint()                      # Check for an exit signal
            with ScopedTiming("total",1):
                img = pl.get_frame()            # Get the current frame data
                print(img.shape)                # The original image shape is [3,512,512], and get_frame returns three-dimensional CHW data
                ai2d_output_tensor=my_ai2d.run(img) # Execute resize preprocessing
                ai2d_output_np=ai2d_output_tensor.to_numpy() # Type conversion
                print(ai2d_output_np.shape)        # The shape after preprocessing is [1,3,640,640]
                gc.collect()                    # Garbage collection
    except Exception as e:
        sys.print_exception(e)                  # Print exception information
    finally:
        my_ai2d.deinit()                        # Release ai2d resources
        pl.destroy()                            # Destroy the PipeLine instance
```

In the above code, the resize preprocessing method is defined, with preprocessing input resolution of (512,512) and preprocessing output resolution of (640,640).
