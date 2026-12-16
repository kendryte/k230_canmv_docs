# Lightweight Image Processing (`cv_lite`) API Reference

## Overview

The `cv_lite` module is a lightweight image processing module implemented at the low level based on `OpenCV` for certain specific tasks. It provides accelerated versions of methods for common tasks as a **supplement** to methods in the `openmv` `image` module. Note that **it is not the `opencv` library and only provides accelerated versions of some tasks**.

For the common formats in the `cv_lite` module, the following descriptions are provided:

- Input data format: `ulab.numpy.ndarray` type, generally obtained through `image.to_numpy_ref()`.
- To convert an `ulab.numpy.ndarray` type back to an `image` instance, generally use `img = image.Image(image_width, image_height, image.GRAYSCALE,alloc=image.ALLOC_REF, data=np_data)`. Pay attention to whether the image type and data size meet the requirements.
- The first two items do not reallocate memory and use the same block of memory, so they do not take long.
- RGB888 format data can be used together with the openmv `image` module by converting it with `to_rgb565()`.

```{admonition} Note
Please flash the daliy_build firmware to implement cv_lite support: https://download.kendryte.com/developer/releases/canmv_k230_micropython/daily_build/
```

## API Reference

### grayscale_find_blobs

**Description**

Finds blobs (connected regions) in a grayscale image and returns their positional information.

**Syntax**

Ensure that the image output configured by Sensor is a grayscale image; otherwise, an error will occur.

```python
import cv_lite

image_shape = [480,640]  # Height, width

threshold = [230, 255]   # Binarization threshold range (bright regions) / Threshold range for binarization
min_area = 10            # Minimum target area / Minimum area to keep
kernel_size = 1          # Erosion kernel size (can be used for noise reduction) / Erosion kernel size

img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get image data reference

# Perform grayscale binarization and connected-component detection
blobs = cv_lite.grayscale_find_blobs(image_shape, img_np,threshold[0], threshold[1],min_area, kernel_size)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| threshold_min | Minimum binarization threshold, int type |
| threshold_max | Maximum binarization threshold, int type |
| min_area | Minimum region area, int type |
| kernel_size | Kernel size, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| blobs | List of blob positional information, with each group of 4 elements containing the positional information of one blob, including position x, y, w, h |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/grayscale_find_blobs.py`. Please open and run it in the K230 CanMV IDE.

### rgb888_find_blobs

**Description**

Finds blobs (connected regions) in an RGB888 image and returns their positional information.

**Syntax**

Ensure that the image output configured by Sensor is an RGB888 image; otherwise, an error will occur.

```python
import cv_lite

image_shape = [480,640]  # Height, width

threshold = [120, 255, 0, 50, 0, 50]

min_area = 100    # Minimum blob area / Minimum blob area
kernel_size = 1   # Erosion and dilation kernel size (for preprocessing) / Kernel size for morphological ops

# Capture a frame / Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 ndarray reference

# Call the cv_lite extension for blob detection, returning a [x, y, w, h, ...] list
blobs = cv_lite.rgb888_find_blobs(image_shape, img_np, threshold, min_area, kernel_size)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| threshold | Binarization threshold range, list type, including the threshold ranges of the R, G, and B channels |
| min_area | Minimum region area, int type |
| kernel_size | Kernel size, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| blobs | List of blob positional information, with each group of 4 elements containing the positional information of one blob, including position x, y, w, h |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_find_blobs.py`. Please open and run it in the K230 CanMV IDE.

### grayscale_find_circles

**Description**

Finds circles in a grayscale image and returns their positional information.

**Syntax**

Ensure that the image output configured by Sensor is a grayscale image; otherwise, an error will occur.

```python
import cv_lite

image_shape = [480,640]  # Height, width

# -------------------------------
# Hough circle detection parameters / Hough circle detection parameters
# -------------------------------
dp = 1            # Inverse ratio of resolution / Inverse ratio of resolution
minDist = 20      # Minimum distance between centers / Minimum distance between centers
param1 = 80       # Canny high threshold / Upper threshold for Canny edge detector
param2 = 20       # Accumulator threshold / Accumulator threshold for center detection
minRadius = 10    # Minimum circle radius / Minimum radius to detect
maxRadius = 50    # Maximum circle radius / Maximum radius to detect

# Capture a frame / Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get image ndarray reference / Get image data reference

# Detect circles / Detect circles using Hough Transform
# Return format: [x1, y1, r1, x2, y2, r2, ...]
circles = cv_lite.grayscale_find_circles(image_shape, img_np,dp, minDist,param1, param2,
minRadius, maxRadius)

```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| dp | Inverse ratio of accumulator resolution, float type |
| minDist | Minimum distance between centers, int type |
| param1 | Canny high threshold, int type |
| param2 | Accumulator threshold, int type |
| minRadius | Minimum circle radius, int type |
| maxRadius | Maximum circle radius, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| circles | List of circle information, with each group of 3 elements containing the information of one circle, including position x, y, r |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/grayscale_find_circles.py`. Please open and run it in the K230 CanMV IDE.

### rgb888_find_circles

**Description**

Finds circles in an RGB888 image and returns their positional information.

**Syntax**

Ensure that the image output configured by Sensor is an RGB888 image; otherwise, an error will occur.

```python
import cv_lite

image_shape = [480,640]  # Height, width

# -------------------------------
# Hough circle detection parameters / Hough Circle parameters
# -------------------------------
dp = 1           # Inverse ratio of accumulator resolution / Inverse ratio of accumulator resolution
minDist = 30     # Minimum distance between detected centers / Minimum distance between detected centers
param1 = 80      # Higher threshold for Canny edge detection / Higher threshold for Canny edge detection
param2 = 20      # Threshold for center detection in accumulator / Threshold for center detection in accumulator
minRadius = 10   # Minimum circle radius / Minimum circle radius
maxRadius = 50   # Maximum circle radius / Maximum circle radius

# Capture a frame / Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 ndarray reference

# Call the Hough circle detection function of the cv_lite extension, returning a list of circle parameters [x, y, r, ...]
circles = cv_lite.rgb888_find_circles(image_shape, img_np, dp, minDist, param1, param2, minRadius, maxRadius)

```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| dp | Inverse ratio of accumulator resolution to image resolution, float type |
| minDist | Minimum distance between detected centers, int type |
| param1 | High threshold for Canny edge detection, int type |
| param2 | Center detection threshold for the Hough transform, int type |
| minRadius | Minimum detectable circle radius, int type |
| maxRadius | Maximum detectable circle radius, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| circles | List of circle information, with each group of 3 elements containing the information of one circle, including position x, y, r |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_find_circles.py`. Please open and run it in the K230 CanMV IDE.

### grayscale_find_rectangles

**Description**

Finds rectangles in a grayscale image and returns their positional information.

**Syntax**

Ensure that the image output configured by Sensor is a grayscale image; otherwise, an error will occur.

```python
import cv_lite

image_shape = [480,640]  # Height, width

# -------------------------------
# Adjustable rectangle detection parameters / Adjustable rectangle detection parameters
# -------------------------------
canny_thresh1      = 50        # Canny low threshold / Canny low threshold
canny_thresh2      = 150       # Canny high threshold / Canny high threshold
approx_epsilon     = 0.04      # Polygon approximation accuracy ratio (smaller means more accurate fitting) / Polygon approximation accuracy
area_min_ratio     = 0.001     # Minimum area ratio (relative to the total image area) / Min area ratio
max_angle_cos      = 0.3       # Maximum cosine of the angle (smaller means closer to a rectangle) / Max cosine of angle between edges
gaussian_blur_size = 5         # Gaussian blur kernel size (odd number) / Gaussian blur kernel size

# Capture a frame / Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()

# Call the low-level rectangle detection function
# Return format: [x0, y0, w0, h0, x1, y1, w1, h1, ...]
rects = cv_lite.grayscale_find_rectangles(
    image_shape, img_np,
    canny_thresh1, canny_thresh2,
    approx_epsilon,
    area_min_ratio,
    max_angle_cos,
    gaussian_blur_size
)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| canny_thresh1 | Canny low threshold, int type |
| canny_thresh2 | Canny high threshold, int type |
| approx_epsilon | Polygon approximation accuracy ratio, float type |
| area_min_ratio | Minimum area ratio, float type |
| max_angle_cos | Maximum angle cosine, float type |
| gaussian_blur_size | Gaussian blur kernel size, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| rects | List of rectangle positional information, with each group of 4 elements containing the positional information of one rectangle, including position x, y, w, h |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/grayscale_find_rectangle.py`. Please open and run it in the K230 CanMV IDE.

### grayscale_find_rectangles_with_corners

**Description**

Finds rectangles in a grayscale image and returns their coordinate positions and corner coordinates.

**Syntax**

Ensure that the image output configured by Sensor is a grayscale image; otherwise, an error will occur.

```python
import cv_lite

image_shape = [480,640]  # Height, width

# -------------------------------
# Adjustable rectangle detection parameters / Adjustable rectangle detection parameters
# -------------------------------
canny_thresh1      = 50        # Canny low threshold / Canny low threshold
canny_thresh2      = 150       # Canny high threshold / Canny high threshold
approx_epsilon     = 0.04      # Polygon approximation accuracy ratio (smaller means more accurate fitting) / Polygon approximation accuracy
area_min_ratio     = 0.001     # Minimum area ratio (relative to the total image area) / Min area ratio
max_angle_cos      = 0.3       # Maximum cosine of the angle (smaller means closer to a rectangle) / Max cosine of angle between edges
gaussian_blur_size = 5         # Gaussian blur kernel size (odd number) / Gaussian blur kernel size

# Capture a frame / Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()

# Call the low-level rectangle detection function
# Return format: [[x0, y0, w0, h0, c1.x, c1.y, c2.x, c2.y, c3.x, c3.y, c4,x, c4.y], [x1, y1, w1, h1,c1.x, c1.y, c2.x, c2.y, c3.x, c3.y, c4,x, c4.y], ...]
rects = cv_lite.grayscale_find_rectangles_with_corners(
    image_shape, img_np,
    canny_thresh1, canny_thresh2,
    approx_epsilon,
    area_min_ratio,
    max_angle_cos,
    gaussian_blur_size
)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| canny_thresh1 | Canny low threshold, int type |
| canny_thresh2 | Canny high threshold, int type |
| approx_epsilon | Polygon approximation accuracy ratio, float type |
| area_min_ratio | Minimum area ratio, float type |
| max_angle_cos | Maximum angle cosine, float type |
| gaussian_blur_size | Gaussian blur kernel size, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| rects | List of rectangle positional information, with each element being a list containing the coordinate position and corner coordinates of one rectangle, for a total of 12 values |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/grayscale_find_rectangle_with_corners.py`. Please open and run it in the K230 CanMV IDE.

### rgb888_find_rectangles

**Description**

Finds rectangles in an RGB888 image and returns their positional information.

**Syntax**

Ensure that the image output configured by Sensor is an RGB888 image; otherwise, an error will occur.

```python
import cv_lite

image_shape = [480,640]  # Height, width

# -------------------------------
# Adjustable parameters (recommended for tuning during debugging) / Adjustable parameters (recommended for tuning)
# -------------------------------
canny_thresh1       = 50        # Canny low threshold / Canny edge low threshold
canny_thresh2       = 150       # Canny high threshold / Canny edge high threshold
approx_epsilon      = 0.04      # Polygon approximation accuracy (ratio) / Polygon approximation precision (ratio)
area_min_ratio      = 0.001     # Minimum area ratio (0~1) / Minimum area ratio (0~1)
max_angle_cos       = 0.5       # Maximum angle cosine (smaller means closer to a rectangle) / Max cosine of angle (smaller closer to rectangle)
gaussian_blur_size  = 5         # Gaussian blur kernel size (odd number) / Gaussian blur kernel size (odd number)

# Capture current frame / Capture current frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 ndarray reference / Get RGB888 ndarray reference

# Call the low-level rectangle detection function, returning the rectangle list [x0, y0, w0, h0, x1, y1, w1, h1, ...]
# Call underlying rectangle detection function, returns list of rectangles [x, y, w, h, ...]
rects = cv_lite.rgb888_find_rectangles(
    image_shape, img_np,
    canny_thresh1, canny_thresh2,
    approx_epsilon,
    area_min_ratio,
    max_angle_cos,
    gaussian_blur_size
)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| canny_thresh1 | Canny low threshold, int type |
| canny_thresh2 | Canny high threshold, int type |
| approx_epsilon | Polygon approximation accuracy ratio, float type |
| area_min_ratio | Minimum area ratio, float type |
| max_angle_cos | Maximum angle cosine, float type |
| gaussian_blur_size | Gaussian blur kernel size, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| rects | List of rectangle positional information, with each group of 4 elements containing the positional information of one rectangle, including position x, y, w, h |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_find_rectangels.py`. Please open and run it in the K230 CanMV IDE.

### rgb888_find_rectangles_with_corners

**Description**

Finds rectangles in an RGB888 image and returns their positional information and corner coordinates.

**Syntax**

Ensure that the image output configured by Sensor is an RGB888 image; otherwise, an error will occur.

```python
import cv_lite

image_shape = [480,640]  # Height, width

# -------------------------------
# Adjustable parameters (recommended for tuning during debugging) / Adjustable parameters (recommended for tuning)
# -------------------------------
canny_thresh1       = 50        # Canny low threshold / Canny edge low threshold
canny_thresh2       = 150       # Canny high threshold / Canny edge high threshold
approx_epsilon      = 0.04      # Polygon approximation accuracy (ratio) / Polygon approximation precision (ratio)
area_min_ratio      = 0.001     # Minimum area ratio (0~1) / Minimum area ratio (0~1)
max_angle_cos       = 0.5       # Maximum angle cosine (smaller means closer to a rectangle) / Max cosine of angle (smaller closer to rectangle)
gaussian_blur_size  = 5         # Gaussian blur kernel size (odd number) / Gaussian blur kernel size (odd number)

# Capture current frame / Capture current frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 ndarray reference / Get RGB888 ndarray reference

# Call the low-level rectangle detection function,
# Return the rectangle list [[x0, y0, w0, h0, c1.x, c1.y, c2.x, c2.y, c3.x, c3.y, c4,x, c4.y], [x1, y1, w1, h1,c1.x, c1.y, c2.x, c2.y, c3.x, c3.y, c4,x, c4.y], ...]
rects = cv_lite.rgb888_find_rectangles_with_corners(
    image_shape, img_np,
    canny_thresh1, canny_thresh2,
    approx_epsilon,
    area_min_ratio,
    max_angle_cos,
    gaussian_blur_size
)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| canny_thresh1 | Canny low threshold, int type |
| canny_thresh2 | Canny high threshold, int type |
| approx_epsilon | Polygon approximation accuracy ratio, float type |
| area_min_ratio | Minimum area ratio, float type |
| max_angle_cos | Maximum angle cosine, float type |
| gaussian_blur_size | Gaussian blur kernel size, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| rects | List of rectangle positional information, with each element being a list containing the coordinate position and corner coordinates of one rectangle, for a total of 12 values |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_find_rectangle_with_corners.py`. Please open and run it in the K230 CanMV IDE.

### grayscale_find_edges

**Description**

Finds edges in a grayscale image and returns the `ulab.numpy.ndarray` image data from edge detection. An `image` instance can be created based on the returned data.

**Syntax**

Ensure that the image output configured by Sensor is a grayscale image; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640]  # Height, width

# -------------------------------
# Edge detection parameters / Canny edge detection thresholds
# -------------------------------
threshold1 = 50  # Low threshold / Lower threshold
threshold2 = 80  # High threshold / Upper threshold

# Capture a frame / Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get ndarray reference / Get ndarray reference

# Call the cv_lite extension to perform edge detection / Perform edge detection
# Return grayscale edge image ndarray / Returns edge image ndarray
edge_np = cv_lite.grayscale_find_edges(
    image_shape, img_np, threshold1, threshold2)

# Wrap the edge image for display / Wrap ndarray as image for display
img_out = image.Image(image_shape[1], image_shape[0], image.GRAYSCALE,
                        alloc=image.ALLOC_REF, data=edge_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| threshold1 | Low threshold, int type |
| threshold2 | High threshold, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| edge_np | Image data after edge detection, ulab.numpy.ndarray type; an image instance can be created using this data |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/grayscale_find_edges.py`. Please open and run it in the K230 CanMV IDE.

### rgb888_find_edges

**Description**

Finds edges in an RGB888 image and returns the `ulab.numpy.ndarray` image data from edge detection. An `image` instance can be created using this data.

**Syntax**

Ensure that the image output configured by Sensor is an RGB888 image; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640]  # Height, width

# -------------------------------
# Edge detection parameters / Canny edge detection thresholds
# -------------------------------
threshold1 = 50  # Low threshold / Lower threshold
threshold2 = 80  # High threshold / Upper threshold

# Capture a frame / Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 ndarray reference

# Call the edge detection function of the cv_lite extension, returning a grayscale edge image ndarray
edge_np = cv_lite.rgb888_find_edges(image_shape, img_np, threshold1, threshold2)

# Construct a grayscale image object for display
img_out = image.Image(image_shape[1], image_shape[0], image.GRAYSCALE, alloc=image.ALLOC_REF, data=edge_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| threshold1 | Low threshold, int type |
| threshold2 | High threshold, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| edge_np | Image data after edge detection, ulab.numpy.ndarray type; an image instance can be created using this data |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_find_edges.py`. Please open and run it in the K230 CanMV IDE.

### grayscale_threshold_binary

**Description**

Binarizes a grayscale image and returns the binarized `ulab.numpy.ndarray` image data. An `image` instance can be created using this data.

**Syntax**

Ensure that the image output configured by Sensor is a grayscale image; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640]  # Height, width

# -------------------------------
# Binarization parameter settings / Binary threshold parameters
# -------------------------------
thresh = 130   # Threshold / Threshold value
maxval = 255   # Maximum value, white pixel value after binarization / Max value for white pixels

# Capture a frame / Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get ndarray reference / Get ndarray reference

# Call the cv_lite extension to perform binarization
# Return the binarized grayscale image ndarray / Returns binary image ndarray
binary_np = cv_lite.grayscale_threshold_binary(image_shape, img_np, thresh, maxval)

# Construct a grayscale image object for display / Wrap ndarray as grayscale image for display
img_out = image.Image(image_shape[1], image_shape[0], image.GRAYSCALE,
                        alloc=image.ALLOC_REF, data=binary_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| thresh | Threshold, int type |
| maxval | Maximum value, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| binary_np | Binarized image data, ulab.numpy.ndarray type; an image instance can be created using this data |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/grayscale_threshold_binary.py`. Please open and run it in the K230 CanMV IDE.

### rgb888_threshold_binary

**Description**

Binarizes an RGB888 image and returns the binarized `ulab.numpy.ndarray` image data. An `image` instance can be created using this data.

**Syntax**

Ensure that the image output configured by Sensor is an RGB888 image; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640]  # Height, width

# -------------------------------
# Binarization parameter settings / Binary threshold parameters
# -------------------------------
thresh = 130   # Threshold / Threshold value
maxval = 255   # Maximum value, white pixel value after binarization / Max value for white pixels

# Capture a frame / Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get ndarray reference / Get ndarray reference

# Call the binarization interface (returns ndarray) / Call binary threshold function (returns ndarray)
binary_np = cv_lite.rgb888_threshold_binary(image_shape, img_np, thresh, maxval)

# Construct a grayscale image for display / Construct grayscale image for display
img_out = image.Image(image_shape[1], image_shape[0], image.GRAYSCALE,
                        alloc=image.ALLOC_REF, data=binary_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| thresh | Threshold, int type |
| maxval | Maximum value, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| binary_np | Binarized image data, ulab.numpy.ndarray type; an image instance can be created using this data |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_threshold_binary.py`. Please open and run it in the K230 CanMV IDE.

### rgb888_adjust_exposure

**Description**

Adjusts exposure in an RGB888 image and returns the adjusted `ulab.numpy.ndarray` image data. An `image` instance can be created using this data for display.

**Syntax**

Ensure that the image output configured by Sensor is an RGB888 image; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640]  # Height, width

# -------------------------------
# Exposure gain factor (<1 reduces brightness, >1 increases brightness) / Exposure gain factor
# -------------------------------
exposure_gain = 2.5          # Recommended range: 0.2~3.0, 1.0 = no gain / Recommended range: 0.2~3.0, 1.0 = no gain

# Capture a frame / Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 image data reference / Get RGB888 ndarray reference (HWC)

# Apply exposure adjustment using the cv_lite module / Apply exposure adjustment using cv_lite module
exposed_np = cv_lite.rgb888_adjust_exposure(image_shape, img_np, exposure_gain)

# Wrap the image for display / Wrap processed image for display
img_out = image.Image(image_shape[1], image_shape[0], image.RGB888,
                        alloc=image.ALLOC_REF, data=exposed_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| exposure_gain | Exposure gain factor, float type |

**Return Value**

| Return Value | Description |
| --- | --- |
| exposed_np | Image data after exposure adjustment, ulab.numpy.ndarray type; an image instance can be created using this data |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_adjust_exposure.py`. Please open and run it in the K230 CanMV IDE.

### rgb888_adjust_exposure_fast

**Description**

Quickly adjusts exposure in an RGB888 image and returns the adjusted `ulab.numpy.ndarray` image data. An `image` instance can be created using this data for display. This method is an accelerated version of the software exposure method above.

**Syntax**

Ensure that the image output configured by Sensor is an RGB888 image; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640]  # Height, width

# -------------------------------
# Exposure adjustment parameters / Exposure gain parameter
# exposure_gain: Exposure gain factor; the recommended range is 0.2 ~ 3.0
# Less than 1.0 reduces exposure (darker), and greater than 1.0 increases exposure (brighter)
# exposure_gain < 1.0: darker, > 1.0: brighter
# -------------------------------
exposure_gain = 2.5  # Example: brighten the image by 1.5x / Example: brighten image by 1.5x

# Capture a frame / Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 image reference / Get RGB888 ndarray (HWC)

# Apply exposure adjustment using the cv_lite module / Apply exposure gain using cv_lite
exposed_np = cv_lite.rgb888_adjust_exposure_fast(
    image_shape,
    img_np,
    exposure_gain
)

# Construct an image for display / Wrap processed image for display
img_out = image.Image(image_shape[1], image_shape[0], image.RGB888,
                        alloc=image.ALLOC_REF, data=exposed_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| exposure_gain | Exposure gain factor, float type |

**Return Value**

| Return Value | Description |
| --- | --- |
| exposed_np | Image data after exposure adjustment, ulab.numpy.ndarray type; an image instance can be created using this data |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_adjust_exposure_fast.py`. Please open and run it in the K230 CanMV IDE.

### rgb888_white_balance_gray_world

**Description**

Performs white balance using the gray world algorithm on an RGB888 image. This is the standard (non-accelerated) version. It returns the white-balanced `ulab.numpy.ndarray` image data, and an image instance can be created using this data for display.

**Syntax**

```python
balanced_np = cv_lite.rgb888_white_balance_gray_world(image_shape, img_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |

**Return Value**

| Return Value | Description |
| --- | --- |
| balanced_np | White-balanced image data, ulab.numpy.ndarray type |

### rgb888_white_balance_gray_world_fast

**Description**

Quickly performs white balance using the gray world algorithm on an RGB888 image and returns the white-balanced `ulab.numpy.ndarray` image data. An image instance can be created using this data for display. This method is an accelerated version of `rgb888_white_balance_gray_world`.

**Syntax**

Ensure that the image output configured by Sensor is an RGB888 image; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640]  # Height, width

# Capture a frame / Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 image reference / Get RGB888 ndarray reference (HWC)

# Perform accelerated gray world white balance using cv_lite
# Apply fast gray world white balance
balanced_np = cv_lite.rgb888_white_balance_gray_world_fast(image_shape, img_np)

# Wrap the image for display / Wrap processed image for display
img_out = image.Image(image_shape[1], image_shape[0], image.RGB888,alloc=image.ALLOC_REF, data=balanced_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |

**Return Value**

| Return Value | Description |
| --- | --- |
| balanced_np | White-balanced image data, ulab.numpy.ndarray type; an image instance can be created using this data |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_white_balance_gray_world_fast.py`. Please open and run it in the K230 CanMV IDE.

### rgb888_white_balance_gray_world_fast_ex

**Description**

Quickly performs white balance using the gray world algorithm on an RGB888 image and returns the white-balanced `ulab.numpy.ndarray` image data. An image instance can be created using this data for display. This method is a version of the method above with adjustable parameters.

**Syntax**

Ensure that the image output configured by Sensor is an RGB888 image; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640]  # Height, width

# -------------------------------
# Set white balance parameters / White balance parameters
# -------------------------------
gain_clip = 2.5             # Gain limit coefficient to prevent color casts / Gain limit to prevent color blowout
brightness_boost = 1.25     # Brightness enhancement coefficient / Global brightness boost

# Capture a frame / Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 image reference / Get RGB888 ndarray reference (HWC)

# Perform accelerated gray world white balance using cv_lite (with adjustable parameters)
# Apply fast gray world white balance with tunable parameters
balanced_np = cv_lite.rgb888_white_balance_gray_world_fast_ex(
    image_shape,
    img_np,
    gain_clip,
    brightness_boost
)

# Wrap the image for display / Wrap processed image for display
img_out = image.Image(image_shape[1], image_shape[0], image.RGB888,
                        alloc=image.ALLOC_REF, data=balanced_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| gain_clip | Gain limit coefficient, float type |
| brightness_boost | Brightness enhancement coefficient, float type |

**Return Value**

| Return Value | Description |
| --- | --- |
| balanced_np | White-balanced image data, ulab.numpy.ndarray type; an image instance can be created using this data for display |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_white_balance_gray_world_fast_ex.py`. Please open and run it in the K230 CanMV IDE.

### rgb888_white_balance_white_patch

**Description**

Performs white balance using the white patch algorithm on an RGB888 image and returns the white-balanced `ulab.numpy.ndarray` image data. An image instance can be created using this data for display.

**Syntax**

Ensure that the image output configured by Sensor is an RGB888 image; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640]  # Height, width

# Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # RGB888 original image (ulab ndarray)

# Call the cv_lite extension module for white patch white balance
balanced_np = cv_lite.rgb888_white_balance_white_patch(image_shape, img_np)

# Construct an RGB888 display image
img_out = image.Image(image_shape[1], image_shape[0], image.RGB888,
                        alloc=image.ALLOC_REF, data=balanced_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |

**Return Value**

| Return Value | Description |
| --- | --- |
| balanced_np | White-balanced image data, ulab.numpy.ndarray type; an image instance can be created using this data |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_white_balance_white_patch.py`. Please open and run it in the K230 CanMV IDE.

### rgb888_white_balance_white_patch_ex

**Description**

Performs white balance using the white patch algorithm on an RGB888 image and returns the white-balanced `ulab.numpy.ndarray` image data. An image instance can be created using this data for display. This method is a version of the method above with adjustable parameters.

**Syntax**

Ensure that the image output configured by Sensor is an RGB888 image; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640]  # Height, width

# -------------------------------
# White balance parameters / White balance config
# -------------------------------
top_percent = 5.0          # Percentage of the brightest pixels used for white point estimation / Top N% brightest pixels used for white patch
gain_clip = 2.5            # Maximum gain limit / Limit gain to avoid over-brightening
brightness_boost = 1.1     # Brightening factor / Global brightness scaling

# Capture a frame / Capture one frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get image data reference (ulab ndarray)

# Perform white patch white balance / Apply white patch white balance with parameters
balanced_np = cv_lite.rgb888_white_balance_white_patch_ex(
    image_shape, img_np,
    top_percent,
    gain_clip,
    brightness_boost
)

# Wrap the image for display / Wrap balanced image as displayable image object
img_out = image.Image(image_shape[1], image_shape[0], image.RGB888,
                        alloc=image.ALLOC_REF, data=balanced_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| top_percent | Percentage of the brightest pixels used for white point estimation, float type |
| gain_clip | Maximum gain limit, float type |
| brightness_boost | Brightening factor, float type |

**Return Value**

| Return Value | Description |
| --- | --- |
| balanced_np | White-balanced image data, ulab.numpy.ndarray type; an image instance can be created using this data for display |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_white_balance_white_patch_ex.py`. Please open and run it in the K230 CanMV IDE.

### rgb888_erode

**Description**

Performs erosion on an RGB888 image and returns the single-channel `ulab.numpy.ndarray` image data after erosion. An image instance can be created using this data for display.

**Syntax**

Ensure that the image output configured by Sensor is an RGB888 image; otherwise, an error will occur.

```python
import cv_lite

# -------------------------------
# Erosion algorithm parameter settings / Erosion parameters
# -------------------------------
kernel_size = 3         # Convolution kernel size (must be odd, such as 3, 5, 7) / Kernel size (must be odd)
iterations = 1          # Number of erosion iterations / Number of erosion passes
threshold_value = 100   # Binarization threshold (0 = use automatic Otsu threshold) / Threshold for binarization (0 = Otsu)

# Capture a frame / Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 ndarray reference / Get RGB888 ndarray reference (HWC)

# Apply erosion (automatically converted to grayscale before processing) / Apply erosion (converts RGB to gray internally)
eroded_np = cv_lite.rgb888_erode(
    image_shape,
    img_np,
    kernel_size,
    iterations,
    threshold_value
)

# Construct an image for display (grayscale format) / Wrap eroded grayscale image for display
img_out = image.Image(image_shape[1], image_shape[0], image.GRAYSCALE,
                        alloc=image.ALLOC_REF, data=eroded_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], such as [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| kernel_size | Convolution kernel size, int type |
| iterations | Number of erosion iterations, int type |
| threshold_value | Binarization threshold, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| eroded_np | Image data after erosion, ulab.numpy.ndarray type |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_erode.py`. Please open and run it in the K230 CanMV IDE.

### rgb888_dilate

**Description**

Performs dilation on an RGB888 image and returns the dilated single-channel ulab.numpy.ndarray image data, which can be used to create an image instance for display.

**Syntax**

Ensure that the Sensor is configured to output RGB888 images; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640] # Height, width

# -------------------------------
# Dilation parameters
# -------------------------------
kernel_size = 3         # Kernel size (recommended to be odd, but some implementations support even values)
iterations = 1          # Number of dilation passes
threshold_value = 100   # Threshold for binarization (0 = use Otsu automatically)

# Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 ndarray reference

# Apply dilation (converts RGB to gray internally)
result_np = cv_lite.rgb888_dilate(
    image_shape,
    img_np,
    kernel_size,
    iterations,
    threshold_value
)

# Wrap dilated grayscale image for display
img_out = image.Image(image_shape[1], image_shape[0], image.GRAYSCALE,
                        alloc=image.ALLOC_REF, data=result_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], e.g. [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| kernel_size | Kernel size, int type |
| iterations | Number of dilation passes, int type |
| threshold_value | Binarization threshold, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| dilated_np | Dilated image data, ulab.numpy.ndarray type |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_dilate.py`. Open and run it in the K230 CanMV IDE.

### rgb888_open

**Description**

Performs opening on an RGB888 image and returns the opened single-channel ulab.numpy.ndarray image data, which can be used to create an image instance for display.

**Syntax**

Ensure that the Sensor is configured to output RGB888 images; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640] # Height, width

# -------------------------------
# Opening parameters
# -------------------------------
kernel_size = 3         # Kernel size (should be odd)
iterations = 1          # Number of morphological passes
threshold_value = 100   # Threshold for binarization (0 = use Otsu automatically)

# Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 ndarray reference (HWC)

# Apply opening (erode then dilate)
open_np = cv_lite.rgb888_open(
    image_shape,
    img_np,
    kernel_size,
    iterations,
    threshold_value
)

# Wrap processed grayscale image for display
img_out = image.Image(image_shape[1], image_shape[0], image.GRAYSCALE,
                        alloc=image.ALLOC_REF, data=open_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], e.g. [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| kernel_size | Kernel size, int type |
| iterations | Number of opening passes, int type |
| threshold_value | Binarization threshold, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| opened_np | Opened image data, ulab.numpy.ndarray type |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_open.py`. Open and run it in the K230 CanMV IDE.

### rgb888_close

**Description**

Performs closing on an RGB888 image and returns the closed single-channel ulab.numpy.ndarray image data, which can be used to create an image instance for display.

**Syntax**

Ensure that the Sensor is configured to output RGB888 images; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640] # Height, width

# -------------------------------
# Closing parameters
# -------------------------------
kernel_size = 3         # Kernel size (recommended odd)
iterations = 1          # Number of morphological passes
threshold_value = 100   # Threshold for binarization (0 = use Otsu automatically)

# Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 ndarray reference (HWC)

# Apply closing (dilate then erode)
closed_np = cv_lite.rgb888_close(
    image_shape,
    img_np,
    kernel_size,
    iterations,
    threshold_value
)

# Wrap processed grayscale image for display
img_out = image.Image(image_shape[1], image_shape[0], image.GRAYSCALE,
                        alloc=image.ALLOC_REF, data=closed_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], e.g. [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| kernel_size | Kernel size, int type |
| iterations | Number of closing passes, int type |
| threshold_value | Binarization threshold, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| closed_np | Closed image data, ulab.numpy.ndarray type |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_close.py`. Open and run it in the K230 CanMV IDE.

### rgb888_tophat

**Description**

Performs a top-hat operation on an RGB888 image and returns the resulting single-channel ulab.numpy.ndarray image data, which can be used to create an image instance for display.

**Syntax**

Ensure that the Sensor is configured to output RGB888 images; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640] # Height, width

# -------------------------------
# Top-Hat parameters
# -------------------------------
kernel_size = 3         # Kernel size (recommended odd)
iterations = 1          # Number of morphological passes
threshold_value = 100   # Threshold for binarization (0 = use Otsu automatically)

# Capture a frame and convert to ndarray
img = sensor.snapshot()
img_np = img.to_numpy_ref()

# Apply Top-Hat operation
# Top-Hat = Original - Opening
tophat_np = cv_lite.rgb888_tophat(
    image_shape,
    img_np,
    kernel_size,
    iterations,
    threshold_value
)

# Wrap result as image and display
img_out = image.Image(image_shape[1], image_shape[0], image.GRAYSCALE,
                        alloc=image.ALLOC_REF, data=tophat_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], e.g. [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| kernel_size | Kernel size, int type |
| iterations | Number of top-hat passes, int type |
| threshold_value | Binarization threshold, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| tophat_np | Top-hat image data, ulab.numpy.ndarray type |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_tophat.py`. Open and run it in the K230 CanMV IDE.

### rgb888_blackhat

**Description**

Performs a black-hat operation on an RGB888 image and returns the resulting single-channel ulab.numpy.ndarray image data, which can be used to create an image instance for display.

**Syntax**

Ensure that the Sensor is configured to output RGB888 images; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640] # Height, width

# -------------------------------
# Black-Hat parameters
# -------------------------------
kernel_size = 3         # Kernel size (recommended odd)
iterations = 1          # Number of morphological passes
threshold_value = 100   # Threshold for binarization (0 = use Otsu automatically)

# Capture a frame and convert to ndarray
img = sensor.snapshot()
img_np = img.to_numpy_ref()

# Apply Black-Hat operation
# Black-Hat = Closing - Original
blackhat_np = cv_lite.rgb888_blackhat(
    image_shape,
    img_np,
    kernel_size,
    iterations,
    threshold_value
)

# Wrap result as image and display
img_out = image.Image(image_shape[1], image_shape[0], image.GRAYSCALE,
                        alloc=image.ALLOC_REF, data=blackhat_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], e.g. [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| kernel_size | Kernel size, int type |
| iterations | Number of black-hat passes, int type |
| threshold_value | Binarization threshold, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| blackhat_np | Black-hat image data, ulab.numpy.ndarray type |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_blackhat.py`. Open and run it in the K230 CanMV IDE.

### rgb888_gradient

**Description**

Performs a morphological gradient operation on an RGB888 image and returns the resulting single-channel ulab.numpy.ndarray image data, which can be used to create an image instance for display.

**Syntax**

Ensure that the Sensor is configured to output RGB888 images; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640] # Height, width

# ================================
# Morphological Gradient parameters
# ================================
kernel_size = 3        # Kernel size (recommended odd)
iterations = 1         # Number of morphology iterations
threshold_value = 100  # Threshold value (0=use Otsu)

# Capture image and convert to ndarray
img = sensor.snapshot()
img_np = img.to_numpy_ref()

# Call morphological gradient (dilate - erode)
gradient_np = cv_lite.rgb888_gradient(image_shape, img_np, kernel_size, iterations, threshold_value)

# Construct grayscale image for display
img_out = image.Image(image_shape[1], image_shape[0], image.GRAYSCALE,
                        alloc=image.ALLOC_REF, data=gradient_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], e.g. [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| kernel_size | Kernel size, int type |
| iterations | Number of morphology iterations, int type |
| threshold_value | Binarization threshold, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| gradient_np | Morphological gradient image data, ulab.numpy.ndarray type |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_gradient.py`. Open and run it in the K230 CanMV IDE.

### rgb888_mean_blur

**Description**

Performs mean blur on an RGB888 image. This is the standard (non-accelerated) version.

**Syntax**

```python
mean_blur_np = cv_lite.rgb888_mean_blur(image_shape, img_np, kernel_size)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], e.g. [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| kernel_size | Kernel size, int type (must be odd) |

**Return Value**

| Return Value | Description |
| --- | --- |
| mean_blur_np | Mean-blurred image data, ulab.numpy.ndarray type |

### rgb888_mean_blur_fast

**Description**

Performs fast mean blur on an RGB888 image and returns the blurred ulab.numpy.ndarray image data, which can be used to create an image instance for display. This method is an accelerated version of `rgb888_mean_blur`.

**Syntax**

Ensure that the Sensor is configured to output RGB888 images; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640] # Height, width

# -------------------------------
# Mean blur kernel size
# Must be odd, e.g. 3 / 5 / 7
# -------------------------------
kernel_size = 3

# Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 ndarray (HWC)

# Apply mean blur using cv_lite
mean_blur_np = cv_lite.rgb888_mean_blur_fast(
    image_shape,
    img_np,
    kernel_size
)

# Wrap processed image for display
img_out = image.Image(image_shape[1], image_shape[0], image.RGB888,
                        alloc=image.ALLOC_REF, data=mean_blur_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], e.g. [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| kernel_size | Kernel size, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| mean_blur_np | Mean-blurred image data, ulab.numpy.ndarray type |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_mean_blur.py`. Open and run it in the K230 CanMV IDE.

### rgb888_gaussian_blur_fast

**Description**

Performs Gaussian blur on an RGB888 image and returns the blurred ulab.numpy.ndarray image data, which can be used to create an image instance for display.

**Syntax**

Ensure that the Sensor is configured to output RGB888 images; otherwise, an error will occur.

```python
import cv_lite
import image

image_shape = [480,640] # Height, width

# -------------------------------
# Gaussian blur kernel size
# Must be odd, e.g. 3 / 5 / 7
# -------------------------------
kernel_size = 3

# Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 ndarray (HWC)

# Apply Gaussian blur using cv_lite
gaussian_blur_np = cv_lite.rgb888_gaussian_blur_fast(
    image_shape,
    img_np,
    kernel_size
)

# Wrap processed image for display
img_out = image.Image(image_shape[1], image_shape[0], image.RGB888,
                        alloc=image.ALLOC_REF, data=gaussian_blur_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], e.g. [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| kernel_size | Kernel size, int type |

**Return Value**

| Return Value | Description |
| --- | --- |
| gaussian_blur_np | Gaussian-blurred image data, ulab.numpy.ndarray type |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_gaussian_blur.py`. Open and run it in the K230 CanMV IDE.

### rgb888_calc_histogram

**Description**

Calculates the histogram of an RGB888 image and returns the histogram data.

**Syntax**

```python
import cv_lite

# Capture a frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 ndarray reference (HWC)

# Calculate RGB888 histogram using cv_lite (3x256 array)
hist = cv_lite.rgb888_calc_histogram(image_shape, img_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, including width and height, e.g. [1920,1080] |
| img_np | Image data reference |

**Return Value**

| Return Value | Description |
| --- | --- |
| hist | Histogram data |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_calc_histogram.py`. Open and run it in the K230 CanMV IDE.

### rgb888_find_corners

**Description**

Finds corners in an RGB888 image and returns their coordinates.

**Syntax**

Ensure that the Sensor is configured to output RGB888 images; otherwise, an error will occur.

```python
import cv_lite

image_shape = [240,320] # Height, width

# -------------------------------
# Adjustable parameters (recommended for tuning)
# -------------------------------
max_corners       = 20        # Maximum number of corners
quality_level     = 0.01      # Shi-Tomasi corner quality factor (0.01 ~ 0.1)
min_distance      = 20.0      # Minimum distance between corners

# Capture current frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 ndarray reference

# Call the corner detection function and return the corner array [x0, y0, x1, y1, ...]
corners = cv_lite.rgb888_find_corners(
    image_shape, img_np,
    max_corners,
    quality_level,
    min_distance
)

# Traverse the corner array and draw the corners
for i in range(0, len(corners), 2):
    x = corners[i]
    y = corners[i + 1]
    img.draw_circle(x, y, 3, color=(0, 255, 0), fill=True)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, including width and height, e.g. [240,320] |
| img_np | Image data reference |
| max_corners | Maximum number of corners |
| quality_level | Shi-Tomasi corner quality factor |
| min_distance | Minimum distance |

**Return Value**

| Return Value | Description |
| --- | --- |
| corners | Array of corner coordinates, with each pair of numbers representing the coordinates of one corner, e.g. [x0,y0,x1,y1,...] |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_find_corners.py`. Open and run it in the K230 CanMV IDE.

### rgb888_undistort

**Description**

Performs distortion correction on an RGB888 image using camera calibration parameters and distortion coefficients. Three methods are provided: default distortion correction, fast distortion correction, and distortion correction with an optimized camera matrix.

**Syntax**

Ensure that the Sensor is configured to output RGB888 images; otherwise, an error will occur.

```python
import cv_lite

image_shape = [480,640] # Height, width

# -------------------------------
# Camera intrinsics and distortion coefficients
# -------------------------------
camera_matrix = [1601.79998, 0.0, 960.2537,0.0, 1600.6784, 496.5050,0.0, 0.0, 1.0]
dist_coeffs = [0.16096, -0.73425, -0.01634, -0.00896, 0.41294]
dist_len=len(dist_coeffs)

# Capture an image frame
img = sensor.snapshot()
img_np = img.to_numpy_ref()  # Get RGB888 ndarray reference (HWC)

# Distortion correction
result_np = cv_lite.rgb888_undistort(image_shape,img_np,camera_matrix,dist_coeffs,dist_len)
# Fast distortion correction
# result_np = cv_lite.rgb888_undistort_fast(image_shape,img_np,camera_matrix,dist_coeffs,dist_len)
# Distortion correction with an optimized camera matrix
# result_np = cv_lite.rgb888_undistort_new_cam_mat(image_shape,img_np,camera_matrix,dist_coeffs,dist_len)

# Construct an image object for display
img_out = image.Image(image_shape[1], image_shape[0], image.RGB888,
                        alloc=image.ALLOC_REF, data=result_np)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, including width and height, e.g. [480,640] |
| img_np | Image data reference |
| camera_matrix | Camera intrinsic matrix |
| dist_coeffs | Distortion coefficients |
| dist_len | Number of distortion coefficients |

**Return Value**

| Return Value | Description |
| --- | --- |
| result_np | Corrected image data in ulab.numpy.ndarray format, which can be used to create an image instance |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_undistort.py`. Open and run it in the K230 CanMV IDE.

### rgb888_undistort_fast

**Description**

Performs fast distortion correction on an RGB888 image. This is an accelerated version of `rgb888_undistort` that uses an optimized interpolation algorithm to improve processing speed.

**Syntax**

```python
result_np = cv_lite.rgb888_undistort_fast(image_shape, img_np, camera_matrix, dist_coeffs, dist_len)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], e.g. [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| camera_matrix | Camera intrinsic matrix (flattened 3×3) |
| dist_coeffs | Distortion coefficients |
| dist_len | Number of distortion coefficients |

**Return Value**

| Return Value | Description |
| --- | --- |
| result_np | Corrected image data, ulab.numpy.ndarray type |

### rgb888_undistort_new_cam_mat

**Description**

Performs distortion correction using a recalculated camera matrix. This variant internally recalculates the optimal camera matrix before applying the correction, which can improve output quality when the original camera matrix is not optimal.

**Syntax**

```python
result_np = cv_lite.rgb888_undistort_new_cam_mat(image_shape, img_np, camera_matrix, dist_coeffs, dist_len)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, in the order [height, width], e.g. [480,640] |
| img_np | Image data reference, ulab.numpy.ndarray type |
| camera_matrix | Camera intrinsic matrix (flattened 3×3) |
| dist_coeffs | Distortion coefficients |
| dist_len | Number of distortion coefficients |

**Return Value**

| Return Value | Description |
| --- | --- |
| result_np | Image data corrected using the optimized camera matrix, ulab.numpy.ndarray type |

### rgb888_pnp_distance

**Description**

Given the real-world dimensions of an ROI region and its corresponding projected position in the image, the relative position between the camera and the object, especially the distance Z, can be estimated in combination with the camera intrinsic parameters.

**Syntax**

Ensure that the Sensor is configured to output RGB888 images; otherwise, an error will occur.

```python
import cv_lite

image_shape = [480, 640]  # Height x Width

# -------------------------------
# Camera intrinsics and distortion coefficients
# -------------------------------
camera_matrix = [
    1601.79998, 0.0, 960.2537,
    0.0, 1600.6784, 496.5050,
    0.0, 0.0, 1.0
]
dist_coeffs = [0.16096, -0.73425, -0.01634, -0.00896, 0.41294]
dist_len = len(dist_coeffs)
# Real-world size of detected ROI (cm)
roi_width_real = 3.0     # Blob width in real world
roi_height_real = 3.0    # Blob height in real world
roi = [200, 200, 300, 300] # xywh, can be replaced with the detected region

img = sensor.snapshot()          # Capture one frame
img_np = img.to_numpy_ref()      # Get NumPy reference to RGB data

# Detect color blobs: returns multiple blobs [x, y, w, h, ...]
blobs = cv_lite.rgb888_find_blobs(image_shape, img_np, threshold, min_area, kernel_size)

# Estimate distance via PnP
distance = cv_lite.rgb888_pnp_distance(
    image_shape, img_np, roi,
    camera_matrix, dist_coeffs, dist_len,
    roi_width_real, roi_height_real
)

# Draw bounding box and distance text
img.draw_rectangle(roi[0], roi[1], roi[2], roi[3], color=(255, 0, 0), thickness=2)
img.draw_string_advanced(roi[0], roi[1] - 30, 32, str(distance), color=(255, 0, 0))

```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, including width and height, e.g. [480,640] |
| img_np | Image data reference |
| roi | ROI region for distance estimation, list type, containing xywh |
| camera_matrix | Camera intrinsic matrix |
| dist_coeffs | Distortion coefficients |
| dist_len | Number of distortion coefficients |
| roi_width_real | Actual ROI width, in cm |
| roi_height_real | Actual ROI height, in cm |

**Return Value**

| Return Value | Description |
| --- | --- |
| distance | Estimated distance, in cm |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_pnp_distance.py`. Open and run it in the K230 CanMV IDE.

### rgb888_pnp_distance_from_corners

**Description**

The `rgb888_pnp_distance_from_corners` method implements automatic rectangular target detection and distance estimation based on RGB888 images. It first performs distortion correction and edge detection on the image, extracts the largest rectangular contour and calculates its four corners, and then combines the actual target dimensions with the camera calibration parameters to solve for the target's three-dimensional distance from the camera using the PnP algorithm. It ultimately returns the straight-line distance between the target and the camera in cm, along with the minimum enclosing rectangle and corner information.

**Syntax**

Ensure that the Sensor is configured to output RGB888 images; otherwise, an error will occur.

```python
import cv_lite

image_shape = [480, 640]  # Height x Width

# -------------------------------
# Camera parameters
# -------------------------------
camera_matrix = [
    789.1207591978101,0.0,308.8211709453399,
    0.0,784.6402477892891,220.80604393744628,
    0.0,0.0,1.0
]
dist_coeffs = [-0.0032975761115662697,-0.009984467065645562,-0.01301691382446514,-0.00805834837844004,-1.063818733754765]
dist_len = len(dist_coeffs)

# -------------------------------
# Actual target dimensions (cm)
# -------------------------------
obj_width_real = 20.1
obj_height_real = 28.9

# Capture an RGB888 image
img = sensor.snapshot()
# Process into ulab.numpy.ndarray format
img_np = img.to_numpy_ref()

# Distance estimation (via contour + PnP); return format [distance,[x,y,w,h],[[x1,y1],[x2,y2],[x3,y3],[x4,y4]]]
res = cv_lite.rgb888_pnp_distance_from_corners(
    image_shape, img_np,
    camera_matrix, dist_coeffs, dist_len,
    obj_width_real, obj_height_real
)
# Distance
distance=res[0]
# Minimum enclosing rectangle xywh
rect=res[1]
# Rectangle corner coordinates
corners=res[2]

# If distance estimation succeeds
if distance > 0:
    img.draw_string_advanced(10, 10, 32, "Dist: %.2fcm" % distance, color=(0, 255, 0))
    img.draw_rectangle(rect[0], rect[1], rect[2], rect[3], color=(255, 0, 0), thickness=2)
    img.draw_cross(corners[0][0],corners[0][1],color=(255,255,255),size=5,thickness=2)
    img.draw_cross(corners[1][0],corners[1][1],color=(255,255,255),size=5,thickness=2)
    img.draw_cross(corners[2][0],corners[2][1],color=(255,255,255),size=5,thickness=2)
    img.draw_cross(corners[3][0],corners[3][1],color=(255,255,255),size=5,thickness=2)
else:
    img.draw_string_advanced(10, 10, 32, "No Rect Found", color=(255, 0, 0))

```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| image_shape | Image shape, list type, including width and height, e.g. [480,640] |
| img_np | Image data reference |
| camera_matrix | Camera intrinsic matrix |
| dist_coeffs | Distortion coefficients |
| dist_len | Number of distortion coefficients |
| roi_width_real | Actual width, in cm |
| roi_height_real | Actual height, in cm |

**Return Value**

| Return Value | Description |
| --- | --- |
| res | res[0] is the estimated distance in cm, res[1] is the minimum enclosing rectangle in xywh, and res[2] is the rectangle corner coordinates |

**Example**

The provided example is located at `/sdcard/examples/23-CV_Lite/rgb888_pnp_distance_from_corners.py`. Open and run it in the K230 CanMV IDE.

### grayscale_find_lines

**Description**

Line detection in grayscale images. Gaussian blur and Canny edge detection are performed first, followed by line segment extraction using the probabilistic Hough transform.

**Syntax**

```python
lines = cv_lite.grayscale_find_lines(image_shape, img_np, canny_thresh1, canny_thresh2,
                                     gaussian_blur_size, rho, theta, hough_thresh,
                                     min_line_length, max_line_gap)
```

**Parameters**

| No. | Parameter Name | Description | Type |
| --- | --- | --- | --- |
| 1 | image_shape | Image resolution `[height, width]` | list[int] |
| 2 | img_np | Grayscale image data | ndarray(uint8) |
| 3 | canny_thresh1 | Canny low threshold | int |
| 4 | canny_thresh2 | Canny high threshold | int |
| 5 | gaussian_blur_size | Gaussian blur kernel size; must be a positive odd number | int |
| 6 | rho | Hough transform distance resolution, in pixels; typically 1.0 | float |
| 7 | theta | Hough transform angular resolution, in radians; typically `math.pi/180` | float |
| 8 | hough_thresh | Hough accumulator threshold; larger values detect fewer, more reliable lines | int |
| 9 | min_line_length | Minimum line segment length; segments shorter than this value are discarded | float |
| 10 | max_line_gap | Maximum allowed gap between two segments on the same line | float |

**Return Value**

| Return Value | Description |
| --- | --- |
| list[int] | Flattened line segment endpoints, with every four values forming one group `[x1, y1, x2, y2]`. Returns an empty list when nothing is detected |

### rgb888_find_lines

**Description**

Line detection in RGB888 images. The image is converted to grayscale internally, and the remaining process is the same as `grayscale_find_lines`.

**Syntax**

```python
lines = cv_lite.rgb888_find_lines(image_shape, img_np, canny_thresh1, canny_thresh2,
                                  gaussian_blur_size, rho, theta, hough_thresh,
                                  min_line_length, max_line_gap)
```

**Parameters**

Exactly the same as `grayscale_find_lines`, except that the second parameter is RGB888 data in HWC layout.

**Return Value**

The same as `grayscale_find_lines`.

### grayscale_find_lines_sobel

**Description**

Sobel version of line detection in grayscale images. It uses the Sobel operator instead of Canny to generate an edge map, followed by the probabilistic Hough transform. Compared with Canny, it requires only one threshold, is easier to tune, and is also faster in scenes with uniform lighting.

**Syntax**

```python
lines = cv_lite.grayscale_find_lines_sobel(image_shape, img_np, sobel_thresh,
                                           gaussian_blur_size, rho, theta,
                                           hough_thresh, min_line_length, max_line_gap)
```

**Parameters**

| No. | Parameter Name | Description | Type |
| --- | --- | --- | --- |
| 1 | image_shape | Image resolution `[height, width]` | list[int] |
| 2 | img_np | Grayscale image data | ndarray(uint8) |
| 3 | sobel_thresh | Binarization threshold for the Sobel edge map | int |
| 4 | gaussian_blur_size | Gaussian blur kernel size; must be a positive odd number | int |
| 5 | rho | Distance resolution, in pixels | float |
| 6 | theta | Angular resolution, in radians | float |
| 7 | hough_thresh | Hough accumulator threshold | int |
| 8 | min_line_length | Minimum line segment length | float |
| 9 | max_line_gap | Maximum allowed gap between two segments on the same line | float |

**Return Value**

The same as `grayscale_find_lines`.

### grayscale_find_lines_raw

**Description**

Raw Hough transform version of line detection in grayscale images. It directly performs a standard Hough transform on the Sobel edge map and uses `x_stride` / `y_stride` to subsample pixels, reducing computational cost. It is suitable for scenarios that require high speed and have clearly defined lines.

**Syntax**

```python
lines = cv_lite.grayscale_find_lines_raw(image_shape, img_np, x_stride, y_stride,
                                         sobel_thresh, rho_step, theta_step, hough_thresh)
```

**Parameters**

| No. | Parameter Name | Description | Type |
| --- | --- | --- | --- |
| 1 | image_shape | Image resolution `[height, width]` | list[int] |
| 2 | img_np | Grayscale image data | ndarray(uint8) |
| 3 | x_stride | Horizontal pixel sampling stride; larger values are faster but less accurate | int |
| 4 | y_stride | Vertical pixel sampling stride | int |
| 5 | sobel_thresh | Binarization threshold for the Sobel edge map | int |
| 6 | rho_step | Distance step, in pixels | float |
| 7 | theta_step | Angular step, in radians | float |
| 8 | hough_thresh | Hough accumulator threshold | int |

**Return Value**

The same as `grayscale_find_lines`.

### grayscale_find_lines_no_hough

**Description**

Line detection without the Hough transform. It performs Canny edge detection first, then extracts contours and fits lines to contours that are sufficiently long. The Hough transform is expensive when there are many edge points. This interface is significantly faster in scenes with sparse edges, but is less robust than the Hough transform for broken lines.

**Syntax**

```python
lines = cv_lite.grayscale_find_lines_no_hough(image_shape, img_np, canny_thresh1,
                                              canny_thresh2, gaussian_blur_size,
                                              min_contour_len)
```

**Parameters**

| No. | Parameter Name | Description | Type |
| --- | --- | --- | --- |
| 1 | image_shape | Image resolution `[height, width]` | list[int] |
| 2 | img_np | Grayscale image data | ndarray(uint8) |
| 3 | canny_thresh1 | Canny low threshold | int |
| 4 | canny_thresh2 | Canny high threshold | int |
| 5 | gaussian_blur_size | Gaussian blur kernel size; must be a positive odd number | int |
| 6 | min_contour_len | Minimum contour length included in line fitting | float |

**Return Value**

The same as `grayscale_find_lines`.

### grayscale_find_corners

**Description**

Corner detection in grayscale images (Shi-Tomasi).

**Syntax**

```python
corners = cv_lite.grayscale_find_corners(image_shape, img_np, max_corners,
                                         quality_level, min_distance)
```

**Parameters**

| No. | Parameter Name | Description | Type |
| --- | --- | --- | --- |
| 1 | image_shape | Image resolution `[height, width]` | list[int] |
| 2 | img_np | Grayscale image data | ndarray(uint8) |
| 3 | max_corners | Maximum number of corners returned | int |
| 4 | quality_level | Lower limit for corner quality, relative to the strongest corner; typically 0.01~0.1 | float |
| 5 | min_distance | Minimum pixel distance between two corners | float |

**Return Value**

| Return Value | Description |
| --- | --- |
| list[int] | Flattened corner coordinates, with every two values forming one group `[x, y]` |

### rgb888_find_corners_fast

**Description**

Accelerated version of corner detection for RGB888 images. Its parameters are the same as [`rgb888_find_corners`](#rgb888_find_corners). It uses a faster implementation internally, with slightly reduced accuracy.

**Syntax**

```python
corners = cv_lite.rgb888_find_corners_fast(image_shape, img_np, max_corners,
                                           quality_level, min_distance)
```

**Parameters**

| No. | Parameter Name | Description | Type |
| --- | --- | --- | --- |
| 1 | image_shape | Image resolution `[height, width]` | list[int] |
| 2 | img_np | RGB888 data in HWC layout | ndarray(uint8) |
| 3 | max_corners | Maximum number of corners returned | int |
| 4 | quality_level | Lower limit for corner quality | float |
| 5 | min_distance | Minimum pixel distance between two corners | float |

**Return Value**

| Return Value | Description |
| --- | --- |
| list[int] | Flattened corner coordinates, with every two values forming one group `[x, y]` |

### rgb888_denoise

**Description**

Denoises RGB888 images using four algorithms.

**Syntax**

```python
out = cv_lite.rgb888_denoise(image_shape, img_np, method, strength)
```

**Parameters**

| No. | Parameter Name | Description | Type |
| --- | --- | --- | --- |
| 1 | image_shape | Image resolution `[height, width]` | list[int] |
| 2 | img_np | RGB888 data in HWC layout | ndarray(uint8) |
| 3 | method | Denoising algorithm; see the table below for available values | int |
| 4 | strength | Denoising strength, corresponding to the filter kernel size; must be a positive odd number | int |

| method | Algorithm | Characteristics |
| --- | --- | --- |
| 0 | Mean blur | Fastest, with average results |
| 1 | Gaussian blur | Softer edges |
| 2 | Median filter | Particularly effective against salt-and-pepper noise |
| 3 | Bilateral filter | Best edge preservation, but slowest |

**Return Value**

| Return Value | Description |
| --- | --- |
| ndarray(uint8) | Denoised RGB888 data |

### rgb888_denoise_fast

**Description**

Accelerated version of `rgb888_denoise`. The meaning of the `method` values is the same. It replaces OpenCV with a custom fixed-point implementation, making it faster with slightly different results.

**Syntax**

```python
out = cv_lite.rgb888_denoise_fast(image_shape, img_np, method, strength)
```

**Parameters**

The same as `rgb888_denoise`.

**Return Value**

| Return Value | Description |
| --- | --- |
| ndarray(uint8) | Denoised RGB888 data |

### rgb888_white_balance_gray_world_adjustable

**Description**

Gray-world white balance with adjustable intensity. Unlike the full correction performed by `rgb888_white_balance_gray_world_fast`, this interface uses `alpha` to control the correction strength, making it easier to balance between a "color cast" and "overcorrection".

**Syntax**

```python
out = cv_lite.rgb888_white_balance_gray_world_adjustable(image_shape, img_np, alpha)
```

**Parameters**

| No. | Parameter Name | Description | Type |
| --- | --- | --- | --- |
| 1 | image_shape | Image resolution `[height, width]` | list[int] |
| 2 | img_np | RGB888 data in HWC layout | ndarray(uint8) |
| 3 | alpha | Correction strength; 0 means no correction, and 1 means full correction according to the gray-world assumption | float [0~1] |

**Return Value**

| Return Value | Description |
| --- | --- |
| ndarray(uint8) | White-balanced RGB888 data |

### rgb888_perspective_transform

**Description**

Perspective transform. Corrects a quadrilateral region in an image into a rectangular output. It is commonly used to straighten documents, license plates, and signs captured at an angle.

**Syntax**

```python
out = cv_lite.rgb888_perspective_transform(image_shape, img_np, roi, dst_pts,
                                           out_width, out_height)
```

**Parameters**

| No. | Parameter Name | Description | Type |
| --- | --- | --- | --- |
| 1 | image_shape | Image resolution `[height, width]` | list[int] |
| 2 | img_np | RGB888 data in HWC layout | ndarray(uint8) |
| 3 | roi | Region of interest `[x, y, width, height]` | list[int] |
| 4 | dst_pts | Four vertices of the source quadrilateral `[x1, y1, x2, y2, x3, y3, x4, y4]` | list[int] |
| 5 | out_width | Output image width; must be positive | int |
| 6 | out_height | Output image height; must be positive | int |

**Return Value**

| Return Value | Description |
| --- | --- |
| ndarray(uint8) | Corrected result with shape `[1, out_height, out_width, 3]` |

```{admonition} Note
:class: warning
`ValueError: output shape must be positive` is raised when `out_width` or `out_height` is not positive; `OverflowError: output image too large` is raised when the output dimensions are too large.
```

### save_image

**Description**

Saves RGB888 data to an image file. The format is determined by the file extension, such as `.jpg` or `.png`.

**Syntax**

```python
cv_lite.save_image("/sdcard/out.jpg", image_shape, img_np)
```

**Parameters**

| No. | Parameter Name | Description | Type |
| --- | --- | --- | --- |
| 1 | save_path | Save path | str |
| 2 | image_shape | Image resolution `[height, width]` | list[int] |
| 3 | img_np | RGB888 data in HWC layout | ndarray(uint8) |

**Return Value**

None.

### load_image

**Description**

Reads an image from a file and returns a `ulab.numpy.ndarray`, which can be passed directly to other `cv_lite` interfaces or AI preprocessing.

**Syntax**

```python
img_np = cv_lite.load_image("/sdcard/test.jpg")
```

**Parameters**

| No. | Parameter Name | Description | Type |
| --- | --- | --- | --- |
| 1 | file_path | Image file path | str |

**Return Value**

| Return Value | Description |
| --- | --- |
| ndarray(uint8) | Image data with shape `[1, height, width, channel]`. The return value is an independent copy, not associated with the file |

## Performance Comparison

With the same input resolution, the processing efficiency of some of the above methods was compared with the OpenMV method. OpenMV processes RGB565 color images, while cv_lite processes RGB888 color images. The frame rate comparison results are shown in the table below. The frame rates listed below were compared only when processing fixed scenes. The actual frame rate is affected by factors such as scene complexity, including the number of circles. Please use the results from testing with your specific scene as the basis.

| Task | Input Resolution | cv_lite Processing Frame Rate (fps) | OpenMV Processing Frame Rate (fps) |
| --- | --- | --- | --- |
| Grayscale Image find_blobs | 480x640 | 90 | 57 |
| Color Image find_blobs | 480x640 | 80 | 44 |
| Grayscale Image find_circles | 480x640 | 24 | 1.2 |
| Color Image find_circles | 480x640 | 24 | 1.2 |
| Grayscale Image find_rectangles | 480x640 | 40 | 8 |
| Color Image find_rectangles | 480x640 | 38 | 4.6 |
| Grayscale Image find_edges | 480x640 | 57 | 11 |
| Color Image find_edges | 480x640 | 53 | Grayscale Images Only Supported |
| Grayscale Image Binarization | 480x640 | 90 | 90 |
| Color Image Binarization | 480x640 | 90 | 40 |
| Color Image Mean Filter | 480x640 | 26 | 19 |
| Color Image Gaussian Filter | 480x640 | 12 | 4 |

In addition to the optimizations above, cv_lite also provides software-based interfaces for morphological operations on RGB888 images, white balance, exposure adjustment, and RGB888 image histogram statistics:

| Task | Input Resolution | cv_lite Processing Frame Rate (fps) |
| --- | --- | --- |
| Erosion | 480x640 | 90 |
| Dilation | 480x640 | 32 |
| Opening | 480x640 | 31 |
| Closing | 480x640 | 32 |
| Morphological Gradient | 480x640 | 12 |
| Top-Hat Transform | 480x640 | 12 |
| Black-Hat Transform | 480x640 | 12 |
| Gray World White Balance | 480x640 | 47 |
| White Patch White Balance | 480x640 | 22 |
| Exposure Adjustment | 480x640 | 65 |
| RGB888 Image Histogram Statistics | 480x640 | 77 |

```{admonition} Note
The above methods complement OpenMV and optimize some common image processing tasks as much as possible. However, these modules cannot replace OpenMV's image module. You can combine the two modules according to your own tasks.
```
