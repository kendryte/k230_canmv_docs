# Barcode Recognition Examples

## Overview

A barcode is a visual pattern used to represent data, encoding information through stripes or patterns of different widths and spacings. Barcodes are widely used across various industries for automatic identification, storage, and management of data.

CanMV supports OpenMV algorithms and can recognize barcodes. The relevant interface is `find_barcodes`, which supports multiple barcode formats.

## Example

This example sets the camera output to a 640x480 grayscale image and uses `image.find_barcodes` to recognize barcodes.

```{tip}
If the recognition success rate is low, try adjusting the camera's mirror and flip settings, and make sure to leave a white area on both sides of the barcode.
```

```python
# 条形码检测示例
import time
import math
import os
import gc
import sys

from media.sensor import *
from media.display import *
from media.media import *

# 函数: 获取条形码类型的名称
def barcode_name(code):
    barcode_types = {
        image.EAN2: "EAN2",
        image.EAN5: "EAN5",
        image.EAN8: "EAN8",
        image.UPCE: "UPCE",
        image.ISBN10: "ISBN10",
        image.UPCA: "UPCA",
        image.EAN13: "EAN13",
        image.ISBN13: "ISBN13",
        image.I25: "I25",
        image.DATABAR: "DATABAR",
        image.DATABAR_EXP: "DATABAR_EXP",
        image.CODABAR: "CODABAR",
        image.CODE39: "CODE39",
        image.PDF417: "PDF417",
        image.CODE93: "CODE93",
        image.CODE128: "CODE128",
    }
    return barcode_types.get(code.type(), "未知条形码")

# 定义图像检测宽高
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

        # 识别图像中的条形码
        for code in img.find_barcodes():
            img.draw_rectangle([v for v in code.rect()], color=(255, 0, 0))  # 在识别到的条形码周围绘制矩形
            print_args = (
                barcode_name(code), 
                code.payload(), 
                (180 * code.rotation()) / math.pi, 
                code.quality(), 
                fps.fps()
            )
            print("条形码 %s, 内容 \"%s\", 旋转 %f (度), 质量 %d, FPS %f" % print_args)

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

### Code Description

- **Import modules**: Import the necessary libraries to use sensor, display, and media management functions.
- **barcode_name function**: Returns the name of the barcode based on its type, facilitating subsequent processing and display.
- **Sensor configuration**: Create and configure the sensor object, including setting the output image width, height, and format (grayscale image).
- **Display initialization**: Configure the display output method, with options for HDMI, LCD, or IDE.
- **Main loop**:
  - Capture images and check exit conditions.
  - Recognize barcodes in the image and draw a red rectangle around them.
  - Print detailed barcode information, including type, content, rotation angle, quality, and current frame rate.
- **Exception handling**: Catch user interruption or other exceptions to ensure the sensor stops properly and resources are released.

```{admonition} Message
For specific interface definitions, please refer to [find_barcodes](../../api/openmv/image.md#find_barcodes).
```
