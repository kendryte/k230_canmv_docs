# YOLO Task Wrapper API Reference

## Overview

This manual is intended to guide developers in using the YOLO module to deploy models trained and converted using YOLOv5, YOLOv8, YOLO11, and YOLO26, helping users quickly interface with the YOLO source code and run trained models on the K230. For YOLO usage examples, refer to the documentation: [yolo_battle](../../example/ai/yolo_battle.md)

The task types supported by each class are as follows:

| Class | classify | detect | segment | obb (rotated object detection) | pose (keypoint detection) |
| --- | --- | --- | --- | --- | --- |
| `YOLOv5` | ✅ | ✅ | ✅ | ❌ | ❌ |
| `YOLOv8` | ✅ | ✅ | ✅ | ✅ | ✅ |
| `YOLO11` | ✅ | ✅ | ✅ | ✅ | ✅ |
| `YOLO26` | ✅ | ✅ | ✅ | ✅ | ✅ |

The corresponding examples are located in the development board's `CanMV/sdcard/examples/20-YOLO-Module-Examples` directory, and each task type provides two scripts: `*_image.py` (single image inference) and `*_video.py` (video stream inference).

## API Reference

### YOLOv5 Class

#### Constructor

**Description**

The constructor of the encapsulated `YOLOv5` module initializes the `YOLOv5` type to obtain a `YOLOv5` instance.

**Syntax**

```python
from libs.YOLO import YOLOv5

yolo=YOLOv5(task_type="classify",mode="image",kmodel_path="yolov5_det.kmodel",labels=["apple","banana","orange"],rgb888p_size=[1280,720],model_input_size=[320,320],conf_thresh=0.5,nms_thresh=0.25,max_boxes_num=50,debug_mode=0)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| task_type | Task type; supports three types of tasks, with options for 'classify'/'detect'/'segment'; type: str |
| mode | Inference mode; supports two inference modes, with options for 'image'/'video', 'image' indicates inferencing on images, 'video' indicates inferencing on real-time video streams captured by the camera; type: str |
| kmodel_path | kmodel path; path to the kmodel copied to the development board; type: str |
| labels | Category label list; label names for different categories; type: list[str] |
| rgb888p_size | Inference frame resolution; resolution of the current inference frame, such as [1920,1080], [1280,720], [640,640];; type: list[int] |
| model_input_size | Model input resolution; input resolution during YOLOv5 model training, such as [224,224], [320,320], [640,640]; type: list[int] |
| display_size | Display resolution; set when the inference mode is 'video', supporting hdmi([1920,1080]) and lcd([800,480]);; type: list[int] |
| conf_thresh | Confidence threshold; category confidence threshold for classification tasks, target confidence threshold for detection and segmentation tasks, such as 0.5; type: float [0~1] |
| nms_thresh | nms threshold; non-maximum suppression threshold, required for detection and segmentation tasks; type: float [0~1] |
| mask_thresh | mask threshold; binarization threshold for segmenting objects in detection boxes in segmentation tasks; type: float [0~1] |
| max_boxes_num | Maximum number of detection boxes; maximum number of detection boxes allowed to be returned in one frame; type: int |
| debug_mode | Debug mode; whether the timing function takes effect, with options 0/1, 0 means no timing and 1 means timing; type: int [0/1] |

**Return Value**

| Return Value | Description |
| --- | --- |
| YOLOv5 | YOLOv5 instance |

#### config_preprocess

**Description**

YOLOv5 preprocessing configuration function.

**Syntax**

```python
yolo.config_preprocess()
```

**Parameters**

None.

**Return Value**

None.

#### run

**Description**

Infer one frame of image, and return the inference result for use by the `draw_result` method. The classification task returns the class index and score, the detection task returns a list of detection box positions, scores, and class indices, and the segmentation task returns the mask results and a list of detection box positions, scores, and class indices.

**Syntax**

```python
res=yolo.run(img)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| img | An image to be inferred in ulab.numpy.ndarray format, or a frame obtained from the video stream via `get_frame` |

**Return Value**

| Return Value | Description |
| --- | --- |
| res | Model post-processing result, which differs depending on the task. The classification task returns the class index and score, the detection task returns a list of detection box positions, scores, and class indices, and the segmentation task returns the mask results and a list of detection box positions, scores, and class indices. |

#### draw_result

**Description**

Draw the `YOLOv5` inference result on the screen or image.

**Syntax**

```python
yolo.draw_result(res,img_ori)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| res | The inference result of `YOLOv5` |
| img_ori | Image example to be drawn; from `read_img` or `pl.osd_img` |

**Return Value**

None.

#### deinit

**Description**

Release the native resources occupied by the `YOLOv5` instance, such as the kmodel, AI2D, and the mask cache for segmentation tasks. This must be called when inference ends or when switching models; otherwise, repeatedly creating instances will exhaust the nncase memory pool.

**Syntax**

```python
yolo.deinit()
```

**Parameters**

None.

**Return Value**

| Return Value | Description |
| --- | --- |
| None | Safe to call repeatedly. |

```{admonition} Message
:class: note
`deinit()` internally completes `gc.collect()` and `nncase_runtime.shrink_memory_pool()`, which returns memory to the nncase memory pool, so there is no need to manually call these again when subsequently loading another kmodel in the same script. Repeated calls to `deinit()` are safe; if a native resource fails to be released, the instance will retain it for the next retry and throw an exception.
```

#### Example Program

The following is an example program for the `YOLOv5` detection task:

```python
from libs.YOLO import YOLOv5
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # 这里仅为示例，自定义场景请修改为您自己的测试图片、模型路径、标签名称、模型输入大小
    img_path="/sdcard/examples/utils/test_fruit.jpg"
    kmodel_path="/sdcard/examples/kmodel/fruit_det_yolov5n_320.kmodel"
    labels = ["apple","banana","orange"]
    model_input_size=[320,320]

    confidence_threshold = 0.5
    nms_threshold=0.45
    img,img_ori=read_image(img_path)
    rgb888p_size=[img.shape[2],img.shape[1]]
    # 初始化YOLOv5实例
    yolo=YOLOv5(task_type="detect",mode="image",kmodel_path=kmodel_path,labels=labels,rgb888p_size=rgb888p_size,model_input_size=model_input_size,conf_thresh=confidence_threshold,nms_thresh=nms_threshold,max_boxes_num=50,debug_mode=0)
    yolo.config_preprocess()
    res=yolo.run(img)
    yolo.draw_result(res,img_ori)
    yolo.deinit()
    gc.collect()
```

The above code shows the code for performing image inference using `YOLOv5`.

```python
from libs.PipeLine import PipeLine
from libs.YOLO import YOLOv5
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # 这里仅为示例，自定义场景请修改为您自己的模型路径、标签名称、模型输入大小
    kmodel_path="/sdcard/examples/kmodel/fruit_det_yolov5n_320.kmodel"
    labels = ["apple","banana","orange"]
    model_input_size=[320,320]

    # 显示模式，"auto"按开发板型号自动选择屏驱动；也可显式指定hdmi/lcd/st7701等，取值见PipeLine手册
    display_mode="auto"
    # None表示使用屏驱动的默认分辨率；需要指定时填[宽, 高]
    display_size=None
    rgb888p_size=[640,360]
    confidence_threshold = 0.8
    nms_threshold=0.45
    pl=PipeLine(rgb888p_size=rgb888p_size,display_mode=display_mode,display_size=display_size)
    pl.create()
    # create之后再取实际显示分辨率
    display_size=pl.get_display_size()
    # 初始化YOLOv5实例
    yolo=YOLOv5(task_type="detect",mode="video",kmodel_path=kmodel_path,labels=labels,rgb888p_size=rgb888p_size,model_input_size=model_input_size,display_size=display_size,conf_thresh=confidence_threshold,nms_thresh=nms_threshold,max_boxes_num=50,debug_mode=0)
    yolo.config_preprocess()
    while True:
        with ScopedTiming("total",1):
            img=pl.get_frame()
            res=yolo.run(img)
            yolo.draw_result(res,pl.osd_img)
            pl.show_image()
            gc.collect()
    yolo.deinit()
    pl.destroy()
```

The above code shows the code for performing video inference using `YOLOv5`.

### YOLOv8 Class

#### Constructor

**Description**

Encapsulated `YOLOv8` module constructor, initializes the `YOLOv8` type to get a `YOLOv8` instance.

**Syntax**

```python
from libs.YOLO import YOLOv8

yolo=YOLOv8(task_type="classify",mode="image",kmodel_path="yolov8_det.kmodel",labels=["apple","banana","orange"],rgb888p_size=[1280,720],model_input_size=[320,320],conf_thresh=0.5,nms_thresh=0.25,max_boxes_num=50,debug_mode=0)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| task_type | Task type；Supports five categories of tasks, with options for 'classify'/'detect'/'segment'/'obb'/'pose'；Type：str |
| mode | Inference mode；Supports two inference modes, with options for 'image'/'video', where 'image' means inferring on images and 'video' means inferring on real-time video streams captured by the camera；Type：str |
| kmodel_path | kmodel path；Path to the kmodel copied onto the development board；Type：str |
| labels | Class label list；Label names for different categories；Type：list[str] |
| rgb888p_size | Inference frame resolution；Resolution of the current inference frame, such as [1920,1080], [1280,720], [640,640]；；Type：list[int] |
| model_input_size | Model input resolution；Input resolution used during YOLOv8 model training, such as [224,224], [320,320], [640,640]；Type：list[int] |
| display_size | Display resolution；Set when the inference mode is 'video', supporting hdmi([1920,1080]) and lcd([800,480])；；Type：list[int] |
| conf_thresh | Confidence threshold；Category confidence threshold for classification tasks and object confidence threshold for detection and segmentation tasks, such as 0.5；Type：float [0~1] |
| nms_thresh | nms threshold；Non-maximum suppression threshold, required for detection and segmentation tasks；Type：float [0~1] |
| mask_thresh | mask threshold；Binarization threshold for segmenting objects within detection boxes in segmentation tasks；Type：float [0~1] |
| max_boxes_num | Maximum number of detection boxes；Maximum number of detection boxes allowed to be returned in a single image frame；Type：int |
| kp_num | Number of keypoints；Number of keypoints in a keypoint detection task；Type：int |
| kp_dim | Keypoint dimension；Dimension of the keypoints in a keypoint detection task, supporting only 2 and 3, as determined by the trained model；Type：int【2/3】 |
| debug_mode | Debug mode；Whether the timing function is enabled, with options 0/1, where 0 disables timing and 1 enables timing；Type：int [0/1] |

**Return Value**

| Return Value | Description |
| --- | --- |
| YOLOv8 | YOLOv8 instance |

#### config_preprocess

**Description**

YOLOv8 preprocessing configuration function.

**Syntax**

```python
yolo.config_preprocess()
```

**Parameters**

None.

**Return Value**

None.

#### run

**Description**

Infer one frame of image, return the inference result for use by the `draw_result` method. The classification task returns the category index and score, the detection task returns the list of detection box positions, scores, and category indices, the segmentation task returns the mask results and the list of detection box positions, scores, and category indices, the rotated object detection returns the list of four-point coordinates of the rotated detection box, and the keypoint detection returns the detection box positions, category indices, scores, and keypoint list.

**Syntax**

```python
res=yolo.run(img)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| img | An image to be inferred in ulab.numpy.ndarray format, or a frame of image obtained from a video stream through `get_frame` |

**Return Value**

| Return Value | Description |
| --- | --- |
| res | Model post-processing result, different tasks return different values. The classification task returns the category index and score, the detection task returns the list of detection box positions, scores, and category indices, the segmentation task returns the mask results and the list of detection box positions, scores, and category indices, the rotated object detection returns the list of four-point coordinates of the rotated detection box, and the keypoint detection returns the detection box positions, category indices, scores, and keypoint list. |

#### draw_result

**Description**

Draw the `YOLOv8` inference result on the screen or image.

**Syntax**

```python
yolo.draw_result(res,img_ori)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| res | Inference result of `YOLOv8` |
| img_ori | Image example to be drawn;from `read_img` or `pl.osd_img` |

**Return Value**

None.

#### deinit

**Description**

Release the native resources occupied by the `YOLOv8` instance, such as kmodel, AI2D, and the mask cache for segmentation tasks. Must be called when inference ends or when switching models, otherwise repeatedly creating instances will exhaust the nncase memory pool.

**Syntax**

```python
yolo.deinit()
```

**Parameters**

None.

**Return Value**

| Return Value | Description |
| --- | --- |
| None | Safe to call repeatedly. |

```{admonition} Message
:class: note
`deinit()` internally completes `gc.collect()` and `nncase_runtime.shrink_memory_pool()`, which will return memory to the nncase memory pool, so there is no need to manually call again when loading another kmodel in the same script. Repeated calls to `deinit()` are safe; if a certain native resource release fails, the instance will keep it for the next retry and throw an exception.
```

#### Example Program

The following gives an example program for the `YOLOv8` classification task:

```python
from libs.YOLO import YOLOv8
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # 这里仅为示例，自定义场景请修改为您自己的测试图片、模型路径、标签名称、模型输入大小
    img_path="/sdcard/examples/utils/test_fruit.jpg"
    kmodel_path="/sdcard/examples/kmodel/fruit_det_yolov8n_320.kmodel"
    labels = ["apple","banana","orange"]
    model_input_size=[320,320]

    confidence_threshold = 0.5
    nms_threshold=0.45
    img,img_ori=read_image(img_path)
    rgb888p_size=[img.shape[2],img.shape[1]]
    # 初始化YOLOv8实例
    yolo=YOLOv8(task_type="detect",mode="image",kmodel_path=kmodel_path,labels=labels,rgb888p_size=rgb888p_size,model_input_size=model_input_size,conf_thresh=confidence_threshold,nms_thresh=nms_threshold,max_boxes_num=50,debug_mode=0)
    yolo.config_preprocess()
    res=yolo.run(img)
    yolo.draw_result(res,img_ori)
    yolo.deinit()
    gc.collect()
```

The above code shows the code for image inference using `YOLOv8`.

```python
from libs.PipeLine import PipeLine
from libs.YOLO import YOLOv8
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # 这里仅为示例，自定义场景请修改为您自己的模型路径、标签名称、模型输入大小
    kmodel_path="/sdcard/examples/kmodel/fruit_det_yolov8n_320.kmodel"
    labels = ["apple","banana","orange"]
    model_input_size=[320,320]

    # 显示模式，"auto"按开发板型号自动选择屏驱动；也可显式指定hdmi/lcd/st7701等，取值见PipeLine手册
    display_mode="auto"
    # None表示使用屏驱动的默认分辨率；需要指定时填[宽, 高]
    display_size=None
    rgb888p_size=[640,360]
    confidence_threshold = 0.5
    nms_threshold=0.45
    # 初始化PipeLine
    pl=PipeLine(rgb888p_size=rgb888p_size,display_mode=display_mode,display_size=display_size)
    pl.create()
    # create之后再取实际显示分辨率
    display_size=pl.get_display_size()
    # 初始化YOLOv8实例
    yolo=YOLOv8(task_type="detect",mode="video",kmodel_path=kmodel_path,labels=labels,rgb888p_size=rgb888p_size,model_input_size=model_input_size,display_size=display_size,conf_thresh=confidence_threshold,nms_thresh=nms_threshold,max_boxes_num=50,debug_mode=0)
    yolo.config_preprocess()
    while True:
        with ScopedTiming("total",1):
            # 逐帧推理
            img=pl.get_frame()
            res=yolo.run(img)
            yolo.draw_result(res,pl.osd_img)
            pl.show_image()
            gc.collect()
    yolo.deinit()
    pl.destroy()
```

The above code shows the code for video inference using `YOLOv8`.

### YOLO11 Class

#### Constructor

**Description**

Encapsulated YOLO11 module constructor. Initializes the YOLO11 type to obtain a YOLO11 instance.

**Syntax**

```python
from libs.YOLO import YOLO11

yolo=YOLO11(task_type="segment",mode="image",kmodel_path="yolo11_det.kmodel",labels=["apple","banana","orange"],rgb888p_size=[1280,720],model_input_size=[320,320],conf_thresh=0.5,nms_thresh=0.25,mask_thresh=0.5,max_boxes_num=50,debug_mode=0)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| task_type | Task type; supports five categories of tasks, with options for 'classify'/'detect'/'segment'/'obb'/'pose'; type: str |
| mode | Inference mode; supports two inference modes, with options for 'image'/'video', 'image' for inferring images, 'video' for inferring real-time video streams captured by the camera; type: str |
| kmodel_path | kmodel path; path to the kmodel copied to the development board; type: str |
| labels | Class label list; label names for different categories; type: list[str] |
| rgb888p_size | Inference frame resolution; resolution of the current inference frame, e.g. [1920,1080], [1280,720], [640,640];; type: list[int] |
| model_input_size | Model input resolution; input resolution used during YOLO11 model training, e.g. [224,224], [320,320], [640,640]; type: list[int] |
| display_size | Display resolution; set when the inference mode is 'video', supporting hdmi([1920,1080]) and lcd([800,480]);; type: list[int] |
| conf_thresh | Confidence threshold; class confidence threshold for classification tasks and target confidence threshold for detection and segmentation tasks, e.g. 0.5; type: float [0~1] |
| nms_thresh | nms threshold; non-maximum suppression threshold, required for detection and segmentation tasks; type: float [0~1] |
| mask_thresh | mask threshold; binarization threshold for segmenting objects within detection boxes in segmentation tasks; type: float [0~1] |
| max_boxes_num | Maximum number of detection boxes; maximum number of detection boxes allowed to be returned in one frame; type: int |
| kp_num | Number of keypoints; number of keypoints in a keypoint detection task; type: int |
| kp_dim | Keypoint dimension; dimension of keypoints in a keypoint detection task, supporting only 2 and 3, as determined by the trained model; type: int【2/3】 |
| debug_mode | Debug mode; whether the timing function is enabled, with options 0/1, where 0 disables timing and 1 enables it; type: int [0/1] |

**Return Value**

| Return Value | Description |
| --- | --- |
| YOLO11 | YOLO11 instance |

#### config_preprocess

**Description**

YOLO11 preprocessing configuration function.

**Syntax**

```python
yolo.config_preprocess()
```

**Parameters**

None.

**Return Value**

None.

#### run

**Description**

Infer one frame of image and return the inference result for use by the `draw_result` method. For classification tasks, it returns the class index and score; for detection tasks, it returns a list of detection box positions, scores, and class indices; for segmentation tasks, it returns the mask results along with a list of detection box positions, scores, and class indices; for oriented object detection, it returns a list of the four point coordinates of the rotated detection box; for keypoint detection, it returns the detection box positions, class indices, scores, and keypoints list.

**Syntax**

```python
res=yolo.run(img)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| img | The image to be inferred, formatted as ulab.numpy.ndarray, or an image frame obtained from the video stream through `get_frame` |

**Return Value**

| Return Value | Description |
| --- | --- |
| res | Model post-processing result; different tasks return different values. For classification tasks, it returns the class index and score; for detection tasks, it returns a list of detection box positions, scores, and class indices; for segmentation tasks, it returns the mask results along with a list of detection box positions, scores, and class indices; for oriented object detection, it returns a list of the four point coordinates of the rotated detection box; for keypoint detection, it returns the detection box positions, class indices, scores, and keypoints list. |

#### draw_result

**Description**

Draw the `YOLO11` inference result on the screen or image.

**Syntax**

```python
yolo.draw_result(res,img_ori)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| res | Inference result of `YOLO11` |
| img_ori | Image instance to be drawn; comes from `read_img` or `pl.osd_img` |

**Return Value**

None.

#### deinit

**Description**

Releases the native resources occupied by the `YOLO11` instance, such as the kmodel, AI2D, and the mask cache of segmentation tasks. Must be called when inference ends or when switching models; otherwise, repeatedly creating instances will exhaust the nncase memory pool.

**Syntax**

```python
yolo.deinit()
```

**Parameters**

None.

**Return Value**

| Return Value | Description |
| --- | --- |
| None | Safe to call repeatedly. |

```{admonition} Message
:class: note
`deinit()` internally completes `gc.collect()` and `nncase_runtime.shrink_memory_pool()`, which returns memory to the nncase memory pool. Therefore, there is no need to manually call these when loading another kmodel subsequently in the same script. Repeatedly calling `deinit()` is safe; if the release of a native resource fails, the instance will retain it for the next retry and raise an exception.
```

#### Example Program

The following gives an example program for the `YOLO11` segmentation task:

```python
from libs.YOLO import YOLO11
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # 这里仅为示例，自定义场景请修改为您自己的测试图片、模型路径、标签名称、模型输入大小
    img_path="/sdcard/examples/utils/test_fruit.jpg"
    kmodel_path="/sdcard/examples/kmodel/fruit_det_yolo11n_320.kmodel"
    labels = ["apple","banana","orange"]
    model_input_size=[320,320]

    confidence_threshold = 0.5
    nms_threshold=0.45
    img,img_ori=read_image(img_path)
    rgb888p_size=[img.shape[2],img.shape[1]]
    # 初始化YOLO11实例
    yolo=YOLO11(task_type="detect",mode="image",kmodel_path=kmodel_path,labels=labels,rgb888p_size=rgb888p_size,model_input_size=model_input_size,conf_thresh=confidence_threshold,nms_thresh=nms_threshold,max_boxes_num=50,debug_mode=0)
    yolo.config_preprocess()
    res=yolo.run(img)
    yolo.draw_result(res,img_ori)
    yolo.deinit()
    gc.collect()
```

The code above gives an example of using `YOLO11` for image inference.

```python
from libs.PipeLine import PipeLine
from libs.YOLO import YOLO11
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # 这里仅为示例，自定义场景请修改为您自己的模型路径、标签名称、模型输入大小
    kmodel_path="/sdcard/examples/kmodel/fruit_det_yolo11n_320.kmodel"
    labels = ["apple","banana","orange"]
    model_input_size=[320,320]

    # 显示模式，"auto"按开发板型号自动选择屏驱动；也可显式指定hdmi/lcd/st7701等，取值见PipeLine手册
    display_mode="auto"
    # None表示使用屏驱动的默认分辨率；需要指定时填[宽, 高]
    display_size=None
    rgb888p_size=[640,360]
    confidence_threshold = 0.5
    nms_threshold=0.45
    # 初始化PipeLine
    pl=PipeLine(rgb888p_size=rgb888p_size,display_mode=display_mode,display_size=display_size)
    pl.create()
    # create之后再取实际显示分辨率
    display_size=pl.get_display_size()
    # 初始化YOLO11实例
    yolo=YOLO11(task_type="detect",mode="video",kmodel_path=kmodel_path,labels=labels,rgb888p_size=rgb888p_size,model_input_size=model_input_size,display_size=display_size,conf_thresh=confidence_threshold,nms_thresh=nms_threshold,max_boxes_num=50,debug_mode=0)
    yolo.config_preprocess()
    while True:
        with ScopedTiming("total",1):
            # 逐帧推理
            img=pl.get_frame()
            res=yolo.run(img)
            yolo.draw_result(res,pl.osd_img)
            pl.show_image()
            gc.collect()
    yolo.deinit()
    pl.destroy()
```

The code above gives an example of using `YOLO11` for video inference.

### YOLO26 Class

#### Constructor

**Description**

Constructor of the encapsulated YOLO26 module, initializes the YOLO26 type to obtain a YOLO26 instance.

**Syntax**

```python
from libs.YOLO import YOLO26

yolo=YOLO26(task_type="pose",mode="image",kmodel_path="yolo26n_pose.kmodel",labels=["people"],rgb888p_size=[1280,720],model_input_size=[320,320],conf_thresh=0.5,mask_thresh=0.5,kp_num=17,kp_dim=3,max_boxes_num=50,debug_mode=0)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| task_type | Task type; supports five categories of tasks, with options 'classify'/'detect'/'segment'/'obb'/'pose'; type: str |
| mode | Inference mode; supports two inference modes, with options 'image'/'video', 'image' for image inference, and 'video' for inferencing the real-time video stream captured by the camera; type: str |
| kmodel_path | kmodel path; path to the kmodel copied onto the development board; type: str |
| labels | Category label list; label names for different categories; type: list[str] |
| rgb888p_size | Inference frame resolution; resolution of the current inference frame, such as [1920,1080], [1280,720], [640,640];; type: list[int] |
| model_input_size | Model input resolution; input resolution used to train the YOLO11 model, such as [224,224], [320,320], [640,640]; type: list[int] |
| display_size | Display resolution; set when the inference mode is 'video', supporting hdmi([1920,1080]) and lcd([800,480]);; type: list[int] |
| conf_thresh | Confidence threshold; category confidence threshold for classification tasks and target confidence threshold for detection and segmentation tasks, such as 0.5; type: float [0~1] |
| mask_thresh | mask threshold; binarization threshold used to segment objects within detection boxes in segmentation tasks; type: float [0~1] |
| max_boxes_num | Maximum number of detection boxes; maximum number of detection boxes allowed to be returned in a single frame; type: int |
| kp_num | Number of keypoints; number of keypoints in keypoint detection tasks; type: int |
| kp_dim | Keypoint dimension; dimension of the keypoints in keypoint detection tasks, supporting only 2 and 3, as determined by the trained model; type: int【2/3】 |
| debug_mode | Debug mode; whether the timing function is enabled, with options 0/1, where 0 disables timing and 1 enables timing; type: int [0/1] |

> Note: The YOLO26 module no longer includes the `nms_thresh` parameter because the YOLO26 model directly outputs results with semantic information.

**Return Value**

| Return Value | Description |
| --- | --- |
| YOLO26 | YOLO26 instance |

#### config_preprocess

**Description**

YOLO26 preprocessing configuration function.

**Syntax**

```python
yolo.config_preprocess()
```

**Parameters**

None.

**Return Value**

None.

#### run

**Description**

Infer one frame of image and return the inference result for use by the `draw_result` method. Classification tasks return category index and score, detection tasks return a list of detection box positions, scores, and category indices, segmentation tasks return mask results and a list of detection box positions, scores, and category indices, rotated object detection returns a list of the four point coordinates of the rotated detection box, and keypoint detection returns a list of detection box positions, category indices, scores, and keypoints.

**Syntax**

```python
res=yolo.run(img)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| img | Format As ulab.numpy.ndarray or through the video stream. `get_frame` A picture taken |

**Return Value**

| Return Value | Description |
| --- | --- |
| res | Model post-processing results, different return values for different tasks. Classification tasks return category index and score, detection tasks return a list of detection box positions, scores, and category indices, segmentation tasks return mask results and a list of detection box positions, scores, and category indices, rotated object detection returns a list of the four point coordinates of the rotated detection box, and keypoint detection returns a list of detection box positions, category indices, scores, and keypoints. |

#### draw_result

**Description**

Draws `YOLO26` inference results on the screen or image.

**Syntax**

```python
yolo.draw_result(res,img_ori)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| res | `YOLO26` inference result |
| img_ori | Image example to be drawn;from `read_img` or `pl.osd_img` |

**Return Value**

None.

#### deinit

**Description**

Releases native resources such as the kmodel, AI2D, and mask cache for segmentation tasks occupied by the `YOLO26` instance. Must be called after inference is finished or when switching models; otherwise, repeatedly creating instances will exhaust the nncase memory pool.

**Syntax**

```python
yolo.deinit()
```

**Parameters**

None

**Return Value**

| Return Value | Description |
| --- | --- |
| None | Safe to call repeatedly. |

```{admonition} Message
:class: note
`deinit()` internally has completed `gc.collect()` and `nncase_runtime.shrink_memory_pool()`, which will return memory to the nncase memory pool, so there is no need to manually call it again when subsequently loading another kmodel in the same script. Repeatedly calling `deinit()` is safe; if a certain native resource fails to be released, the instance will retain it for the next retry and throw an exception.
```

#### Example Programs

The following is an example program for the `YOLO26` segmentation task:

```python
from libs.YOLO import YOLO26
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # This is only an example. For custom scenarios, replace it with your own test image, model path, label names, model input size, number of keypoints, and keypoint dimensions.
    img_path="/sdcard/examples/utils/test_pose.jpg"
    kmodel_path="/sdcard/examples/kmodel/yolo26n-pose.kmodel"
    labels = ['person']
    model_input_size=[320,320]
    kp_num=17
    kp_dim=3

    confidence_threshold = 0.5
    img,img_ori=read_image(img_path)
    rgb888p_size=[img.shape[2],img.shape[1]]
    # Initialize the YOLO26 model (YOLO26 has no nms_thresh parameter)
    yolo=YOLO26(task_type="pose",mode="image",kmodel_path=kmodel_path,labels=labels,rgb888p_size=rgb888p_size,model_input_size=model_input_size,kp_num=kp_num,kp_dim=kp_dim,conf_thresh=confidence_threshold,max_boxes_num=100,debug_mode=0)
    yolo.config_preprocess()
    res=yolo.run(img)
    print(res)
    yolo.draw_result(res,img_ori)
    yolo.deinit()
    gc.collect()
```

The above code shows the code for using `YOLO26` for image inference.

```python
from libs.PipeLine import PipeLine
from libs.YOLO import YOLO26
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # This is only an example. For custom scenarios, replace it with your own model path, label names, model input size, number of keypoints, and keypoint dimensions.
    kmodel_path="/sdcard/examples/kmodel/yolo26n-pose.kmodel"
    labels = ["person"]
    model_input_size=[320,320]
    kp_num=17
    kp_dim=3

    # Display mode: "auto" automatically selects the display driver according to the development board model; hdmi/lcd/st7701, etc. can also be specified explicitly. See the PipeLine manual for available values.
    display_mode="auto"
    # None uses the display driver's default resolution; enter [width, height] when specifying one
    display_size=None
    rgb888p_size=[320,320]
    confidence_threshold = 0.5
    pl=PipeLine(rgb888p_size=rgb888p_size,display_mode=display_mode,display_size=display_size)
    pl.create()
    # Obtain the actual display resolution after create()
    display_size=pl.get_display_size()
    # Initialize the YOLO26 model
    yolo=YOLO26(task_type="pose",mode="video",kmodel_path=kmodel_path,labels=labels,rgb888p_size=rgb888p_size,model_input_size=model_input_size,display_size=display_size,kp_num=kp_num,kp_dim=kp_dim,conf_thresh=confidence_threshold,max_boxes_num=50,debug_mode=0)
    yolo.config_preprocess()
    while True:
        with ScopedTiming("total",1):
            img=pl.get_frame()
            res=yolo.run(img)
            yolo.draw_result(res,pl.osd_img)
            pl.show_image()
            gc.collect()
    yolo.deinit()
    pl.destroy()
```

The above code shows the code for using `YOLO26` for video inference.
