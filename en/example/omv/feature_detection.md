# Feature Detection Example

## Overview

In OpenMV, `find_hog`, `find_lines`, `find_rects`, `find_features`, and `get_regression` are some of the functions used for image processing and feature detection.

CanMV supports OpenMV algorithms and can also use these functions.

## Function Description

### find_hog

The `find_hog` function is used to detect objects in an image using HOG (Histogram of Oriented Gradients) feature descriptors. HOG is a feature description method commonly used for object detection.

- Syntax

```python
objects = img.find_hog(roi=None, threshold=0.5, min_size=(0, 0))
```

- Parameter Explanation

  - roi: Optional parameter that defines a Region of Interest. The default value is `None`, which means detection is performed on the entire image.
  - threshold: Confidence threshold. Only detection results with confidence greater than this value will be returned. The default value is `0.5`.
  - min_size: The minimum size of the detected object. Specified as a tuple of `(width, height)`. The default value is `(0, 0)`, which means there is no minimum size limit.

- Return Value

Returns a list containing the detected objects, where each object is a `Rect` object containing the position and size of the object.

### find_lines

The `find_lines` function is used to detect straight lines in an image. This function is suitable for finding long straight lines in an image.

- Syntax

```python
lines = img.find_lines(threshold=1000, theta_margin=20, rho_margin=20)
```

- Parameter Explanation

  - threshold: The minimum length of a line. The detected line must exceed this length. The default value is `1000`.
  - theta_margin: Tolerance for the angle. The unit is degrees. The default value is `20`.
  - rho_margin: Tolerance for the distance. The unit is pixels. The default value is `20`.

- Return Value

  Returns a list containing line information. Each line is a `Line` object containing the start point, end point, length, and angle of the line.

### find_rects

The `find_rects` function is used to detect rectangular regions in an image. This function can be used to find square or rectangular objects in an image.

- Syntax

```python
rects = img.find_rects(threshold=2000, margin=10)
```

- Parameter Explanation

  - threshold: The minimum area of the rectangle. The default value is `2000`.
  - margin: The margin tolerance for rectangle detection. The default value is `10`.

- Return Value

  Returns a list containing rectangle information. Each rectangle is a `Rect` object containing the coordinates and size of the rectangle.

### find_features

The `find_features` function is used to detect feature points in an image. These feature points can be used for tasks such as image matching and tracking.

- Syntax

```python
features = img.find_features(algorithm, threshold=10)
```

- Parameter Explanation

  - algorithm: The feature detection algorithm to use. Common algorithms include `image.FORBIDDEN`, `image.BRIEF`, etc.
  - threshold: The threshold for feature detection. The default value is `10`.

- Return Value

  Returns a list containing feature point information. Each feature point is a `Feature` object containing the position of the feature point and other information.

### get_regression

The `get_regression` function is used to detect regression lines from an image, i.e., straight lines that fit the data points. It is typically used to mark the trend or direction of data.

- Syntax

```python
line = img.get_regression(threshold=1000, min_length=10, max_distance=5)
```

- Parameter Explanation

  - threshold: The minimum length of the line. The default value is `1000`.
  - min_length: The minimum length of the fitted line. The default value is `10`.
  - max_distance: The maximum distance allowed from a data point to the regression line. The default value is `5`.

- Return Value

  Returns a `Line` object containing the regression line information, representing the fitted line.

### Summary

These functions are important tools in the OpenMV image processing library, each used for different vision tasks:

- `find_hog`: Detects objects based on HOG features.
- `find_lines`: Detects straight lines in an image.
- `find_rects`: Detects rectangular regions in an image.
- `find_features`: Detects feature points in an image.
- `get_regression`: Detects regression lines in an image.

## Example

Only a demo for finding line segments is listed here. For specific demos, please refer to the routines in the virtual USB drive that comes with the firmware.

```python
# Line Detection Example
#
# This example demonstrates how to find lines in an image. For each line
# object found in the image, it will return a line object containing the rotation of the line.
#
# Note: Line detection is done via the Hough transform:
# http://en.wikipedia.org/wiki/Hough_transform
# Please read the above link for more information about `theta` and `rho`.

# find_lines() finds infinitely long lines. Use find_line_segments() to find non-infinite lines.
import time, os, gc, sys

from media.sensor import *
from media.display import *
from media.media import *

DETECT_WIDTH = ALIGN_UP(640, 16)
DETECT_HEIGHT = 480

# All line objects have a `theta()` method to get their rotation angle (in degrees).
# You can filter lines based on their rotation angle.

min_degree = 0
max_degree = 179

# All line objects also have `x1()`, `y1()`, `x2()`, and `y2()` methods to get their endpoints,
# and a `line()` method to return all these values as a 4-tuple for use with `draw_line()`.

# About negative rho values:
#
# A [theta+0:-rho] tuple is the same as [theta+180:+rho].
sensor = None

def camera_init():
    global sensor

    # Construct a Sensor object with default configuration
    sensor = Sensor(width=DETECT_WIDTH,height=DETECT_HEIGHT)
    # sensor reset
    sensor.reset()
    # set horizontal mirror
    # sensor.set_hmirror(False)
    # set vertical flip
    # sensor.set_vflip(False)

    # set channel 0 output size
    sensor.set_framesize(width=DETECT_WIDTH,height=DETECT_HEIGHT)
    # set channel 0 output format
    sensor.set_pixformat(Sensor.GRAYSCALE)
    # use IDE as display output, if your screen cannot light up, refer to k230_canmv_display_module_api_manual in the API documentation for configuration
    Display.init(Display.VIRT, width= DETECT_WIDTH, height = DETECT_HEIGHT,fps=100,to_ide = True)
    # initialize MediaManager
    MediaManager.init()
    # sensor starts running
    sensor.run()

def camera_deinit():
    global sensor
    # sensor stops running
    sensor.stop()
    # destroy display
    Display.deinit()
    # sleep
    os.exitpoint(os.EXITPOINT_ENABLE_SLEEP)
    time.sleep_ms(100)
    # release media buffers
    MediaManager.deinit()

def capture_picture():

    fps = time.clock()
    while True:
        fps.tick()
        try:
            os.exitpoint()
            global sensor
            img = sensor.snapshot()

            # `threshold` controls the number of lines found in the image. Only lines with an edge difference magnitude sum greater than `threshold` will be detected.

            # More information about `threshold` - each pixel in the image contributes a magnitude value to a line.
            # The sum of all contributions is the magnitude of the line. When lines are merged, their magnitudes are added together.
            # Note that `threshold` filters out low-magnitude lines before merging. To view the magnitudes of unmerged lines, set `theta_margin` and `rho_margin` to 0.

            # `theta_margin` and `rho_margin` control merging of similar lines. If two lines have theta and rho values that differ by less than this margin, they will be merged.

            for l in img.find_lines(threshold = 1000, theta_margin = 25, rho_margin = 25):
                if (min_degree <= l.theta()) and (l.theta() <= max_degree):
                    img.draw_line([v for v in l.line()], color = (255, 0, 0))
                    print(l)

            # draw results to screen
            Display.show_image(img)
            img = None

            gc.collect()
            #print(fps.fps())
        except KeyboardInterrupt as e:
            print("user stop: ", e)
            break
        except BaseException as e:
            print(f"Exception {e}")
            break

def main():
    os.exitpoint(os.EXITPOINT_ENABLE)
    camera_is_init = False
    try:
        print("camera init")
        camera_init()
        camera_is_init = True
        print("camera capture")
        capture_picture()
    except Exception as e:
        print(f"Exception {e}")
    finally:
        if camera_is_init:
            print("camera deinit")
            camera_deinit()

if __name__ == "__main__":
    main()
```

```{admonition} Tip
For specific interface definitions, please refer to [image](../../api/openmv/image.md)
```
