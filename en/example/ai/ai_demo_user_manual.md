# AI Application Examples Guide

<a id="ai-demo-list"></a>

## AI Demo Application

K230 supports a rich set of AI applications. To facilitate user experience and trial, the CanMV K230 image comes with multiple AI Demo applications built in, divided into single-model applications and multi-model applications, covering object, face, hand, human body, license plate, OCR, audio (KWS, TTS), and other application domains. Users can easily run them by opening the source code via CanMV IDE. The source code of the AI Demo applications is located in the `/CanMV/sdcard/examples/05-AI-Demo` directory. The list of AI Demo applications is as follows. Some Demos cannot run on the K230D chip due to memory limitations, please pay attention to the compatibility list.

| Demo Name | Scenario | Task Type | K230 | K230D |
| --- | --- | --- | --- | --- |
| body_seg | Human Body Part Segmentation | Single-model task | ✅ | ❌ |
| dynamic_gesture | Dynamic Gesture Recognition | Multi-model task | ✅ | ✅ |
| eye_gaze | Gaze Estimation | Multi-model task | ✅ | ❌ |
| face_detection | Face Detection | Single-model task | ✅ | ✅ |
| face_landmark | Face Key Points | Multi-model task | ✅ | ✅ |
| face_liveness_rgb | Face Liveness Detection | Multi-model task | ✅ | ✅ |
| face_mesh | Face 3D Mesh | Multi-model task | ✅ | ❌ |
| face_parse | Face Parsing | Multi-model task | ✅ | ❌ |
| face_pose | Face Pose | Multi-model task | ✅ | ✅ |
| face_registration | Face Registration | Multi-model task | ✅ | ❌ |
| face_recognition | Face Recognition | Multi-model task | ✅ | ❌ |
| face_registration_lite | Lightweight Face Registration | Multi-model task | ✅ | ✅ |
| face_recognition_lite | Lightweight Face Recognition | Multi-model task | ✅ | ✅ |
| falldown_detect | Fall Detection | Single-model task | ✅ | ✅ |
| finger_guessing | Finger Guessing Game | Multi-model task | ✅ | ✅ |
| hand_detection | Hand Detection | Single-model task | ✅ | ✅ |
| hand_keypoint_class | Hand Key Point Classification | Multi-model task | ✅ | ✅ |
| hand_keypoint_detection | Hand Key Point Detection | Multi-model task | ✅ | ✅ |
| hand_recognition | Hand Gesture Recognition | Multi-model task | ✅ | ✅ |
| keyword_spotting | Keyword Wake-up | Single-model task | ✅ | ✅ |
| multi_kws | Multi-Command Keyword Wake-up | Single-model task | ✅ | ✅ |
| license_plate_det | License Plate Detection | Single-model task | ✅ | ✅ |
| license_plate_det_rec | License Plate Recognition | Multi-model task | ✅ | ✅ |
| license_plate_det_yolo | YOLO License Plate Detection | Single-model task | ✅ | ✅ |
| license_plate_det_rec_yolo | YOLO License Plate Detection + Recognition | Multi-model task | ✅ | ✅ |
| nanotracker | Single Object Tracking | Multi-model task | ✅ | ✅ |
| object_detect_yolov8n | YOLOv8n Object Detection | Single-model task | ✅ | ✅ |
| ocr_det | OCR Detection | Single-model task | ✅ | ❌ |
| ocr_rec | OCR Recognition | Multi-model task | ✅ | ❌ |
| person_detection | Person Detection | Single-model task | ✅ | ✅ |
| person_keypoint_detect | Person Key Point Detection | Multi-model task | ✅ | ✅ |
| puzzle_game | Puzzle Game | Multi-model task | ✅ | ✅ |
| segment_yolov8n | YOLOv8 Segmentation | Single-model task | ✅ | ❌ |
| self_learning | Self Learning | Single-model task | ✅ | ✅ |
| space_resize | Local Magnifier | Multi-model task | ✅ | ✅ |
| tts_zh | Chinese Text-to-Speech | Multi-model task | ✅ | ❌ |
| yolo11n_obb | YOLO11n Rotated Object Detection | Single-model task | ✅ | ✅ |
| yolov8n_obb | YOLOv8n Rotated Object Detection | Single-model task | ✅ | ✅ |
| yolo26_person_kp | YOLO26 Person Key Point Detection | Single-model task | ✅ | ✅ |
| face_detect_yunet | YuNet Face Detection | Single-model task | ✅ | ✅ |
| face_masking_count | Face Masking and Counting | Single-model task | ✅ | ✅ |
| bytetrack | ByteTrack Multi-Object Tracking | Single-model task | ✅ | ✅ |
| ocsort | OC-SORT Multi-Object Tracking | Single-model task | ✅ | ✅ |
| deepsort | DeepSort Multi-Object Tracking | Multi-model task | ✅ | ✅ |
| botsort | BoT-SORT Multi-Object Tracking | Multi-model task | ✅ | ✅ |

```{admonition} Message
- **Display Adaptation**: The `display_mode` of most demos has been changed to `auto`, which automatically selects the display driver according to the development board model, so no manual modification is required. For details, see the [DisplayConfig Module API Manual](../../api/aidemo/display_config_module_api_manual.md). A few scripts that have not yet been updated need to change `display_mode` to `lcd` on K230D.
- **Resolution Adaptation**: K230D has relatively little memory. To run some demos, the `rgb888p_size` must be reduced according to the script comments. The demos marked ❌ in the table cannot run on K230D due to excessive memory usage.
```

```{admonition} Note
:class: warning
The example code in this document is consistent with the example scripts on the development board. In most examples, to highlight the algorithm logic, `deinit()`/`destroy()` are placed after the `while True:` loop, and these two lines **will never actually execute**—running the demo poses no problem, but resources will not be released after the IDE stops, and the next run may fail due to insufficient nncase memory (power cycling will restore it).

When writing your own application, refer to new examples such as `bytetrack.py`, and use `try/finally` to wrap the main loop. For details, see [Two Main Loop Patterns](../../ai_dev_doc.md#main-loop-patterns).
```

## AI Demo Development Framework Introduction

### AI Demo Development Framework

To help users simplify the development of the AI part, based on the API interfaces provided by K230_CanMV, we have built a matching AI development framework. The framework structure is shown in the figure below:

![Development Framework](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/framework.png)

The Camera outputs two streams of images by default: one in YUV420SP format (Sensor.YUV420SP), provided directly to the Display for display; the other in RGBP888 format (Sensor.RGBP888), used for AI processing. The AI is mainly responsible for the pre-processing, inference, and post-processing flow of the task. After processing is complete, the results will be drawn on the OSD image instance and sent to the Display for overlay display.

```{admonition} Message
The PipeLine process encapsulation mainly simplifies the development of vision tasks. You can use 'get_frame' to obtain a frame of image for machine vision processing; if you wish to customize the AI process, please refer to the [Face Detection](#face-detection-demo) example later in this document. For audio-related AI, please refer to the two examples keyword_spotting and tts_zh in the demo.

```

### Interface Encapsulation

To facilitate user development, based on the above framework, the general functions of obtaining images from Camera, AI2D preprocessing, and kmodel model inference are encapsulated. Please refer to the encapsulated interfaces: [AI Demo API](../../api/aidemo_libs.md)

### Application Methods and Examples

#### Overview

Users can write custom task classes that inherit from AIBase based on specific AI scenarios, and tasks can be divided into the following four categories: single-model tasks, multi-model tasks, custom preprocessing tasks, and no-preprocessing tasks. Different tasks require different code implementations, as shown in the figure below:

![Different Task Types](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/task_diff.png)

Introduction to different tasks:

| Task Type | Task Description | Code Description |
| --- | --- | --- |
| Single-model task | This task has only one model, and you only need to focus on the preprocessing, inference, and post-processing of that model. The preprocessing of this type of task is implemented using Ai2d, which may use one Ai2d instance or multiple Ai2d instances. The post-processing is customized based on the scenario. | Write a custom task class, mainly focusing on the config_preprocess, postprocess of the task class, and other methods required by the task such as: draw_result, etc.<br />If the task contains multiple Ai2d instances, you need to override preprocess and set the calculation process of the preprocessing stage according to the order of preprocessing. |
| Custom preprocessing task | This task has only one model, and you only need to focus on the preprocessing, inference, and post-processing of that model. The preprocessing of this type of task is not implemented using Ai2d but can be customized using ulab.numpy. The post-processing is customized based on the scenario. | Write a custom task class, mainly focusing on the preprocess, postprocess of the task class, and other methods required by the task such as: draw_result, etc. |
| No-preprocessing task | This task has only one model and does not require preprocessing. You only need to focus on the inference and post-processing of the model. This type of task is generally used as part of a multi-model task, directly using the output of the previous model as input for inference. The post-processing is customized based on requirements. | Write a custom task class, mainly focusing on the run (the entire process of model inference, including all or some steps in preprocess, inference, postprocess), postprocess, and other methods required by the task such as: draw_results, etc. |
| Multi-model task | This task contains multiple models, which may be in series or in other combinations. Each model basically belongs to one of the first three types of models, and finally a complete task class is used to unify the above model subtasks. | Write multiple sub-model task classes, and refer to the first three task definitions for different sub-model tasks. Different tasks focus on different methods.<br />Write a multi-model task class to unify the sub-model task classes to implement the entire scenario. |

#### Single-model task

The pseudocode structure for a single-model task is as follows:

```python
from libs.PipeLine import PipeLine
from libs.AIBase import AIBase
from libs.AI2D import Ai2d
from libs.Utils import *
import os
from media.media import *
import nncase_runtime as nn
import ulab.numpy as np
import image
import gc
import sys

# 自定义AI任务类，继承自AIBase基类
class MyAIApp(AIBase):
    def __init__(self, kmodel_path, model_input_size, rgb888p_size=[224,224], display_size=[1920,1080], debug_mode=0):
        # 调用基类的构造函数
        super().__init__(kmodel_path, model_input_size, rgb888p_size, debug_mode)
        # 模型文件路径
        self.kmodel_path = kmodel_path
        # 模型输入分辨率
        self.model_input_size = model_input_size
        # sensor给到AI的图像分辨率，并对宽度进行16的对齐
        self.rgb888p_size = [ALIGN_UP(rgb888p_size[0], 16), rgb888p_size[1]]
        # 显示分辨率，并对宽度进行16的对齐
        self.display_size = [ALIGN_UP(display_size[0], 16), display_size[1]]
        # 是否开启调试模式
        self.debug_mode = debug_mode
        # 实例化Ai2d，用于实现模型预处理
        self.ai2d = Ai2d(debug_mode)
        # 设置Ai2d的输入输出格式和类型
        self.ai2d.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)

    # 配置预处理操作，这里使用了resize，Ai2d支持crop/shift/pad/resize/affine，具体代码请打开/sdcard/libs/AI2D.py查看
    def config_preprocess(self, input_image_size=None):
        with ScopedTiming("set preprocess config", self.debug_mode > 0):
            # 初始化ai2d预处理配置，默认为sensor给到AI的尺寸，可以通过设置input_image_size自行修改输入尺寸
            ai2d_input_size = input_image_size if input_image_size else self.rgb888p_size
            # 配置resize预处理方法
            self.ai2d.resize(nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)
            # 构建预处理流程
            self.ai2d.build([1,3,ai2d_input_size[1],ai2d_input_size[0]],[1,3,self.model_input_size[1],self.model_input_size[0]])

    # 自定义当前任务的后处理，results是模型输出array列表，需要根据实际任务重写
    def postprocess(self, results):
        with ScopedTiming("postprocess", self.debug_mode > 0):
           pass

    # 绘制结果到画面上，需要根据任务自己写
    def draw_result(self, pl, dets):
        with ScopedTiming("display_draw", self.debug_mode > 0):
            pass

if __name__ == "__main__":
    # 显示模式，"auto"按开发板型号自动选择屏驱动；也可显式指定"hdmi"/"lcd"/"st7701"等
    display_mode="auto"
    # None表示使用屏驱动的默认分辨率；需要指定时填[宽, 高]
    display_size=None
    # 设置模型路径，这里要替换成当前任务模型
    kmodel_path = "example_test.kmodel"
    rgb888p_size = [1920, 1080]
    ###### 其它参数########
    ...
    ######################

    # 初始化PipeLine，用于图像处理流程
    pl = PipeLine(rgb888p_size=rgb888p_size, display_size=display_size, display_mode=display_mode)
    pl.create()  # 创建PipeLine实例
    display_size = pl.get_display_size()
    # 初始化自定义AI任务实例
    my_ai = MyAIApp(kmodel_path, model_input_size=[320, 320],rgb888p_size=rgb888p_size, display_size=display_size, debug_mode=0)
    my_ai.config_preprocess()  # 配置预处理
    while True:
        with ScopedTiming("total",1):
            img = pl.get_frame()            # 获取当前帧数据
            res = my_ai.run(img)              # 推理当前帧
            my_ai.draw_result(pl, res)        # 绘制结果
            pl.show_image()                 # 显示结果
            gc.collect()                    # 垃圾回收
    my_ai.deinit()                          # 反初始化
    pl.destroy()                            # 销毁PipeLine实例

```

The following example code uses face detection:

```python
from libs.PipeLine import PipeLine
from libs.AIBase import AIBase
from libs.AI2D import Ai2d
from libs.Utils import *
from media.media import *
import nncase_runtime as nn
import ulab.numpy as np
import time,os,sys,ujson,gc,random
import image
import aidemo

# 自定义人脸检测类，继承自AIBase基类
class FaceDetectionApp(AIBase):
    def __init__(self, kmodel_path, model_input_size, anchors, confidence_threshold=0.5, nms_threshold=0.2, rgb888p_size=[224,224], display_size=[1920,1080], debug_mode=0):
        super().__init__(kmodel_path, model_input_size, rgb888p_size, debug_mode)  # 调用基类的构造函数
        self.kmodel_path = kmodel_path  # 模型文件路径
        self.model_input_size = model_input_size  # 模型输入分辨率
        self.confidence_threshold = confidence_threshold  # 置信度阈值
        self.nms_threshold = nms_threshold  # NMS（非极大值抑制）阈值
        self.anchors = anchors  # 锚点数据，用于目标检测
        self.rgb888p_size = [ALIGN_UP(rgb888p_size[0], 16), rgb888p_size[1]]  # sensor给到AI的图像分辨率，并对宽度进行16的对齐
        self.display_size = [ALIGN_UP(display_size[0], 16), display_size[1]]  # 显示分辨率，并对宽度进行16的对齐
        self.debug_mode = debug_mode  # 是否开启调试模式
        self.ai2d = Ai2d(debug_mode)  # 实例化Ai2d，用于实现模型预处理
        self.ai2d.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)  # 设置Ai2d的输入输出格式和类型

    # 配置预处理操作，这里使用了pad和resize，Ai2d支持crop/shift/pad/resize/affine，具体代码请打开/sdcard/libs/AI2D.py查看
    def config_preprocess(self, input_image_size=None):
        with ScopedTiming("set preprocess config", self.debug_mode > 0):  # 计时器，如果debug_mode大于0则开启
            ai2d_input_size = input_image_size if input_image_size else self.rgb888p_size  # 初始化ai2d预处理配置，默认为sensor给到AI的尺寸，可以通过设置input_image_size自行修改输入尺寸
            top, bottom, left, right = self.get_padding_param()  # 获取padding参数
            self.ai2d.pad([0, 0, 0, 0, top, bottom, left, right], 0, [104, 117, 123])  # 填充边缘
            self.ai2d.resize(nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)  # 缩放图像
            self.ai2d.build([1,3,ai2d_input_size[1],ai2d_input_size[0]],[1,3,self.model_input_size[1],self.model_input_size[0]])  # 构建预处理流程

    # 自定义当前任务的后处理，results是模型输出array列表，这里使用了aidemo库的face_det_post_process接口
    def postprocess(self, results):
        with ScopedTiming("postprocess", self.debug_mode > 0):
            post_ret = aidemo.face_det_post_process(self.confidence_threshold, self.nms_threshold, self.model_input_size[1], self.anchors, self.rgb888p_size, results)
            if len(post_ret) == 0:
                return post_ret
            else:
                return post_ret[0]

    # 绘制检测结果到画面上
    def draw_result(self, pl, dets):
        with ScopedTiming("display_draw", self.debug_mode > 0):
            if dets:
                pl.osd_img.clear()  # 清除OSD图像
                for det in dets:
                    # 将检测框的坐标转换为显示分辨率下的坐标
                    x, y, w, h = map(lambda x: int(round(x, 0)), det[:4])
                    x = x * self.display_size[0] // self.rgb888p_size[0]
                    y = y * self.display_size[1] // self.rgb888p_size[1]
                    w = w * self.display_size[0] // self.rgb888p_size[0]
                    h = h * self.display_size[1] // self.rgb888p_size[1]
                    pl.osd_img.draw_rectangle(x, y, w, h, color=(255, 255, 0, 255), thickness=2)  # 绘制矩形框
            else:
                pl.osd_img.clear()

    # 获取padding参数
    def get_padding_param(self):
        dst_w = self.model_input_size[0]  # 模型输入宽度
        dst_h = self.model_input_size[1]  # 模型输入高度
        ratio_w = dst_w / self.rgb888p_size[0]  # 宽度缩放比例
        ratio_h = dst_h / self.rgb888p_size[1]  # 高度缩放比例
        ratio = min(ratio_w, ratio_h)  # 取较小的缩放比例
        new_w = int(ratio * self.rgb888p_size[0])  # 新宽度
        new_h = int(ratio * self.rgb888p_size[1])  # 新高度
        dw = (dst_w - new_w) / 2  # 宽度差
        dh = (dst_h - new_h) / 2  # 高度差
        top = int(round(0))
        bottom = int(round(dh * 2 + 0.1))
        left = int(round(0))
        right = int(round(dw * 2 - 0.1))
        return top, bottom, left, right

if __name__ == "__main__":
    # 显示模式，"auto"按开发板型号自动选择屏驱动；也可显式指定"hdmi"/"lcd"/"st7701"等
    display_mode="auto"
    # None表示使用屏驱动的默认分辨率；需要指定时填[宽, 高]
    display_size=None
    # k230保持不变，k230d可调整为[640,360]
    rgb888p_size = [1920, 1080]
    # 设置模型路径和其他参数
    kmodel_path = "/sdcard/examples/kmodel/face_detection_320.kmodel"
    # 其它参数
    confidence_threshold = 0.5
    nms_threshold = 0.2
    anchor_len = 4200
    det_dim = 4
    anchors_path = "/sdcard/examples/utils/prior_data_320.bin"
    anchors = np.fromfile(anchors_path, dtype=np.float)
    anchors = anchors.reshape((anchor_len, det_dim))

    # 初始化PipeLine，用于图像处理流程
    pl = PipeLine(rgb888p_size=rgb888p_size, display_size=display_size, display_mode=display_mode)
    pl.create()  # 创建PipeLine实例
    display_size = pl.get_display_size()
    # 初始化自定义人脸检测实例
    face_det = FaceDetectionApp(kmodel_path, model_input_size=[320, 320], anchors=anchors, confidence_threshold=confidence_threshold, nms_threshold=nms_threshold, rgb888p_size=rgb888p_size, display_size=display_size, debug_mode=0)
    face_det.config_preprocess()  # 配置预处理
    while True:
        with ScopedTiming("total",1):
            img = pl.get_frame()            # 获取当前帧数据
            res = face_det.run(img)              # 推理当前帧
            face_det.draw_result(pl, res)        # 绘制结果
            pl.show_image()                 # 显示结果
            gc.collect()                    # 垃圾回收
    face_det.deinit()                          # 反初始化
    pl.destroy()                            # 销毁PipeLine实例
```

The pseudocode for multiple Ai2d instances is as follows:

```python
from libs.PipeLine import PipeLine
from libs.AIBase import AIBase
from libs.AI2D import Ai2d
from libs.Utils import *
import os
from media.media import *
import nncase_runtime as nn
import ulab.numpy as np
import image
import gc
import sys

# 自定义AI任务类，继承自AIBase基类
class MyAIApp(AIBase):
    def __init__(self, kmodel_path, model_input_size, rgb888p_size=[224,224], display_size=[1920,1080], debug_mode=0):
        # 调用基类的构造函数
        super().__init__(kmodel_path, model_input_size, rgb888p_size, debug_mode)
        # 模型文件路径
        self.kmodel_path = kmodel_path
        # 模型输入分辨率
        self.model_input_size = model_input_size
        # sensor给到AI的图像分辨率，并对宽度进行16的对齐
        self.rgb888p_size = [ALIGN_UP(rgb888p_size[0], 16), rgb888p_size[1]]
        # 显示分辨率，并对宽度进行16的对齐
        self.display_size = [ALIGN_UP(display_size[0], 16), display_size[1]]
        # 是否开启调试模式
        self.debug_mode = debug_mode
        # 实例化Ai2d，用于实现模型预处理
        self.ai2d_resize = Ai2d(debug_mode)
        # 设置Ai2d的输入输出格式和类型
        self.ai2d_resize.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)
        # 实例化Ai2d，用于实现模型预处理
        self.ai2d_resize = Ai2d(debug_mode)
        # 设置Ai2d的输入输出格式和类型
        self.ai2d_resize.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)
        # 实例化Ai2d，用于实现模型预处理
        self.ai2d_crop = Ai2d(debug_mode)
        # 设置Ai2d的输入输出格式和类型
        self.ai2d_crop.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)

    # 配置预处理操作，这里使用了resize和crop，Ai2d支持crop/shift/pad/resize/affine，具体代码请打开/sdcard/libs/AI2D.py查看
    def config_preprocess(self, input_image_size=None):
        with ScopedTiming("set preprocess config", self.debug_mode > 0):
            # 初始化ai2d预处理配置，默认为sensor给到AI的尺寸，可以通过设置input_image_size自行修改输入尺寸
            ai2d_input_size = input_image_size if input_image_size else self.rgb888p_size
            # 配置resize预处理方法
            self.ai2d_resize.resize(nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)
            # 构建预处理流程
            self.ai2d_resize.build([1,3,ai2d_input_size[1],ai2d_input_size[0]],[1,3,640,640])
            # 配置crop预处理方法
            self.ai2d_crop.crop(0,0,320,320)
            # 构建预处理流程
            self.ai2d_crop.build([1,3,640,640],[1,3,320,320])

    # 假设该任务需要crop和resize预处理，顺序是先resize再crop，该顺序不符合ai2d的处理顺序，因此需要设置两个Ai2d实例分别处理
    def preprocess(self,input_np):
        resize_tensor=self.ai2d_resize.run(input_np)
        resize_np=resize_tensor.to_numpy()
        crop_tensor=self.ai2d_crop.run(resize_np)
        return [crop_tensor]


    # 自定义当前任务的后处理，results是模型输出array列表，需要根据实际任务重写
    def postprocess(self, results):
        with ScopedTiming("postprocess", self.debug_mode > 0):
           pass

    # 绘制结果到画面上，需要根据任务自己写
    def draw_result(self, pl, dets):
        with ScopedTiming("display_draw", self.debug_mode > 0):
            pass

    # 重写deinit，释放多个ai2d资源
    def deinit(self):
        with ScopedTiming("deinit",self.debug_mode > 0):
            del self.ai2d_resize
            del self.ai2d_crop
            super().deinit()

if __name__ == "__main__":
    # 显示模式，"auto"按开发板型号自动选择屏驱动；也可显式指定"hdmi"/"lcd"/"st7701"等
    display_mode="auto"
    # None表示使用屏驱动的默认分辨率；需要指定时填[宽, 高]
    display_size=None
    # 设置模型路径，这里要替换成当前任务模型
    kmodel_path = "example_test.kmodel"
    rgb888p_size = [1920, 1080]
    ###### 其它参数########
    ...
    ######################

    # 初始化PipeLine，用于图像处理流程
    pl = PipeLine(rgb888p_size=rgb888p_size, display_size=display_size, display_mode=display_mode)
    pl.create()  # 创建PipeLine实例
    display_size = pl.get_display_size()
    # 初始化自定义AI任务实例
    my_ai = MyAIApp(kmodel_path, model_input_size=[320, 320],rgb888p_size=rgb888p_size, display_size=display_size, debug_mode=0)
    my_ai.config_preprocess()  # 配置预处理
    while True:
        with ScopedTiming("total",1):
            img = pl.get_frame()            # 获取当前帧数据
            res = my_ai.run(img)              # 推理当前帧
            my_ai.draw_result(pl, res)        # 绘制结果
            pl.show_image()                 # 显示结果
            gc.collect()                    # 垃圾回收
    my_ai.deinit()                          # 反初始化
    pl.destroy()                            # 销毁PipeLine实例
```

#### Custom Preprocessing Task

For AI tasks that need to override the preprocessing (do not use the provided ai2d class, write the preprocessing manually), the pseudocode is as follows:

```python
from libs.PipeLine import PipeLine
from libs.AIBase import AIBase
from libs.AI2D import Ai2d
from libs.Utils import *
import os
from media.media import *
import nncase_runtime as nn
import ulab.numpy as np
import image
import gc
import sys

# 自定义AI任务类，继承自AIBase基类
class MyAIApp(AIBase):
    def __init__(self, kmodel_path, model_input_size, rgb888p_size=[224,224], display_size=[1920,1080], debug_mode=0):
        # 调用基类的构造函数
        super().__init__(kmodel_path, model_input_size, rgb888p_size, debug_mode)
        # 模型文件路径
        self.kmodel_path = kmodel_path
        # 模型输入分辨率
        self.model_input_size = model_input_size
        # sensor给到AI的图像分辨率，并对宽度进行16的对齐
        self.rgb888p_size = [ALIGN_UP(rgb888p_size[0], 16), rgb888p_size[1]]
        # 显示分辨率，并对宽度进行16的对齐
        self.display_size = [ALIGN_UP(display_size[0], 16), display_size[1]]
        # 是否开启调试模式
        self.debug_mode = debug_mode
        # 实例化Ai2d，用于实现模型预处理
        self.ai2d = Ai2d(debug_mode)
        # 设置Ai2d的输入输出格式和类型
        self.ai2d.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)

    # 对于不使用ai2d完成预处理的AI任务，使用封装的接口或者ulab.numpy实现预处理，需要在子类中重写该函数
    def preprocess(self,input_np):
        #############
        #注意自定义预处理过程
        #############
        return [tensor]

    # 自定义当前任务的后处理，results是模型输出array列表，需要根据实际任务重写
    def postprocess(self, results):
        with ScopedTiming("postprocess", self.debug_mode > 0):
           pass

    # 绘制结果到画面上，需要根据任务自己写
    def draw_result(self, pl, dets):
        with ScopedTiming("display_draw", self.debug_mode > 0):
            pass

if __name__ == "__main__":
    # 显示模式，"auto"按开发板型号自动选择屏驱动；也可显式指定"hdmi"/"lcd"/"st7701"等
    display_mode="auto"
    # None表示使用屏驱动的默认分辨率；需要指定时填[宽, 高]
    display_size=None
    # 设置模型路径，这里要替换成当前任务模型
    kmodel_path = "example_test.kmodel"
    rgb888p_size = [1920, 1080]
    ###### 其它参数########
    ...
    ######################

    # 初始化PipeLine，用于图像处理流程
    pl = PipeLine(rgb888p_size=rgb888p_size, display_size=display_size, display_mode=display_mode)
    pl.create()  # 创建PipeLine实例
    display_size = pl.get_display_size()
    # 初始化自定义AI任务实例
    my_ai = MyAIApp(kmodel_path, model_input_size=[320, 320],rgb888p_size=rgb888p_size, display_size=display_size, debug_mode=0)
    my_ai.config_preprocess()  # 配置预处理
    while True:
        with ScopedTiming("total",1):
            img = pl.get_frame()            # 获取当前帧数据
            res = my_ai.run(img)              # 推理当前帧
            my_ai.draw_result(pl, res)        # 绘制结果
            pl.show_image()                 # 显示结果
            gc.collect()                    # 垃圾回收
    my_ai.deinit()                          # 反初始化
    pl.destroy()                            # 销毁PipeLine实例

```

Take keyword wake-up keyword_spotting as an example:

```python
from libs.Utils import ScopedTiming
from libs.AIBase import AIBase
from libs.AI2D import Ai2d
from media.pyaudio import *                     # 音频模块
from media.media import *                       # 软件抽象模块，主要封装媒体数据链路以及媒体缓冲区
import media.wave as wave                       # wav音频处理模块
import nncase_runtime as nn                     # nncase运行模块，封装了kpu（kmodel推理）和ai2d（图片预处理加速）操作
import ulab.numpy as np                         # 类似python numpy操作，但也会有一些接口不同
import aidemo                                   # aidemo模块，封装ai demo相关前处理、后处理等操作
import time                                     # 时间统计
import struct                                   # 字节字符转换模块
import gc                                       # 垃圾回收模块
import os,sys                                   # 操作系统接口模块

# 自定义关键词唤醒类，继承自AIBase基类
class KWSApp(AIBase):
    def __init__(self, kmodel_path, threshold, debug_mode=0):
        super().__init__(kmodel_path)  # 调用基类的构造函数
        self.kmodel_path = kmodel_path  # 模型文件路径
        self.threshold=threshold
        self.debug_mode = debug_mode  # 是否开启调试模式
        self.cache_np = np.zeros((1, 256, 105), dtype=np.float)

    # 自定义预处理，返回模型输入tensor列表
    def preprocess(self,pcm_data):
        pcm_data_list=[]
        # 获取音频流数据
        for i in range(0, len(pcm_data), 2):
            # 每两个字节组织成一个有符号整数，然后将其转换为浮点数，即为一次采样的数据，加入到当前一帧（0.3s）的数据列表中
            int_pcm_data = struct.unpack("<h", pcm_data[i:i+2])[0]
            float_pcm_data = float(int_pcm_data)
            pcm_data_list.append(float_pcm_data)
        # 将pcm数据处理为模型输入的特征向量
        mp_feats = aidemo.kws_preprocess(fp, pcm_data_list)[0]
        mp_feats_np = np.array(mp_feats).reshape((1, 30, 40))
        audio_input_tensor = nn.from_numpy(mp_feats_np)
        cache_input_tensor = nn.from_numpy(self.cache_np)
        return [audio_input_tensor,cache_input_tensor]

    # 自定义当前任务的后处理，results是模型输出array列表
    def postprocess(self, results):
        with ScopedTiming("postprocess", self.debug_mode > 0):
            logits_np = results[0]
            self.cache_np= results[1]
            max_logits = np.max(logits_np, axis=1)[0]
            max_p = np.max(max_logits)
            idx = np.argmax(max_logits)
            # 如果分数大于阈值，且idx==1(即包含唤醒词)，播放回复音频
            if max_p > self.threshold and idx == 1:
                return 1
            else:
                return 0


if __name__ == "__main__":
    os.exitpoint(os.EXITPOINT_ENABLE)
    nn.shrink_memory_pool()
    # 设置模型路径和其他参数
    kmodel_path = "/sdcard/examples/kmodel/kws.kmodel"
    # 其它参数
    THRESH = 0.5                # 检测阈值
    SAMPLE_RATE = 16000         # 采样率16000Hz,即每秒采样16000次
    CHANNELS = 1                # 通道数 1为单声道，2为立体声
    FORMAT = paInt16            # 音频输入输出格式 paInt16
    CHUNK = int(0.3 * 16000)    # 每次读取音频数据的帧数，设置为0.3s的帧数16000*0.3=4800
    reply_wav_file = "/sdcard/examples/utils/wozai.wav"         # kws唤醒词回复音频路径

    # 初始化音频预处理接口
    fp = aidemo.kws_fp_create()
    # 初始化音频流
    p = PyAudio()
    MediaManager.init()    #vb buffer初始化
    # 用于采集实时音频数据
    input_stream = p.open(format=FORMAT,channels=CHANNELS,rate=SAMPLE_RATE,input=True,frames_per_buffer=CHUNK)
    # 用于播放回复音频
    output_stream = p.open(format=FORMAT,channels=CHANNELS,rate=SAMPLE_RATE,output=True,frames_per_buffer=CHUNK)
    # 初始化自定义关键词唤醒实例
    kws = KWSApp(kmodel_path,threshold=THRESH,debug_mode=0)

    try:
        while True:
            os.exitpoint()                      # 检查是否有退出信号
            with ScopedTiming("total",1):
                pcm_data=input_stream.read()
                res=kws.run(pcm_data)
                if res:
                    print("====Detected XiaonanXiaonan!====")
                    wf = wave.open(reply_wav_file, "rb")
                    wav_data = wf.read_frames(CHUNK)
                    while wav_data:
                        output_stream.write(wav_data)
                        wav_data = wf.read_frames(CHUNK)
                    time.sleep(1) # 时间缓冲，用于播放回复声音
                    wf.close()
                else:
                    print("Deactivated!")
                gc.collect()                    # 垃圾回收
    except Exception as e:
        sys.print_exception(e)                  # 打印异常信息
    finally:
        input_stream.stop_stream()
        output_stream.stop_stream()
        input_stream.close()
        output_stream.close()
        p.terminate()
        MediaManager.deinit()              #释放vb buffer
        aidemo.kws_fp_destroy(fp)
        kws.deinit()                       # 反初始化
```

#### No-preprocessing Task

For AI tasks that do not require preprocessing (direct input inference), the pseudocode is as follows:

```python
from libs.PipeLine import PipeLine
from libs.AIBase import AIBase
from libs.AI2D import Ai2d
from libs.Utils import *
import os
from media.media import *
import nncase_runtime as nn
import ulab.numpy as np
import image
import gc
import sys

# Custom AI task class inheriting from the AIBase base class
class MyAIApp(AIBase):
    def __init__(self, kmodel_path, model_input_size, rgb888p_size=[224,224], display_size=[1920,1080], debug_mode=0):
        # Call the constructor of the base class
        super().__init__(kmodel_path, model_input_size, rgb888p_size, debug_mode)
        # Model file path
        self.kmodel_path = kmodel_path
        # Model input resolution
        self.model_input_size = model_input_size
        # Image resolution provided by the sensor to the AI, with the width aligned to 16
        self.rgb888p_size = [ALIGN_UP(rgb888p_size[0], 16), rgb888p_size[1]]
        # Display resolution, with the width aligned to 16
        self.display_size = [ALIGN_UP(display_size[0], 16), display_size[1]]
        # Whether to enable debug mode
        self.debug_mode = debug_mode

    # Customize the postprocessing for the current task. results is a list of model output arrays and needs to be rewritten according to the actual task
    def postprocess(self, results):
        with ScopedTiming("postprocess", self.debug_mode > 0):
           pass

    # For AI tasks without preprocessing, this function needs to be overridden in the subclass
    def run(self,inputs_np):
        # First convert the ulab.numpy.ndarray list into a tensor list
        tensors=[]
        for input_np in inputs_np:
            tensors.append(nn.from_numpy(input_np))
        # Call the inference function in AIBase to run model inference
        results=self.inference(tensors)
        # Call the postprocess method of the current subclass for custom postprocessing
        outputs=self.postprocess(results)
        return outputs

    # Draw the results onto the screen; this needs to be written according to the task
    def draw_result(self, pl, dets):
        with ScopedTiming("display_draw", self.debug_mode > 0):
            pass

if __name__ == "__main__":
    # Display mode. "auto" automatically selects the display driver according to the development board model; you can also explicitly specify "hdmi"/"lcd"/"st7701", etc.
    display_mode="auto"
    # None means using the default resolution of the display driver; fill in [width, height] when specifying a resolution
    display_size=None
    # Set the model path; this needs to be replaced with the model for the current task
    kmodel_path = "example_test.kmodel"
    rgb888p_size = [1920, 1080]
    ###### Other parameters########
    ...
    ######################

    # Initialize PipeLine for the image processing pipeline
    pl = PipeLine(rgb888p_size=rgb888p_size, display_size=display_size, display_mode=display_mode)
    pl.create()  # Create the PipeLine instance
    display_size = pl.get_display_size()
    # Initialize the custom AI task instance
    my_ai = MyAIApp(kmodel_path, model_input_size=[320, 320],rgb888p_size=rgb888p_size, display_size=display_size, debug_mode=0)
    my_ai.config_preprocess()  # Configure preprocessing
    while True:
        with ScopedTiming("total",1):
            img = pl.get_frame()            # Get the current frame data
            res = my_ai.run(img)              # Run inference on the current frame
            my_ai.draw_result(pl, res)        # Draw the results
            pl.show_image()                 # Display the results
            gc.collect()                    # Garbage collection
    my_ai.deinit()                          # Deinitialize
    pl.destroy()                            # Destroy the PipeLine instance

```

For example, the tracking module in single object tracking (nanotracker.py) only needs the output of the template model and the real-time inference model as the input of the tracking model, and does not require preprocessing:

```python
class TrackerApp(AIBase):
    def __init__(self,kmodel_path,crop_input_size,thresh,rgb888p_size=[1280,720],display_size=[1920,1080],debug_mode=0):
        super().__init__(kmodel_path,rgb888p_size,debug_mode)
        # kmodel path
        self.kmodel_path=kmodel_path
        # Input size of the crop model
        self.crop_input_size=crop_input_size
        # Tracking box threshold
        self.thresh=thresh
        # Adjustment coefficients for tracking box width and height
        self.CONTEXT_AMOUNT = 0.5
        # Image resolution provided by the sensor to the AI, with the width aligned to 16 bytes
        self.rgb888p_size=[ALIGN_UP(rgb888p_size[0],16),rgb888p_size[1]]
        # Video output (VO) resolution, with the width aligned to 16 bytes
        self.display_size=[ALIGN_UP(display_size[0],16),display_size[1]]
        # debug mode
        self.debug_mode=debug_mode
        # May be omitted
        self.ai2d=Ai2d(debug_mode)
        self.ai2d.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT,nn.ai2d_format.NCHW_FMT,np.uint8, np.uint8)

    # May be omitted
    def config_preprocess(self,input_image_size=None):
        with ScopedTiming("set preprocess config",self.debug_mode > 0):
            pass

    # Override the run function. Because there is no preprocessing process, the preprocess->inference->postprocess operations included in the original run are inappropriate; here it only contains inference->postprocess
    def run(self,input_np_1,input_np_2,center_xy_wh):
        input_tensors=[]
        input_tensors.append(nn.from_numpy(input_np_1))
        input_tensors.append(nn.from_numpy(input_np_2))
        results=self.inference(input_tensors)
        return self.postprocess(results,center_xy_wh)


    # Custom postprocessing. results is a list of model output arrays; here the aidemo.nanotracker_postprocess list is used
    def postprocess(self,results,center_xy_wh):
        with ScopedTiming("postprocess",self.debug_mode > 0):
            det = aidemo.nanotracker_postprocess(results[0],results[1],[self.rgb888p_size[1],self.rgb888p_size[0]],self.thresh,center_xy_wh,self.crop_input_size[0],self.CONTEXT_AMOUNT)
            return det
```

#### Multi-model Task

Taking dual-model cascaded inference as an example, the pseudocode is given as follows:

```python
from libs.PipeLine import PipeLine
from libs.AIBase import AIBase
from libs.AI2D import Ai2d
from libs.Utils import *
import os
from media.media import *
import nncase_runtime as nn
import ulab.numpy as np
import image
import gc
import sys

# 自定义AI任务类，继承自AIBase基类
class MyAIApp_1(AIBase):
    def __init__(self, kmodel_path, model_input_size, rgb888p_size=[224,224], display_size=[1920,1080], debug_mode=0):
        # 调用基类的构造函数
        super().__init__(kmodel_path, model_input_size, rgb888p_size, debug_mode)
        # 模型文件路径
        self.kmodel_path = kmodel_path
        # 模型输入分辨率
        self.model_input_size = model_input_size
        # sensor给到AI的图像分辨率，并对宽度进行16的对齐
        self.rgb888p_size = [ALIGN_UP(rgb888p_size[0], 16), rgb888p_size[1]]
        # 显示分辨率，并对宽度进行16的对齐
        self.display_size = [ALIGN_UP(display_size[0], 16), display_size[1]]
        # 是否开启调试模式
        self.debug_mode = debug_mode
        # 实例化Ai2d，用于实现模型预处理
        self.ai2d = Ai2d(debug_mode)
        # 设置Ai2d的输入输出格式和类型
        self.ai2d.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)

    # 配置预处理操作，这里使用了resize，Ai2d支持crop/shift/pad/resize/affine，具体代码请打开/sdcard/libs/AI2D.py查看
    def config_preprocess(self, input_image_size=None):
        with ScopedTiming("set preprocess config", self.debug_mode > 0):
            # 初始化ai2d预处理配置，默认为sensor给到AI的尺寸，可以通过设置input_image_size自行修改输入尺寸
            ai2d_input_size = input_image_size if input_image_size else self.rgb888p_size
            # 配置resize预处理方法
            self.ai2d.resize(nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)
            # 构建预处理流程
            self.ai2d.build([1,3,ai2d_input_size[1],ai2d_input_size[0]],[1,3,self.model_input_size[1],self.model_input_size[0]])

    # 自定义当前任务的后处理，results是模型输出array列表，需要根据实际任务重写
    def postprocess(self, results):
        with ScopedTiming("postprocess", self.debug_mode > 0):
           pass


# 自定义AI任务类，继承自AIBase基类
class MyAIApp_2(AIBase):
    def __init__(self, kmodel_path, model_input_size, rgb888p_size=[224,224], display_size=[1920,1080], debug_mode=0):
        # 调用基类的构造函数
        super().__init__(kmodel_path, model_input_size, rgb888p_size, debug_mode)
        # 模型文件路径
        self.kmodel_path = kmodel_path
        # 模型输入分辨率
        self.model_input_size = model_input_size
        # sensor给到AI的图像分辨率，并对宽度进行16的对齐
        self.rgb888p_size = [ALIGN_UP(rgb888p_size[0], 16), rgb888p_size[1]]
        # 显示分辨率，并对宽度进行16的对齐
        self.display_size = [ALIGN_UP(display_size[0], 16), display_size[1]]
        # 是否开启调试模式
        self.debug_mode = debug_mode
        # 实例化Ai2d，用于实现模型预处理
        self.ai2d = Ai2d(debug_mode)
        # 设置Ai2d的输入输出格式和类型
        self.ai2d.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)

    # 配置预处理操作，这里使用了resize，Ai2d支持crop/shift/pad/resize/affine，具体代码请打开/sdcard/libs/AI2D.py查看
    def config_preprocess(self, input_image_size=None):
        with ScopedTiming("set preprocess config", self.debug_mode > 0):
            # 初始化ai2d预处理配置，默认为sensor给到AI的尺寸，可以通过设置input_image_size自行修改输入尺寸
            ai2d_input_size = input_image_size if input_image_size else self.rgb888p_size
            # 配置resize预处理方法
            self.ai2d.resize(nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)
            # 构建预处理流程
            self.ai2d.build([1,3,ai2d_input_size[1],ai2d_input_size[0]],[1,3,self.model_input_size[1],self.model_input_size[0]])

    # 自定义当前任务的后处理，results是模型输出array列表，需要根据实际任务重写
    def postprocess(self, results):
        with ScopedTiming("postprocess", self.debug_mode > 0):
           pass


class MyApp:
    def __init__(kmodel1_path,kmodel2_path,kmodel1_input_size,kmodel2_input_size,rgb888p_size,display_size,debug_mode):
        # 创建两个模型推理的实例
        self.app_1=MyApp_1(kmodel1_path,kmodel1_input_size,rgb888p_size,display_size,debug_mode)
        self.app_2=MyApp_2(kmodel2_path,kmodel2_input_size,rgb888p_size,display_size,debug_mode)
        self.app_1.config_preprocess()

    # 编写run函数，具体代码根据AI任务的需求编写，此处只是给出一个示例
    def run(self,input_np):
        outputs_1=self.app_1.run(input_np)
        outputs_2=[]
        for out in outputs_1:
            self.app_2.config_preprocess(out)
            out_2=self.app_2.run(input_np)
            outputs_2.append(out_2)
        return outputs_1,outputs_2

    # 绘制
    def draw_result(self,pl,outputs_1,outputs_2):
        pass

    ######其他函数########
    # 省略
    ####################


if __name__ == "__main__":
    # 显示模式，"auto"按开发板型号自动选择屏驱动；也可显式指定"hdmi"/"lcd"/"st7701"等
    display_mode="auto"
    # None表示使用屏驱动的默认分辨率；需要指定时填[宽, 高]
    display_size=None
    rgb888p_size = [1920, 1080]
    # 设置模型路径，这里要替换成当前任务模型
    kmodel1_path = "test_kmodel1.kmodel"
    kmdoel1_input_size=[320,320]
    kmodel2_path = "test_kmodel2.kmodel"
    kmodel2_input_size=[48,48]

    ###### 其它参数########
    # 省略
    ######################

    # 初始化PipeLine，用于图像处理流程
    pl = PipeLine(rgb888p_size=rgb888p_size, display_size=display_size, display_mode=display_mode)
    pl.create()  # 创建PipeLine实例
    display_size = pl.get_display_size()
    # 初始化自定义AI任务实例
    my_ai = MyApp(kmodel1_path,kmodel2_path, kmodel1_input_size,kmodel2_input_size,rgb888p_size=rgb888p_size, display_size=display_size, debug_mode=0)
    my_ai.config_preprocess()  # 配置预处理
    while True:
        with ScopedTiming("total",1):
            img = pl.get_frame()                        # 获取当前帧数据
            outputs_1,outputs_2 = my_ai.run(img)          # 推理当前帧
            my_ai.draw_result(pl, outputs_1,outputs_2)    # 绘制结果
            pl.show_image()                             # 显示结果
            gc.collect()                                # 垃圾回收
    my_ai.app_1.deinit()                    # 反初始化
    my_ai.app_2.deinit()
    pl.destroy()                            # 销毁PipeLine实例

```

For example code, please refer to license plate detection and recognition: flash the firmware, open the IDE, select File -> Open File, and select the corresponding script according to the following path: **This PC -> CanMV -> sdcard -> examples -> 05-AI-Demo -> license_plate_det_rec.py**.

### Reference Documentation

#### CanMV K230 Documentation

Documentation link: [Welcome to K230 CanMV's documentation! — K230 CanMV Documentation (canaan-creative.com)](https://www.kendryte.com/zh/sdkResource/230canmv)

#### ulab library support

Link: [ulab – Manipulate numeric data similar to numpy — Adafruit CircuitPython 9.1.0-beta.3 documentation](https://docs.circuitpython.org/en/latest/shared-bindings/ulab/index.html)

github link: [v923z/micropython-ulab: a numpy-like fast vector module for micropython, circuitpython, and their derivatives (github.com)](https://github.com/v923z/micropython-ulab)

## AI Demo

```{admonition} Message
K230D chip development board to run the demo above requires changes `__main__` Medium `display_mode` Yes. `lcd` Displays the output as appropriate, with reduced resolution run according to the note. At the same time, some demo cannot run on K230D, as shown in the table above.
```

Download the latest [K230 firmware image](https://www.kendryte.com/resource?selected=0-0-3-0) or [K230D firmware image](https://www.kendryte.com/resource?selected=1-0-2-0) for your board, then follow the [Firmware Flashing Guide](../../userguide/how_to_burn_firmware.md).

After flashing the image, connect the board to the IDE as described in the [Visual Studio Code Extension User Guide](../../userguide/how_to_use_ide.md).

### Dynamic Gesture Recognition

#### Example Description

Dynamic gesture recognition implements the recognition of five dynamic gestures, which include: waving up, waving down, waving left, waving right, and finger pinching.

#### Code

Open the IDE, select File->Open File, and select the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->dynamic_gesture.py**. You can refer to the source code displayed by the IDE. Click the run button in the lower left corner of the IDE to demonstrate the demo.

#### Demonstration Effect

Please point your palm at the camera. After the corresponding direction palm appears in the upper left corner of the screen, make the actions of left, right, up, down, and five-finger pinching. After the action is recognized, the category of the dynamic gesture will be displayed and marked with an arrow.

### Gaze Estimation

#### Example Description

Gaze estimation predicts the direction of human eye gaze based on facial features. This application is a dual-model application. It first performs face detection, then predicts the gaze direction of the detected face, and marks it on the screen with arrows.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->eye_gaze.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to demonstrate the demo.

#### Demonstration Effect

The original image is as follows:

![eye_gaze](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/eye_gaze.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![eye_gaze_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/eye_gaze_res.jpg)

<a id="face-detection-demo"></a>

### Face Detection

#### Example Description

The face detection application detects every face in the video and marks them with detection boxes. At the same time, it marks the positions of five key points for each face: the left eye, right eye, nose tip, left mouth corner, and right mouth corner.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->face_detection.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to run the demo.

#### Demonstration Effect

The original image is as follows:

![face_det](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/face_det.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![face_det_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/face_det_res.jpg)

### Face Key Parts

#### Example Description

The face key parts application is a dual-model application. It first performs face detection on each frame of the video, then identifies 106 key points on each detected face, and draws the contours of the face, mouth, eyes, nose, and eyebrow areas based on the 106 key points.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->face_landmark.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo.

#### Demo Effect

The original image is as follows:

![face_landmark](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/face.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![face_landmark_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/face_landmark_res.jpg)

### Face Liveness Detection

#### Example Description

Face liveness detection is a single-model liveness detection example based on RGB images. The application first performs face detection on each frame of the video, and then performs liveness detection on each detected face to determine whether it is a live face.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->face_liveness_rgb.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

### Face 3D Mesh

#### Example Description

Face 3D Mesh is a multi-model application. First, face detection is performed on each frame of the video, then face alignment is performed using the face alignment model (3DDFA, 3D Dense Face Alignment), and finally the face mesh model is used to reconstruct the 3D mesh of each face in the image, obtaining the mesh of each face.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->face_mesh.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo.

#### Demo Effect

The original image is as follows:

![face_mesh](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/face.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![face_mesh_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/face_mesh_res.jpg)

### Face Parsing

#### Example Description

The Face Parsing (also known as Face Segmentation) application is a dual-model application. It first performs face detection, and then achieves segmentation of different parts of the face. Face segmentation includes pixel-level classification of regions such as eyes, nose, and mouth, with different areas marked in different colors on the screen.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->face_parse.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demo Effect

The original image is as follows:

![face_parse](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/face.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![face_parse_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/face_parse_res.jpg)

### Face Pose

#### Example Description

Face pose is a dual-model application. First, face detection is performed on each frame of the video, and then the face orientation is predicted for each detected face. Face orientation is represented using Euler angles (roll/yaw/pitch), where roll represents the degree of face tilting left and right, yaw represents the degree of face rotating left and right, and pitch represents the degree of face looking down and up. This application visualizes the face orientation on the screen by constructing a projection matrix.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->face_pose.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demo Effect

The original image is as follows:

![face_pose](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/face_pose.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![face_pose_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/face_pose_res.jpg)

### Face Registration

#### Example Description

Face-to-face registration is a preface task for face recognition, which features every picture in a face-to-face database, and includes a face-to-face profile in a bin file to be called by a face-to-face recognition program. The face-to-face profile is 512 dimensions.

#### Code

Open the IDE, select File -> Open File, and choose the corresponding script according to the following path: **This PC -> CanMV -> sdcard -> examples -> 05-AI-Demo -> face_registration.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE for demo demonstration.

#### Demonstration Effect

Register the image containing a face as face features and store them in the face feature database. The image below is one of the face images:

![id_2](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/id_2.png)

### Face Recognition

#### Example Description

The face recognition application identifies the identity of faces in each frame of the video based on registered face information. If the recognized face is found in the registration database, the identity information of the recognized face is annotated; otherwise, it is displayed as unknown.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->face_recognition.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo.

#### Demonstration Effect

The registered face original image is as follows:

![face_recognition](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/id_2.png)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![face_recognition_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/face_recognition_res.jpg)

### Fall Detection

#### Example Description

The drop test applies to the presence of humans in each picture in the video and to the drop state of humans. If not, the sign is NoFall, and if it falls, the sign is Fall.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script following this path: **This PC->CanMV->sdcard->examples->05-AI-Demo->falldown_detect.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demonstration Effect

The original image is as follows:

![falldown_det](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/falldown_detect.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![falldown_det_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/falldown_det_res.jpg)

### Rock-Paper-Scissors Game

#### Example Description

The Rock-Paper-Scissors Game is an entertaining game based on hand applications. First, keep no other palms in the screen, then one hand enters the camera to show rock/paper/scissors, while the machine will randomly show rock/paper/scissors at the same time. Finally, the winner is determined based on the best-of-three principle.

#### Code

Open the IDE, select File -> Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->finger_guessing.py**. You can refer to the source code displayed in the IDE. Click the run button at the bottom left of the IDE to perform the demo.

#### Demonstration Effect

Initially, please ensure the camera range is empty. When one hand enters the camera, show rock/paper/scissors. The rule follows a best-of-three system. Please experience it yourself.

### Palm Detection

#### Example Description

The palm detection application detects palms present in each frame of the video and marks palm detection boxes on the screen.

#### Code

Open the IDE, select File->Open File, and select the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->hand_detection.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to run the demo.

#### Demonstration Effect

The original image is as follows:

![hand_det](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/hand_det.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![hand_det_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/hand_det_res.jpg)

### Hand Keypoint Classification

#### Example Description

The hand keypoint classification application is a dual-model task. First, it detects the hands present in the video, then performs keypoint regression on the detected hands. After obtaining the keypoint information, it distinguishes different gestures by calculating the angle information between fingers. Currently, 9 gestures are supported as shown in the figure below.

![Supported Gestures Illustration](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/hand_class.jpg)

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->hand_keypoint_class.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demo Effect

The original image is as follows:

![hand_kp_cls](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/hand_rec.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![hand_kp_cls_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/hand_kp_cls_res.jpg)

### Hand Keypoint Detection

#### Example Description

Hand keypoint detection is a dual-model task. First, palm detection is performed on each frame of the video. Then, keypoint regression is applied to each detected palm to obtain 21 palm skeletal keypoint positions. The keypoints and the lines connecting them are marked on the screen.

#### Code

Open the IDE, select File -> Open File, and choose the corresponding script according to the following path: **This PC -> CanMV -> sdcard -> examples -> 05-AI-Demo -> hand_keypoint_detection.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demo Effect

The original image is as follows:

![hand_kp_det](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/hand_kp_cls.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![hand_kp_det_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/hand_kp_det.jpg)

### Gesture Recognition

#### Example Description

The gesture recognition application is a classification-based gesture recognition task. First, palm detection is performed on each frame of the video, and then the detected palm is fed into a classification model to obtain the recognized gesture. This is just an example, supporting 3 types of gestures as shown in the figure below.

![Gesture Recognition](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/hand_reco.jpg)

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->hand_recognition.py**, you can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo.

#### Demo Effect

The original image is as follows:

![hand_rec](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/hand_rec.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![hand_rec_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/hand_rec_res.jpg)

### Keyword Wake-up

#### Example Description

The keyword awakening application is typical of the audio application, and when the application is started, wake up by the word " Nam" near the microphone, and when the application recognizes the awakening word, it restores " I am ". The application development that requires the collection of audio data can also refer to the application.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->keyword_spotting.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to demonstrate the demo.

#### Demonstration Effect

Please approach the microphone and wake up with Nam, and when you wake up, k230 will answer "I am."

### License Plate Detection

#### Example Description

The license plate detection application detects license plates appearing in the video and marks them with a detection box on the screen.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->license_plate_det.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demonstration Effect

Please find your own license plate images for detection. This example involves license plate privacy, so no demonstration effect is provided.

### License Plate Recognition

#### Example Description

The license plate recognition application is a dual-model task. First, it detects license plates appearing in the video, then it performs recognition on each detected license plate, and annotates the recognized license plate content near the corresponding detection box.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->license_plate_det_rec.py**, you can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demonstration Effect

Please find license plate images yourself for recognition. This example involves license plate privacy, so no demonstration effect is provided.

### YOLO License Plate Detection

#### Example Description

The license plate detection application detects license plates appearing in videos and marks them with detection boxes on the screen. Different from the similar tasks above, the model for this task is trained using the CCPD2019 and CCPD2020 datasets, and the detection model uses the yolo11n pose model.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->license_plate_det_yolo.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demo Effect

Please find license plate images on your own for detection. This example involves license plate privacy, so no demo effect is provided.

### YOLO License Plate Detection and Recognition

#### Example Description

The license plate recognition application is a dual-model task. It first detects license plates appearing in the video, then recognizes each detected license plate, and marks the recognized license plate content near the corresponding detection box. Different from the similar tasks mentioned above, the models used in this task are trained with the CCPD2019 and CCPD2020 datasets, and the detection model uses the yolo11n pose model.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->license_plate_det_rec_yolo.py**. You can refer to the source code displayed in the IDE. Click the run button at the bottom left of the IDE to perform the demo demonstration.

#### Demonstration Effect

Please find license plate images by yourself for recognition. This example involves license plate privacy, so no demonstration effect is provided.

### Single Object Tracking

#### Example Description

The single object tracking application tracks and recognizes the object registered in the object box. After the application starts, it will wait for a period of time. During this period, place the object to be tracked (preferably with a color different from the background) into the object box. Once registration is complete, it will automatically enter the tracking state, and the object tracking box will move along with the object.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->nanotracker.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demonstration Effect

The original image is as follows:

![nanotracker](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/nanotracker.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![nanotracker_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/nanotracker_res.jpg)

### yolov8n Object Detection

#### Example Description

The yolov8n object detection application uses the yolov8n model to detect the 80 categories of COCO, and the detection results are marked on the screen in the form of detection boxes.

#### Code

Open the IDE, select File -> Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->object_detect_yolov8n.py**, you can refer to the source code displayed by the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demonstration Effect

The original image is as follows:

![yolov8n_det](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/yolov8n_det.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![yolov8n_det_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/yolov8n_det_res.jpg)

### OCR Detection

#### Example Description

The OCR detection application detects text appearing in the video, and the detection results are marked on the screen in the form of detection boxes.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->ocr_det.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demonstration Effect

The original image is as follows:

![ocr_det](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/ocr_det.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![ocr_det_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/ocr_det_res.jpg)

### OCR Recognition

#### Example Description

The OCR recognition application is a dual-model task. First, it detects the text in each frame of the video, then recognizes the detected text. Finally, the detection boxes are marked on the screen and the recognized text content is added near the detection boxes.

#### Code

Open the IDE, select File->Open File, and select the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->ocr_rec.py**, you can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo.

#### Demo Effect

The original image is as follows:

![ocr_rec](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/ocr_rec.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![ocr_rec_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/ocr_rec_res.jpg)

### Human Body Detection

#### Example Description

The human body detection application detects people in the video and marks them on the screen in the form of detection boxes.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->person_detection.py**. You can refer to the source code displayed in the IDE. Click the Run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demonstration Effect

The original image is as follows:

![person_det](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/person_det.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![person_det_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/person_det_res.jpg)

### Human Body Keypoint Detection

#### Example Description

The human body keypoint detection application uses the yolov8n-pose model to detect human posture. The detection results obtain the positions of 17 human skeletal keypoints and connect them with lines of different colors to display on the screen.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->person_keypoint_detect.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demo Effect

The original image is as follows:

![person_kp_det](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/person_kp_det.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![person_kp_det_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/person_kp_det_res.jpg)

### Puzzle Game

#### Example Description

The puzzle game is an entertaining hand-based game. When the application starts, keep the hand out of the camera's view and wait for the screen to initialize. The left side shows the randomly shuffled puzzle, and the right side shows the target puzzle. Once the hand enters the frame, spread the thumb and middle finger apart; the yellow point between the two fingers is used to locate the moving block. Quickly pinch the two fingers together and then open them again, and the yellow point turns into a blue point. Then the corresponding block moves to the adjacent empty space.

#### Code

Open the IDE, select File -> Open File, and choose the corresponding script to open following the path below: **This PC->CanMV->sdcard->examples->05-AI-Demo->puzzle_game.py**. You can refer to the source code displayed in the IDE. Click the Run button at the bottom-left corner of the IDE to perform the demo.

#### Demo Effect

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar. The distance of the lens is certain, the thumb and the middle finger are opened, the squares around the blank position are combing the thumb and the middle finger, and the blank and current squares are exchanged.

![puzzle_game_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/puzzle_game_res.jpg)

### yolov8n Segmentation

#### Example Description

The yolov8n segmentation application uses the yolov8n model to segment the 80 categories of objects from the COCO dataset that appear in the video, and displays them on the screen in the form of masks.

#### Code

Open the IDE, select File->Open File, and select the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->segment_yolov8n.py**, you can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE for demo demonstration.

#### Demonstration Effect

The original image is as follows:

![yolov8n_seg](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/yolov8n_seg.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar.

![yolov8n_seg_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/yolov8n_seg_res.jpg)

### Self Learning

#### Example Description

Self learning is a feature-based classification method. First, set labels in the code to specify the names of the items to be collected, then start the application. Follow the on-screen prompts to place the items to be collected into the feature collection box. After feature collection is complete, it will automatically enter the recognition state. Place the items to be recognized into the collection box, and the features of the items will be compared with those of the registered items. Classification is completed based on the similarity.

#### Code

Open the IDE, select File -> Open File, and choose the corresponding script according to the following path: **This PC -> CanMV -> sdcard -> examples -> 05-AI-Demo -> self_learning.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demo Effect

The pictures of apples and bananas to be learned are as follows:

![apple](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/apple.jpg)

![banana](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/banana.jpg)

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar. The apple and banana are placed in the frame to learn from the screen tips, and then automatically enter the recognition state, identifying the objects in the frame as apples and bananas and giving similar points.

![self_learning_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/self_learning_res.jpg)

### Magnifier

#### Example Description

The magnifier is a fun application based on hand features. After launching the application, ensure one hand is within the camera frame. Pinch your thumb and middle finger, position them at a certain location, then spread the two fingers apart. The magnified image of that area will be displayed near the two fingers.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->space_resize.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

#### Demo Effect

This is an example of the demonstration effect of the LCD screen (800*480) of 01studio, which is run by `display_mode` in the `__main__` function after `lcd`. The hdmi effect is similar. Squeeze the thumb and the middle finger, put it in the lens, then the thumb and the middle finger are opened and a small area around it is scaled up.

![space_resize_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/example/images/ai_demo/space_resize_res.jpg)

### Text-to-Speech (Chinese)

#### Example Description

Text-to-Speech (TTS, Chinese) is a typical audio application. You can modify the text in the main function. After the audio is generated, you can hear the generated audio through earphones. This application is relatively time-consuming, and the complete audio playback time is also relatively long, with the duration limited by the length of the generated text.

#### Code

Open IDE, select file-> open file, select scripts for each of the following:**This computer->CanMV->sdcard->examples->05-AI-Demo-> tts_zh.py**, You can refer to the source code shown by IDE. Click on the IDE running button at the lower left corner for a demo presentation.

#### Demonstration Effect

Please insert earphones or speakers, run the program, and the generated audio will be played after the generation is complete. Please experience it yourself!

### Human Body Segmentation

#### Example Description

The human body segmentation task divides the entire human body into 15 parts and represents them with different colors.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->body_seg.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

### Multi-command Word Wake-up

#### Example Description

Multi-command word wake-up is an extended version of keyword wake-up. It supports wake-up with four keywords: `xiaonanxiaonan`, `go`, `stop`, and `wow`, making it suitable for voice command control scenarios.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->multi_kws.py**. You can refer to the source code displayed in the IDE. Click the run button at the bottom left corner of the IDE to start the demo.

### Lightweight Face Registration

#### Example Description

The lightweight face registration uses a new face recognition model. Compared to the heavyweight model (44M), its model is less than 3M, making it suitable for the K230D face recognition registration process!

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->face_registration_lite.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower-left corner of the IDE to perform the demo.

### Lightweight Face Recognition

#### Example Description

The lightweight face recognition uses a new face recognition model. Compared to the heavyweight model (44M), its model size is less than 3M, making it suitable for face recognition processes that require frame rate performance or run on K230D!

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->face_recognition_lite.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to run the demo.

### YOLO11n Rotating Object Detection

#### Example Description

YOLO11n rotating object detection implements the detection of 15 types of objects with angles, including airplanes, ships, and more.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->yolo11n_obb.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

### YOLOv8n Rotating Object Detection

#### Example Description

YOLOv8n Rotating Object Detection implements 15 types of object detection with angle, including airplanes, ships, etc.

#### Code

Open the IDE, select File->Open File, and choose the corresponding script according to the following path: **This PC->CanMV->sdcard->examples->05-AI-Demo->yolov8n_obb.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower left corner of the IDE to perform the demo demonstration.

### YOLO26 Human Pose Keypoint Detection

#### Example Description

YOLO26 human pose keypoint detection uses YOLO26's pose model to detect people in the image and output 17 skeletal keypoints for each person (COCO format). Compared with YOLOv8's pose model, YOLO26 directly outputs results with semantic information, so **NMS is not required** during post-processing; therefore, the script does not have an `nms_threshold` parameter.

#### Code

Open the IDE, select File->Open File, and follow the path below to open the corresponding script: **This PC->CanMV->sdcard->examples->05-AI-Demo->yolo26_person_kp.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower-left corner of the IDE to run the demo.

### YuNet Face Detection

#### Example Description

YuNet is a lightweight face detection model. Compared with the retinaface class model used by default in the demo, it requires less computation and provides higher frame rates, making it suitable for speed-sensitive scenarios or scenarios where it needs to coexist with other models. Post-processing uses the `aidemo.yunet_postprocess` interface, which supports limiting the maximum number of faces returned per frame through the `top_k` parameter.

#### Code

Open the IDE, select File -> Open File, and follow the path below to open the corresponding script: **This PC -> CanMV -> sdcard -> examples -> 05-AI-Demo -> face_detect_yunet.py**. You can refer to the source code displayed in the IDE. Click the run button in the lower-left corner of the IDE to run the demo.

```{admonition} Message
`21-AI-With-Others/face_detect_yunet_from_mp4.py` provides a version of the same model for inference on local MP4 files, which can be used for batch analysis of offline videos.
```

### Face Pixelation and Counting

#### Example Description

Face mosaicking and counting are intended for privacy-protection scenarios: mosaic every face detected in the frame while also counting the number of people who have appeared in the frame. To ensure detection even when faces are small, the script performs multiple tiled detections on the frame by default (`FACE_TILES`).

A set of adjustable parameters is provided at the top of the script. Common parameters include:

| Parameter | Description |
| --- | --- |
| `PAD_RATIO` | Face-box expansion ratio, used to cover the hair and chin |
| `BLOCKS` | Number of mosaic blocks per face; a smaller value produces a coarser mosaic |
| `MASK_HOLD_MS` | Duration for which masking continues after a face is briefly lost, used to suppress flickering |
| `COUNT_PEOPLE` | Whether to enable people counting |
| `TRACK_MIN_HITS` | Number of consecutive detections required before a person is counted, used to suppress false detections |
| `TRACK_TIMEOUT_MS` | Track timeout duration; counting restarts after the timeout |
| `DRAW_BOXES` / `SHOW_COUNT` | Whether to draw face boxes and display the count |

```{admonition} Note
:class: warning
This demo is based on **face detection** rather than person segmentation, so it can only cover relatively frontal faces. Faces in profile or facing away from the camera are neither mosaicked nor counted. `MASK_HOLD_MS` can only mitigate momentary flickering and cannot resolve the case of faces remaining in profile.
```

#### Code

Open the IDE, select File->Open File, and follow the path below to open the corresponding script: **This PC->CanMV->sdcard->examples->05-AI-Demo->face_masking_count.py**. You can refer to the source code displayed in the IDE. Click the Run button in the lower-left corner of the IDE to run the demo.

### Multi-Object Tracking

#### Example Description

Multi-object tracking (MOT) builds on object detection by assigning each object a **stable ID**, ensuring that the same object retains the same number throughout the entire video, enabling applications such as people counting, trajectory plotting, and out-of-bounds detection.

The firmware includes the native `mot` module, which provides four tracking algorithms corresponding to four demo scripts:

| Script | Algorithm | Model | Description |
| --- | --- | --- | --- |
| bytetrack.py | ByteTrack | YOLOv8n pedestrian detection | Pure IoU association, fastest speed, **recommended as the first choice** |
| ocsort.py | OC-SORT | YOLOv8n pedestrian detection | Enhanced motion modeling, performs better when object motion is irregular |
| deepsort.py | DeepSort | YOLOv8n pedestrian detection + ReID feature model | Fuses appearance features, maintains IDs even after prolonged occlusion, with a significant frame-rate drop |
| botsort.py | BoT-SORT | YOLOv8n pedestrian detection + ReID feature model | Enhanced ByteTrack, highest accuracy, and also the greatest overhead |

For the complete parameter documentation of the `mot` module, see the [`mot` Module API Manual](../../api/aidemo/mot_module_api_manual.md).

```{admonition} Message
`deepsort.py` and `botsort.py` additionally need to load `feature.kmodel` to extract ReID features for each detection box, resulting in a significant frame-rate drop when there are many objects. If only stable IDs are needed without recovering from prolonged occlusions, use `bytetrack.py` preferentially.
```

#### Code

Open the IDE, select File->Open File, and follow the path below to select and open the corresponding script: **This PC->CanMV->sdcard->examples->05-AI-Demo->bytetrack.py** (or `ocsort.py`, `deepsort.py`, `botsort.py`). You can refer to the source code displayed in the IDE. Click the run button in the lower-left corner of the IDE to run the demo.

#### Demonstration

Point the camera at a scene where people are walking. Each detected pedestrian will be boxed and labeled with an `ID`. When the same person is briefly occluded and reappears, the ID should remain unchanged; if the ID frequently changes, refer to the development tips in the [`mot` module API manual](../../api/aidemo/mot_module_api_manual.md#mot-tips) to adjust the parameters.
