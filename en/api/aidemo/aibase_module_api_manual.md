# AI Application Base Class (AIBase) API Reference

## Overview

This manual is intended to guide developers in building a complete AI inference pipeline when developing AI Demos with MicroPython, implementing the full workflow from loading the model, preprocessing, inference, obtaining model output, to post-processing. This module encapsulates the inference process of a single model, wrapping preprocessing, inference, and output retrieval operations within the framework. Developers only need to focus on preprocessing configuration and post-processing when developing AI applications.

## API Reference

### Constructor

**Description**

AIBase constructor. Initializes the AI program to obtain the image resolution and display-related parameters.

**Syntax**

```python
from libs.AIBase import AIBase

aibase=AIBase(kmodel_path="**.kmodel", model_input_size=[224,224], rgb888p_size=[1280,720], debug_mode=0)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| kmodel_path | kmodel model path; required |
| model_input_size | Model input resolution, list type, including width and height, e.g. [512,512]; required |
| rgb888p_size | AI program input image resolution, list type, including width and height, e.g. [1280,720]; required |
| debug_mode | Debug timing mode, int type, 0 means no timing, 1 means timing; default is 0 |

**Return Value**

| Return Value | Description | Notes |
| --- | --- | --- |
| AIBase | AIBase instance | This class is generally inherited as a parent class by subclasses, and AI Demo classes for different scenarios are written based on this class |

### get_kmodel_inputs_num

**Description**

Gets the number of inputs of the kmodel.

**Syntax**

```python
aibase.get_kmodel_inputs_num()
```

**Parameters**

None.

**Return Value**

| Return Value | Description |
| --- | --- |
| inputs_num | Number of kmodel inputs |

### get_kmodel_outputs_num

**Description**

Gets the number of outputs of the kmodel.

**Syntax**

```python
aibase.get_kmodel_outputs_num()
```

**Parameters**

None.

**Return Value**

| Return Value | Description |
| --- | --- |
| outputs_num | Number of kmodel outputs |

### preprocess

**Description**

Calls the ai2d preprocessing method defined in the subclass. If the preprocessing method cannot be implemented with ai2d or no preprocessing is needed, it needs to be overridden in the subclass.

**Syntax**

```python
aibase.preprocess(input_np)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| input_np | Data entered in `ulab.numpy.ndarray` format. Shape needs to match configuration in `Ai2d.build`; must be filled |

**Return Value**

| Return Value | Description |
| --- | --- |
| input_tensors | A list of length 1, whose element is the output tensor after ai2d preprocessing. This tensor is held by the `Ai2d` instance and **reused across frames**; the caller should not call `release()` on it themselves |

### inference

**Description**

Performs inference using the kmodel and obtains the model output.

**Syntax**

```python
results=aibase.inference(tensors)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| tensors | List of input tensors, arranged in the order of the model inputs, of type list; required. The ownership of the tensors remains with the caller, and this method does not release them. |

**Return Value**

| Return Value | Description |
| --- | --- |
| results | List of kmodel inference outputs; each output is in `ulab.numpy.ndarray` format |

### postprocess

**Description**

Post-processing interface definition. Since different AI applications require different post-processing steps, this method needs to be overridden in the subclass.

**Syntax**

```python
aibase.postprocess(results)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| results | A list of `ulab.numpy.ndarray` model outputs, arranged in output index order; required. The base class performs no parsing and is overridden by the subclass |

**Return Value**

| Return Value | Description |
| --- | --- |
| None | The base class implementation directly returns `None`; after being overridden by a subclass, it should return the post-processing result of the current task, which will be passed through as-is by `run()` |

### run

**Description**

The entire process of single-model inference, including preprocessing, inference, obtaining outputs, and post-processing. Returns the post-processing output, which is used to draw results on the Display.

**Syntax**

```python
res=aibase.run(input_np)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| input_np | Data entered in `ulab.numpy.ndarray` format. Shape needs to match the configuration in `Ai2d.build`; it must be filled. The data will be saved as `self.cur_img` and must remain valid until this process is completed |

**Return Value**

| Return Value | Description |
| --- | --- |
| res | The return value of the subclass's `postprocess()`, i.e. the post-processing result of the current task, which can be passed directly to `draw_result()` |

### deinit

**Description**

AIBase deinitialization method. Releases the kpu instance, input/output tensors, and Ai2d preprocessing resources in order, and returns the memory to the nncase memory pool. **Must be called** when the AI program exits or when switching models.

The specific approach is: first release the kpu (the interpreter holds references to the input/output tensors, which must be released before the tensors), then clear the tensor list and result list, then call `ai2d.deinit()`, and finally execute `gc.collect()` + `nncase_runtime.shrink_memory_pool()` + `gc.collect()`.

**Syntax**

```python
aibase.deinit()
```

**Parameters**

None.

**Return Value**

None.

```{admonition} Message
:class: note
- **No need to manually call `gc.collect()` and `shrink_memory_pool()` again**; `deinit()` already does this internally.
- **It is safe to call repeatedly**; the second call will return directly.
- If the release of a certain native resource fails, AIBase will retain the reference to that resource for the next `deinit()` retry, and will raise the first exception that occurred after attempting to release all other resources.
- If the subclass creates additional resources (for example, **multiple** `Ai2d` instances, or tensors created by `nn.from_numpy()` on its own), it needs to override `deinit()` to release these resources first, and then call `super().deinit()`.
```

**Subclass Override Example**

```python
class MyMultiStageApp(AIBase):
    def __init__(self, ...):
        super().__init__(kmodel_path, model_input_size, rgb888p_size, debug_mode)
        self.ai2d_pad = Ai2d(debug_mode)      # First-stage preprocessing
        self.ai2d_crop = Ai2d(debug_mode)     # Second-stage preprocessing
        self.ai2d = self.ai2d_pad             # Let the parent class manage one of them

    # Override deinit to release the ai2d that the parent class does not know about
    def deinit(self):
        with ScopedTiming("deinit", self.debug_mode > 0):
            self.ai2d_crop.deinit()
            super().deinit()      # The parent class is responsible for releasing the kpu, tensors, and self.ai2d
```

## Usage Example

```{attention}
The AIBase class is basically not used alone. It serves as the parent class for AI Demo application development, providing basic interfaces. Subclasses inherit from AIBase and override partial methods according to the task type to implement specific scenarios. During development, the draw_result method needs to be defined in the subclass to draw results according to the task.
```

Below is a face detection example program:

```python
from libs.PipeLine import PipeLine
from libs.Utils import *
from libs.AIBase import AIBase
from libs.AI2D import Ai2d
import os,sys,gc,time,random,utime
import ujson
from media.media import *
from time import *
import nncase_runtime as nn
import ulab.numpy as np
import image
import aidemo

# Custom face detection class that inherits from the AIBase base class
class FaceDetectionApp(AIBase):
    def __init__(self, kmodel_path, model_input_size, anchors, confidence_threshold=0.5, nms_threshold=0.2, rgb888p_size=[224,224], display_size=[1920,1080], debug_mode=0):
        super().__init__(kmodel_path, model_input_size, rgb888p_size, debug_mode)  # Call the constructor of the base class
        self.kmodel_path = kmodel_path  # Model file path
        self.model_input_size = model_input_size  # Model input resolution
        self.confidence_threshold = confidence_threshold  # Confidence threshold
        self.nms_threshold = nms_threshold  # NMS (non-maximum suppression) threshold
        self.anchors = anchors  # Anchor data used for object detection
        self.rgb888p_size = [ALIGN_UP(rgb888p_size[0], 16), rgb888p_size[1]]  # Image resolution provided by the sensor to the AI, with the width aligned to a multiple of 16
        self.display_size = [ALIGN_UP(display_size[0], 16), display_size[1]]  # Display resolution, with the width aligned to a multiple of 16
        self.debug_mode = debug_mode  # Whether to enable debug mode
        self.ai2d = Ai2d(debug_mode)  # Instantiate Ai2d for model preprocessing
        self.ai2d.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)  # Set the input/output formats and types of Ai2d

    # Configure preprocessing operations. Here pad and resize are used. Ai2d supports crop/shift/pad/resize/affine. For detailed code, open /sdcard/libs/AI2D.py
    def config_preprocess(self, input_image_size=None):
        with ScopedTiming("set preprocess config", self.debug_mode > 0):  # Timer, enabled when debug_mode is greater than 0
            ai2d_input_size = input_image_size if input_image_size else self.rgb888p_size  # Initialize the ai2d preprocessing configuration. It defaults to the size provided by the sensor to the AI and can be modified by setting input_image_size
            top, bottom, left, right = self.get_padding_param()  # Get the padding parameters
            self.ai2d.pad([0, 0, 0, 0, top, bottom, left, right], 0, [104, 117, 123])  # Pad the edges
            self.ai2d.resize(nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)  # Resize the image
            self.ai2d.build([1,3,ai2d_input_size[1],ai2d_input_size[0]],[1,3,self.model_input_size[1],self.model_input_size[0]])  # Build the preprocessing pipeline

    # Customize postprocessing for the current task. results is a list of model output arrays. Here, the face_det_post_process interface of the aidemo library is used
    def postprocess(self, results):
        with ScopedTiming("postprocess", self.debug_mode > 0):
            post_ret = aidemo.face_det_post_process(self.confidence_threshold, self.nms_threshold, self.model_input_size[1], self.anchors, self.rgb888p_size, results)
            if len(post_ret) == 0:
                return post_ret
            else:
                return post_ret[0]

    # Draw the detection results on the screen
    def draw_result(self, pl, dets):
        with ScopedTiming("display_draw", self.debug_mode > 0):
            if dets:
                pl.osd_img.clear()  # Clear the OSD image
                for det in dets:
                    # Convert the bounding box coordinates to the display resolution
                    x, y, w, h = map(lambda x: int(round(x, 0)), det[:4])
                    x = x * self.display_size[0] // self.rgb888p_size[0]
                    y = y * self.display_size[1] // self.rgb888p_size[1]
                    w = w * self.display_size[0] // self.rgb888p_size[0]
                    h = h * self.display_size[1] // self.rgb888p_size[1]
                    pl.osd_img.draw_rectangle(x, y, w, h, color=(255, 255, 0, 255), thickness=2)  # Draw a rectangle
            else:
                pl.osd_img.clear()

    # Get the padding parameters
    def get_padding_param(self):
        dst_w = self.model_input_size[0]  # Model input width
        dst_h = self.model_input_size[1]  # Model input height
        ratio_w = dst_w / self.rgb888p_size[0]  # Width scaling ratio
        ratio_h = dst_h / self.rgb888p_size[1]  # Height scaling ratio
        ratio = min(ratio_w, ratio_h)  # Select the smaller scaling ratio
        new_w = int(ratio * self.rgb888p_size[0])  # New width
        new_h = int(ratio * self.rgb888p_size[1])  # New height
        dw = (dst_w - new_w) / 2  # Width difference
        dh = (dst_h - new_h) / 2  # Height difference
        top = int(round(0))
        bottom = int(round(dh * 2 + 0.1))
        left = int(round(0))
        right = int(round(dw * 2 - 0.1))
        return top, bottom, left, right

if __name__ == "__main__":
    # Display mode. "auto" automatically selects the display driver according to the development board model; "hdmi"/"lcd"/"st7701", etc. can also be specified explicitly
    display_mode="auto"
    # None indicates that the default resolution of the display driver is used; enter [width, height] when specifying one
    display_size=None
    # Keep k230 unchanged; k230d can be adjusted to [640,360]
    rgb888p_size = [1920, 1080]
    # Set the model path and other parameters
    kmodel_path = "/sdcard/examples/kmodel/face_detection_320.kmodel"
    # Other parameters
    confidence_threshold = 0.5
    nms_threshold = 0.2
    anchor_len = 4200
    det_dim = 4
    anchors_path = "/sdcard/examples/utils/prior_data_320.bin"
    anchors = np.fromfile(anchors_path, dtype=np.float)
    anchors = anchors.reshape((anchor_len, det_dim))

    # Initialize PipeLine. rgb888p_size is the image resolution passed to the AI, and display_size is the display resolution
    pl = PipeLine(rgb888p_size=rgb888p_size, display_mode=display_mode, display_size=display_size)
    # Create PipeLine. You can pass sensor_id to select the camera as needed, for example, pl.create(sensor_id=2)
    pl.create()  # Create the PipeLine instance
    display_size = pl.get_display_size()        # Get the actual display resolution after create
    # Initialize the custom face detection instance
    face_det = FaceDetectionApp(kmodel_path, model_input_size=[320, 320], anchors=anchors, confidence_threshold=confidence_threshold, nms_threshold=nms_threshold, rgb888p_size=rgb888p_size, display_size=display_size, debug_mode=0)
    face_det.config_preprocess()  # Configure preprocessing
    while True:
        with ScopedTiming("total",1):
            img = pl.get_frame()            # Get the current frame data
            res = face_det.run(img)         # Infer the current frame
            face_det.draw_result(pl, res)   # Draw the results
            pl.show_image()                 # Show the results
            gc.collect()                    # Garbage collection
    face_det.deinit()                       # Deinitialize
    pl.destroy()                            # Destroy the PipeLine instance
```

## Development recommendations

For common data type conversions during development, corresponding examples are provided here for reference.

> **Tips:**
>
> Image object to ulab.numpy.ndarray:
>
> ```python
> import image
> img.to_rgb888().to_numpy_ref() #The returned array is arranged in HWC order
> ```
>
> ulab.numpy.ndarray to Image object:
>
> ```python
> import ulab.numpy as np
> import image
> img_np = np.zeros((height,width,4),dtype=np.uint8)
> img = image.Image(width, height, image.ARGB8888, alloc=image.ALLOC_REF,data =img_np)
> ```
>
> ulab.numpy.ndarray to tensor type:
>
> ```python
> import ulab.numpy as np
> import nncase_runtime as nn
> img_np = np.zeros((height,width,4),dtype=np.uint8)
> tensor = nn.from_numpy(img_np)
> ```
>
> tensor type to ulab.numpy.ndarray:
>
> ```python
> import ulab.numpy as np
> import nncase_runtime as nn
> img_np=tensor.to_numpy()
> ```
