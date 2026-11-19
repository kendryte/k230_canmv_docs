# Data Matrix Recognition Example

## Overview

Data Matrix code is a type of two-dimensional barcode widely used for marking and tracking small products. It consists of small black and white squares arranged in a rectangular or square grid.

CanMV supports the OpenMV algorithm and is able to recognize Data Matrix codes. The relevant interface is `find_datamatrices`.

## Example

This example sets the camera output to a 640x480 grayscale image and uses `image.find_datamatrices` to recognize Data Matrix codes.

```{tip}
If the recognition success rate is low, try adjusting the camera's mirror and flip settings.
```

```python
# 数据矩阵示例
import time
import math
import os
import gc
import sys

from media.sensor import *
from media.display import *
from media.media import *

# 定义检测图像的宽度和高度
DETECT_WIDTH = 640
DETECT_HEIGHT = 480

sensor = None

try:
    # 使用默认配置构造 Sensor 对象
    sensor = Sensor(width=DETECT_WIDTH, height=DETECT_HEIGHT)
    # 重置 sensor
    sensor.reset()

    # 设置输出大小和格式
    sensor.set_framesize(width=DETECT_WIDTH, height=DETECT_HEIGHT)
    sensor.set_pixformat(Sensor.GRAYSCALE)

    # 初始化显示
    Display.init(Display.VIRT, width=DETECT_WIDTH, height=DETECT_HEIGHT, fps=100)

    # 初始化媒体管理器
    MediaManager.init()
    # 启动 sensor
    sensor.run()

    fps = time.clock()

    while True:
        fps.tick()

        # 检查是否应该退出
        os.exitpoint()
        
        img = sensor.snapshot()
        for matrix in img.find_datamatrices():
            # 绘制识别到的 Data Matrix 码的矩形框
            img.draw_rectangle([v for v in matrix.rect()], color=(255, 0, 0))
            print_args = (matrix.rows(), matrix.columns(), matrix.payload(), (180 * matrix.rotation()) / math.pi, fps.fps())
            print("矩阵 [%d:%d], 内容 \"%s\", 旋转 %f (度), FPS %f" % print_args)

        # 将结果绘制到屏幕上
        Display.show_image(img)
        gc.collect()

except KeyboardInterrupt:
    print("用户停止")
except BaseException as e:
    print(f"异常 '{e}'")
finally:
    # 停止 sensor
    if isinstance(sensor, Sensor):
        sensor.stop()
    # 销毁 display
    Display.deinit()

    os.exitpoint(os.EXITPOINT_ENABLE_SLEEP)
    time.sleep_ms(100)

    # 释放媒体缓冲区
    MediaManager.deinit()
```

### Code Explanation

- **Import modules**: Import the necessary libraries to use sensor, display, and media management functions.
- **Define image dimensions**: Set the width and height of the detection image to 640x480.
- **Sensor configuration**: Create and configure the sensor object, setting the image output size and format (grayscale image).
- **Display initialization**: Configure the display output mode, selecting IDE output.
- **Main loop**:
  - Capture images and check exit conditions.
  - Recognize Data Matrix codes in the image, and draw a red rectangle around the code.
  - Print detailed information about the Data Matrix code, including the number of rows, columns, content, rotation angle, and frame rate.
- **Exception handling**: Capture user interrupts or other exceptions, ensuring the sensor stops normally and resources are released.

```{admonition} Message
For specific interface definitions, please refer to [find_datamatrices](../../api/openmv/image.md#find-datamatrices).
```
