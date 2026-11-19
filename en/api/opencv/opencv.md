# Computer Vision (cv2) API Reference

## Overview

The `cv2` module provides MicroPython bindings for the OpenCV computer vision library, supporting classic computer vision functions such as image I/O, filtering, morphology, thresholding, color space conversion, geometric transformations, drawing, contour analysis, template matching, Hough transforms, histograms, corner detection, and image segmentation.

Image data is represented using `ulab.numpy`'s `ndarray` and can be converted to and from `image.Image` objects via the `image.Image.to_numpy_ref()` method.

```python
import cv2
from ulab import numpy as np
```

## API Index

### imgcodecs — Image I/O (4)

| Function | Description |
| --- | --- |
| `imread` | Read an image from a file |
| `imwrite` | Save an image to a file |
| `imdecode` | Decode an image from a memory buffer |
| `imencode` | Encode an image into a memory buffer |

### core — Core Operations (23)

| Function | Description |
| --- | --- |
| `add` | Element-wise addition |
| `subtract` | Element-wise subtraction |
| `multiply` | Element-wise multiplication |
| `divide` | Element-wise division |
| `addWeighted` | Weighted blend of two images: `alpha·src1 + beta·src2 + gamma` |
| `absdiff` | Element-wise absolute difference between two images |
| `bitwise_and` | Bitwise AND operation |
| `bitwise_or` | Bitwise OR operation |
| `bitwise_xor` | Bitwise XOR operation |
| `bitwise_not` | Bitwise NOT operation |
| `split` | Split a multichannel image into a list of single-channel images |
| `merge` | Merge a list of single-channel images into a multichannel image |
| `mean` | Calculate the mean of each channel |
| `normalize` | Normalize the value range of an image |
| `compare` | Compare two images element-wise and return a binary mask |
| `inRange` | Filter by color range and return a binary mask |
| `convertScaleAbs` | Scale, take the absolute value, and convert to 8-bit |
| `minMaxLoc` | Find the minimum/maximum values and their positions |
| `LUT` | Apply a lookup table transformation |
| `countNonZero` | Count the number of nonzero pixels |
| `flip` | Flip an image (vertical/horizontal/diagonal) |
| `rotate` | Rotate an image (90°/180°/270°) |
| `transpose` | Transpose a matrix |

### imgproc — Image Processing (65)

**Image Filtering**

| Function | Description |
| --- | --- |
| `Canny` | Canny edge detection |
| `GaussianBlur` | Gaussian blur |
| `blur` | Mean blur (box filter) |
| `medianBlur` | Median blur |
| `bilateralFilter` | Bilateral filtering (edge-preserving denoising) |
| `boxFilter` | Box filter |
| `filter2D` | Filtering with a custom convolution kernel |
| `Sobel` | Sobel edge detection (first derivative) |
| `Scharr` | Scharr edge detection (higher precision than Sobel) |
| `Laplacian` | Laplacian edge detection (second derivative) |

**Morphology**

| Function | Description |
| --- | --- |
| `erode` | Erosion operation |
| `dilate` | Dilation operation |
| `morphologyEx` | Advanced morphology operations (opening/closing/gradient/top-hat/black-hat) |
| `getStructuringElement` | Get a structuring element (rectangle/cross/ellipse) |

**Thresholding**

| Function | Description |
| --- | --- |
| `threshold` | Global thresholding (supports OTSU / Triangle) |
| `adaptiveThreshold` | Adaptive thresholding (mean/Gaussian) |

**Color Conversion**

| Function | Description |
| --- | --- |
| `cvtColor` | Color space conversion (BGR↔GRAY/HSV/LAB/YUV and 23 others) |

**Geometric Transformations**

| Function | Description |
| --- | --- |
| `resize` | Resize an image |
| `warpAffine` | Apply an affine transformation |
| `warpPerspective` | Apply a perspective transformation |
| `getRotationMatrix2D` | Get a 2D rotation matrix |
| `getAffineTransform` ⚠ | Calculate an affine transformation matrix from three pairs of points |
| `getPerspectiveTransform` ⚠ | Calculate a perspective transformation matrix from four pairs of points |
| `remap` | Remap pixels |

**Pyramids**

| Function | Description |
| --- | --- |
| `pyrDown` | Gaussian pyramid downsampling (dimensions halved) |
| `pyrUp` | Gaussian pyramid upsampling (dimensions doubled) |

**Drawing**

| Function | Description |
| --- | --- |
| `line` | Draw a straight line |
| `rectangle` | Draw a rectangle |
| `circle` | Draw a circle |
| `ellipse` | Draw an ellipse/arc |
| `putText` | Draw text (supports 8 Hershey fonts) |
| `arrowedLine` | Draw a line with an arrow |
| `drawMarker` | Draw a marker (cross/star/diamond and 5 others) |
| `fillPoly` | Fill a polygon |
| `polylines` | Draw the border of a polygon |
| `getTextSize` | Get the dimensions and baseline of rendered text |

**Contours**

| Function | Description |
| --- | --- |
| `findContours` | Find contours in a binary image |
| `drawContours` | Draw contours |
| `contourArea` | Calculate the area of a contour |
| `arcLength` | Calculate the perimeter of a contour |
| `boundingRect` | Calculate the axis-aligned bounding rectangle |
| `approxPolyDP` | Polygon approximation |
| `convexHull` | Calculate the convex hull (can return point coordinates or indices) |
| `minAreaRect` | Minimum-area rotated bounding rectangle |
| `minEnclosingCircle` | Minimum enclosing circle |
| `fitEllipse` | Fit an ellipse (requires ≥5 points) |
| `fitLine` | Fit a line |
| `pointPolygonTest` | Test the positional relationship between a point and a contour |
| `convexityDefects` | Calculate convex hull defects |
| `matchShapes` | Shape matching (based on Hu moments) |
| `isContourConvex` | Determine whether a contour is convex |

**Template Matching & Moments**

| Function | Description |
| --- | --- |
| `matchTemplate` | Template matching (6 matching methods) |
| `moments` | Calculate image moments (spatial/central/normalized moments) |

**Hough Transform**

| Function | Description |
| --- | --- |
| `HoughLines` | Standard Hough line detection |
| `HoughLinesP` | Probabilistic Hough line detection (returns segment endpoints) |
| `HoughCircles` | Hough circle detection (gradient method) |

**Histograms**

| Function | Description |
| --- | --- |
| `calcHist` | Calculate an image histogram |
| `calcBackProject` | Histogram back-projection |
| `compareHist` | Compare histograms (6 comparison methods) |
| `equalizeHist` | Histogram equalization |

**Corner Detection**

| Function | Description |
| --- | --- |
| `cornerHarris` | Harris corner detection |
| `goodFeaturesToTrack` | Shi-Tomasi corner detection |
| `cornerSubPix` ⚠ | Subpixel corner localization |

**Segmentation**

| Function | Description |
| --- | --- |
| `watershed` | Watershed segmentation |
| `distanceTransform` | Distance transform |
| `floodFill` | Flood fill |
| `grabCut` ⚠ | GrabCut foreground segmentation |
| `connectedComponents` | Connected component labeling |

### highgui — Interaction (2)

| Function | Description |
| --- | --- |
| `waitKey` | Wait for a key press (supports a timeout) |
| `waitKeyEx` | Enhanced waitKey |

> **94 functions in total**. ⚠ indicates a platform limitation: `getAffineTransform` / `getPerspectiveTransform` / `grabCut` may overflow with the default 128KB thread stack; this ported version of OpenCV has an incompatible `InputOutputArray` wrapper path for `cornerSubPix`.

## API Reference

### imgcodecs — Image Reading and Writing

#### imread

**Description**

Reads an image from a file.

**Syntax**

```python
img = cv2.imread(filename, flags=cv2.IMREAD_COLOR)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `filename` | Type: `str`; image file path; supports BMP, PNG, JPEG, and other formats |
| `flags` | Type: `int`; read mode (see the constants table); defaults to `IMREAD_COLOR` |

**Return Value**

`ndarray`; returns `None` if reading fails.

**Example**

```python
img = cv2.imread("/sdcard/photo.jpg")
gray = cv2.imread("/sdcard/photo.jpg", cv2.IMREAD_GRAYSCALE)
```

#### imwrite

**Description**

Saves an image to a file.

**Syntax**

```python
success = cv2.imwrite(filename, img)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `filename` | Type: `str`; save path; the extension determines the format (e.g., `.png`, `.jpg`) |
| `img` | Type: `ndarray`; image array |

**Return Value**

`bool`; returns `True` on success.

**Example**

```python
img = np.zeros((240, 320, 3), dtype=np.uint8)
cv2.imwrite("/sdcard/output.png", img)
```

#### imdecode

**Description**

Decodes an image from a memory buffer.

**Syntax**

```python
img = cv2.imdecode(buf, flags=cv2.IMREAD_COLOR)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `buf` | Type: `bytes`; byte buffer containing the image data |
| `flags` | Type: `int`; decoding mode; same as `imread` |

**Return Value**

`ndarray`; returns `None` if decoding fails.

#### imencode

**Description**

Encodes an image into a memory buffer.

**Syntax**

```python
success, buf = cv2.imencode(ext, img, params=None)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `ext` | Type: `str`; image format extension, such as `".jpg"`, `".png"` |
| `img` | Type: `ndarray`; image to encode |
| `params` | Type: `list`; optional list of encoding parameters `[param_id, val, ...]`; for example, `[1, 50]` indicates a JPEG quality of 50 |

**Return Value**

A `(bool, bytes)` tuple. `success` indicates whether encoding succeeded, and `buf` contains the encoded byte data.

**Example**

```python
success, buf = cv2.imencode(".jpg", img, [1, 50])  # JPEG quality=50
decoded = cv2.imdecode(buf, cv2.IMREAD_COLOR)
```

#### Image Reading and Writing Constants

| Constant | Value | Description |
| --- | --- | --- |
| `IMREAD_UNCHANGED` | -1 | Preserves the original format |
| `IMREAD_GRAYSCALE` | 0 | Converts to grayscale |
| `IMREAD_COLOR` | 1 | Converts to BGR color |
| `IMREAD_ANYDEPTH` | 2 | Preserves the original bit depth |
| `IMREAD_ANYCOLOR` | 4 | Preserves the original number of channels |
| `IMREAD_IGNORE_ORIENTATION` | 128 | Ignores EXIF orientation tags |

### core — Core Operations

#### Arithmetic Operations

##### add

**Description**

Element-wise addition of two images or an image and a scalar.

**Syntax**

```python
dst = cv2.add(src1, src2, dst=None, mask=None, dtype=-1)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `src1` | Type: `ndarray`; first input image |
| `src2` | Type: `ndarray`; second input image (or scalar `ndarray`) |
| `dst` | Type: `ndarray`; optional, output image |
| `mask` | Type: `ndarray`; optional, 8-bit single-channel mask |
| `dtype` | Type: `int`; optional, output depth (-1 means the same as src1) |

**Return Value**

`ndarray`.

##### subtract

**Description**

Element-wise subtraction.

The parameters are the same as `add`.

**Syntax**

```python
dst = cv2.subtract(src1, src2, dst=None, mask=None, dtype=-1)
```

##### multiply

**Description**

Element-wise multiplication.

**Syntax**

```python
dst = cv2.multiply(src1, src2, dst=None, scale=None, dtype=-1)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `scale` | Type: `float`; optional, scaling factor, default 1.0 |

##### divide

**Description**

Element-wise division.

**Syntax**

```python
dst = cv2.divide(src1, src2, dst=None, scale=None, dtype=-1)
```

##### addWeighted

**Description**

Weighted blend of two images.

Calculation formula: `dst = alpha * src1 + beta * src2 + gamma`

**Syntax**

```python
dst = cv2.addWeighted(src1, alpha, src2, beta, gamma, dst=None, dtype=-1)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `src1` | Type: `ndarray`; first input |
| `alpha` | Type: `float`; weight of the first input |
| `src2` | Type: `ndarray`; second input |
| `beta` | Type: `float`; weight of the second input |
| `gamma` | Type: `float`; scalar added to each sum |

```python
result = cv2.addWeighted(img1, 0.7, img2, 0.3, 0)
```

##### absdiff

**Description**

Calculates the element-wise absolute difference between two images.

**Syntax**

```python
dst = cv2.absdiff(src1, src2, dst=None)
```

#### Bitwise Operations

##### bitwise_and

**Syntax**

```python
dst = cv2.bitwise_and(src1, src2, dst=None, mask=None)
```

##### bitwise_or

**Syntax**

```python
dst = cv2.bitwise_or(src1, src2, dst=None, mask=None)
```

##### bitwise_xor

**Syntax**

```python
dst = cv2.bitwise_xor(src1, src2, dst=None, mask=None)
```

##### bitwise_not

**Syntax**

```python
dst = cv2.bitwise_not(src, dst=None, mask=None)
```

#### Channel Operations

##### split

**Description**

Splits a multi-channel image into a list of single-channel images.

**Syntax**

```python
channels = cv2.split(m)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `m` | Type: `ndarray`; multi-channel input image |

**Return Value**

`list[ndarray]`, with each element representing one channel.

```python
b, g, r = cv2.split(img)  # Split into B, G, and R channels
```

##### merge

**Description**

Merges a list of single-channel images into a multi-channel image.

**Syntax**

```python
merged = cv2.merge(mv)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `mv` | Type: `list[ndarray]`; list of single-channel ndarrays |

**Return Value**

`ndarray`, the merged multi-channel image.

```python
merged = cv2.merge([b_channel, g_channel, r_channel])
```

#### Statistics and Normalization

##### mean

**Description**

Calculates the mean value of an image.

**Syntax**

```python
mean_vals = cv2.mean(src, mask=None)
```

**Return Value**

`list[float]`, the mean value of each channel.

##### normalize

**Description**

Normalizes the value range of an image.

**Syntax**

```python
dst = cv2.normalize(src, dst=None, alpha=None, beta=None, norm_type=cv2.NORM_L2, dtype=-1, mask=None)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `alpha` | Type: `float`; the minimum value when performing range normalization, or the target value when performing norm normalization |
| `beta` | Type: `float`; the maximum value when performing range normalization (effective with `NORM_MINMAX`) |
| `norm_type` | Type: `int`; normalization type (see the constants table) |

```python
normed = cv2.normalize(src, alpha=0, beta=255, norm_type=cv2.NORM_MINMAX)
```

##### compare

**Description**

Compares two images element by element.

**Syntax**

```python
dst = cv2.compare(src1, src2, cmpop)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `cmpop` | Type: `int`; comparison operation type (see the constants table) |

**Return Value**

`ndarray` (dtype=`uint8`), with 255 for matching positions and 0 for non-matching positions.

```python
mask = cv2.compare(img, threshold_val, cv2.CMP_GT)
```

#### Other core Functions

##### inRange

**Description**

Color range filtering.

**Syntax**

```python
dst = cv2.inRange(src, lowerb, upperb, dst=None)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `lowerb` | Type: `ndarray`; lower bound value (consistent with the number of channels in src) |
| `upperb` | Type: `ndarray`; upper bound value |

```python
hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
lo = np.array([0, 50, 50], dtype=np.uint8)
hi = np.array([10, 255, 255], dtype=np.uint8)
mask = cv2.inRange(hsv, lo, hi)
```

##### convertScaleAbs

**Description**

Scale, take the absolute value, and convert to 8-bit.

`dst = saturate_cast<uchar>(|alpha * src + beta|)`

**Syntax**

```python
dst = cv2.convertScaleAbs(src, dst=None, alpha=None, beta=None)
```

##### minMaxLoc

**Description**

Find the minimum value, maximum value, and their locations.

**Syntax**

```python
minVal, maxVal, minLoc, maxLoc = cv2.minMaxLoc(src, mask=None)
```

**Return Value**

`(float, float, (int,int), (int,int))`

##### LUT

**Description**

Look-up table mapping transformation.

**Syntax**

```python
dst = cv2.LUT(src, lut, dst=None)
```

##### countNonZero

**Description**

Count the number of nonzero pixels.

**Syntax**

```python
count = cv2.countNonZero(src)
```

##### flip

**Description**

Image flipping.

| `flipCode` | Effect |
| --- | --- |
| 0 | Flip vertically |
| 1 | Flip horizontally |
| -1 | Flip diagonally |

**Syntax**

```python
dst = cv2.flip(src, flipCode, dst=None)
```

##### rotate

**Description**

Image rotation.

For `rotateCode` values, see the rotation constants table.

**Syntax**

```python
dst = cv2.rotate(src, rotateCode, dst=None)
```

##### transpose

**Description**

Matrix transposition.

**Syntax**

```python
dst = cv2.transpose(src, dst=None)
```

#### core Constants

| Constant | Value | Description |
| --- | --- | --- |
| `ROTATE_90_CLOCKWISE` | 0 | Rotate 90° clockwise |
| `ROTATE_180` | 1 | Rotate 180° |
| `ROTATE_90_COUNTERCLOCKWISE` | 2 | Rotate 90° counterclockwise |
| `CMP_EQ` | 0 | Equal to |
| `CMP_GT` | 1 | Greater than |
| `CMP_GE` | 2 | Greater than or equal to |
| `CMP_LT` | 3 | Less than |
| `CMP_LE` | 4 | Less than or equal to |
| `CMP_NE` | 5 | Not equal to |
| `NORM_INF` | 1 | Infinity norm |
| `NORM_L1` | 2 | L1 norm |
| `NORM_L2` | 4 | L2 norm |
| `NORM_MINMAX` | 32 | Range normalization |

### imgproc — Image Processing

#### Image Filtering

##### Canny

**Description**

Canny edge detection.

**Syntax**

```python
edges = cv2.Canny(image, threshold1, threshold2, edges=None, apertureSize=3, L2gradient=False)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `image` | Type: `ndarray`; input (single-channel grayscale image) |
| `threshold1` | Type: `float`; low threshold |
| `threshold2` | Type: `float`; high threshold |
| `apertureSize` | Type: `int`; Sobel kernel size, default 3 |
| `L2gradient` | Type: `bool`; whether to use the L2 norm |

```python
gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
edges = cv2.Canny(gray, 80, 200)
```

##### GaussianBlur

**Description**

Gaussian blur.

**Syntax**

```python
dst = cv2.GaussianBlur(src, ksize, sigmaX, dst=None, sigmaY=None, borderType=cv2.BORDER_DEFAULT)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `ksize` | Type: `tuple(int,int)`; kernel size, e.g., `(5, 5)`; must be odd |
| `sigmaX` | Type: `float`; standard deviation in the X direction |

##### blur

**Description**

Mean blur (box filter).

**Syntax**

```python
dst = cv2.blur(src, ksize, dst=None, anchor=None, borderType=cv2.BORDER_DEFAULT)
```

##### medianBlur

**Description**

Median blur.

`ksize` must be odd, e.g., 5.

**Syntax**

```python
dst = cv2.medianBlur(src, ksize, dst=None)
```

##### bilateralFilter

**Description**

Bilateral filtering (edge-preserving denoising).

**Syntax**

```python
dst = cv2.bilateralFilter(src, d, sigmaColor, sigmaSpace, dst=None, borderType=cv2.BORDER_DEFAULT)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `d` | Type: `int`; diameter of the pixel neighborhood |
| `sigmaColor` | Type: `float`; standard deviation in color space |
| `sigmaSpace` | Type: `float`; standard deviation in coordinate space |

##### boxFilter

**Description**

Box filter.

**Syntax**

```python
dst = cv2.boxFilter(src, ddepth, ksize, dst=None, anchor=None, normalize=True, borderType=cv2.BORDER_DEFAULT)
```

##### filter2D

**Description**

Custom convolution kernel filtering.

**Syntax**

```python
dst = cv2.filter2D(src, ddepth, kernel, dst=None, anchor=None, delta=None, borderType=cv2.BORDER_DEFAULT)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `ddepth` | Type: `int`; output depth (-1 indicates the same as the input) |
| `kernel` | Type: `ndarray`; convolution kernel |
| `delta` | Type: `float`; optional offset added to each pixel |

```python
kernel = np.ones((3, 3), dtype=np.float) / 9.0
result = cv2.filter2D(img, -1, kernel)
```

##### Sobel

**Description**

Sobel edge detection.

**Syntax**

```python
dst = cv2.Sobel(src, ddepth, dx, dy, dst=None, ksize=3, scale=None, delta=None, borderType=cv2.BORDER_DEFAULT)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `dx` | Type: `int`; derivative order in the X direction |
| `dy` | Type: `int`; derivative order in the Y direction |
| `ksize` | Type: `int`; kernel size (1/3/5/7) |

```python
grad_x = cv2.Sobel(gray, cv2.CV_8U, 1, 0, ksize=3)
grad_y = cv2.Sobel(gray, cv2.CV_8U, 0, 1, ksize=3)
```

##### Scharr

**Description**

Scharr edge detection (higher precision than Sobel).

**Syntax**

```python
dst = cv2.Scharr(src, ddepth, dx, dy, dst=None, scale=None, delta=None, borderType=cv2.BORDER_DEFAULT)
```

##### Laplacian

**Description**

Laplacian edge detection.

**Syntax**

```python
dst = cv2.Laplacian(src, ddepth, dst=None, ksize=1, scale=None, delta=None, borderType=cv2.BORDER_DEFAULT)
```

#### Morphological Operations

##### erode

**Description**

Eroding operation.

**Syntax**

```python
dst = cv2.erode(src, kernel, dst=None, anchor=None, iterations=1, borderType=cv2.BORDER_CONSTANT)
```

##### dilate

**Description**

Dilation operation.

**Syntax**

```python
dst = cv2.dilate(src, kernel, dst=None, anchor=None, iterations=1, borderType=cv2.BORDER_CONSTANT)
```

##### morphologyEx

**Description**

Advanced morphological operation.

For the possible values of `op`, see the table of morphological constants.

```python
kernel = np.ones((3, 3), dtype=np.uint8)
opened = cv2.morphologyEx(binary, cv2.MORPH_OPEN, kernel)
```

**Syntax**

```python
dst = cv2.morphologyEx(src, op, kernel, dst=None, anchor=None, iterations=1, borderType=cv2.BORDER_CONSTANT)
```

##### getStructuringElement

**Description**

Gets a structuring element.

**Syntax**

```python
kernel = cv2.getStructuringElement(shape, ksize, anchor=None)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `shape` | Type: `int`; shape (`MORPH_RECT`/`MORPH_CROSS`/`MORPH_ELLIPSE`) |
| `ksize` | Type: `tuple`; size, such as `(5, 5)` |

#### Threshold Processing

##### threshold

**Description**

Global threshold segmentation.

**Syntax**

```python
retval, dst = cv2.threshold(src, thresh, maxval, type, dst=None)
```

**Return Value**

`(float, ndarray)` — The actual threshold used and the output image.

```python
ret, binary = cv2.threshold(gray, 127, 255, cv2.THRESH_BINARY)
ret, otsu   = cv2.threshold(gray, 0, 255, cv2.THRESH_OTSU)
```

##### adaptiveThreshold

**Description**

Adaptive threshold segmentation.

**Syntax**

```python
dst = cv2.adaptiveThreshold(src, maxValue, adaptiveMethod, thresholdType, blockSize, C, dst=None)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `adaptiveMethod` | Type: `int`; `ADAPTIVE_THRESH_MEAN_C` or `ADAPTIVE_THRESH_GAUSSIAN_C` |
| `blockSize` | Type: `int`; neighborhood size (odd number) |
| `C` | Type: `float`; constant subtracted from the mean/weighted mean |

```python
result = cv2.adaptiveThreshold(gray, 255, cv2.ADAPTIVE_THRESH_GAUSSIAN_C,
                                cv2.THRESH_BINARY, 11, 2)
```

#### Color Space Conversion

##### cvtColor

**Description**

Color space conversion.

**Syntax**

```python
dst = cv2.cvtColor(src, code, dst=None, dstCn=0)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `code` | Type: `int`; conversion code (see the Color Conversion Constants table) |
| `dstCn` | Type: `int`; target number of channels (0 means automatic) |

```python
gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
hsv  = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
rgb  = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
lab  = cv2.cvtColor(img, cv2.COLOR_BGR2LAB)
```

#### Geometric Transformations

##### resize

**Description**

Image resizing.

**Syntax**

```python
dst = cv2.resize(src, dsize, dst=None, fx=None, fy=None, interpolation=cv2.INTER_LINEAR)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `dsize` | Type: `tuple(int,int)`; target size `(w, h)` |
| `fx` | Type: `float`; optional, X-axis scaling factor |
| `fy` | Type: `float`; optional, Y-axis scaling factor |

```python
small = cv2.resize(img, (160, 120))
```

##### warpAffine

**Description**

Affine transformation.

`M` is a 2x3 transformation matrix.

**Syntax**

```python
dst = cv2.warpAffine(src, M, dsize, dst=None, flags=cv2.INTER_LINEAR,
                     borderMode=cv2.BORDER_CONSTANT, borderValue=None)
```

##### warpPerspective

**Description**

Perspective transformation.

`M` is a 3x3 transformation matrix.

> **Note**: `getPerspectiveTransform` / `getAffineTransform` internally use matrix-solving routines that consume a significant amount of stack space and may trigger a stack overflow with the default 128KB thread stack. It is recommended to call them from the main REPL thread or increase the thread stack size.

**Syntax**

```python
dst = cv2.warpPerspective(src, M, dsize, dst=None, flags=cv2.INTER_LINEAR,
                          borderMode=cv2.BORDER_CONSTANT, borderValue=None)
```

##### getRotationMatrix2D

**Description**

Obtains a 2D rotation matrix.

**Syntax**

```python
M = cv2.getRotationMatrix2D(center, angle, scale)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `center` | Type: `tuple(int,int)`; rotation center |
| `angle` | Type: `float`; rotation angle (in degrees, positive values indicate counterclockwise rotation) |
| `scale` | Type: `float`; scaling factor |

```python
M = cv2.getRotationMatrix2D((160, 120), 45, 1.0)
rotated = cv2.warpAffine(img, M, (320, 240))
```

##### getAffineTransform ⚠

**Description**

Calculates a 2x3 affine transformation matrix from three pairs of points.

**Syntax**

```python
M = cv2.getAffineTransform(src, dst)
```

**Parameters**

`src` and `dst` are 3x2 point-set matrices.

##### getPerspectiveTransform ⚠

**Description**

Calculates a 3x3 perspective transformation matrix from four pairs of points.

**Syntax**

```python
M = cv2.getPerspectiveTransform(src, dst, solveMethod=cv2.DECOMP_LU)
```

**Parameters**

`src` and `dst` are 4x2 point-set matrices.

##### remap

**Description**

Pixel remapping.

**Syntax**

```python
dst = cv2.remap(src, map1, map2, interpolation, dst=None,
                borderMode=cv2.BORDER_CONSTANT, borderValue=None)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `map1` | Type: `ndarray`; X-coordinate mapping table |
| `map2` | Type: `ndarray`; Y-coordinate mapping table |
| `interpolation` | Type: `int`; interpolation method (see the interpolation constants table) |

#### Image Pyramid

##### pyrDown

**Description**

Gaussian pyramid downsampling.

The image dimensions are halved.

**Syntax**

```python
dst = cv2.pyrDown(src, dst=None, dstsize=None, borderType=cv2.BORDER_DEFAULT)
```

##### pyrUp

**Description**

Gaussian pyramid upsampling.

The image dimensions are doubled.

**Syntax**

```python
dst = cv2.pyrUp(src, dst=None, dstsize=None, borderType=cv2.BORDER_DEFAULT)
```

#### Drawing Functions

All drawing functions directly modify the input image and return it, supporting chained calls.

##### line

**Description**

Draws a straight line.

**Syntax**

```python
img = cv2.line(img, pt1, pt2, color, thickness=1, lineType=cv2.LINE_8, shift=0)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `pt1` | Type: `tuple(int,int)`；starting point |
| `pt2` | Type: `tuple(int,int)`；ending point |
| `color` | Type: `tuple`；color, BGR tuple such as `(0, 255, 0)` |

##### rectangle

**Description**

Draws a rectangle.

When `thickness=-1`, the rectangle is filled.

```python
cv2.rectangle(img, (10, 10), (80, 60), (0, 0, 255), -1)  # Fill a red rectangle
```

**Syntax**

```python
img = cv2.rectangle(img, pt1, pt2, color, thickness=1, lineType=cv2.LINE_8, shift=0)
```

##### circle

**Description**

Draws a circle.

**Syntax**

```python
img = cv2.circle(img, center, radius, color, thickness=1, lineType=cv2.LINE_8, shift=0)
```

##### ellipse

**Description**

Draws an ellipse/arc.

**Syntax**

```python
img = cv2.ellipse(img, center, axes, angle, startAngle, endAngle, color,
                  thickness=1, lineType=cv2.LINE_8, shift=0)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `center` | Type: `tuple`；center of the ellipse |
| `axes` | Type: `tuple`；semi-axis lengths `(a, b)` |
| `angle` | Type: `float`；rotation angle |
| `startAngle` | Type: `float`；start angle |
| `endAngle` | Type: `float`；end angle |

##### putText

**Description**

Draws text.

**Syntax**

```python
img = cv2.putText(img, text, org, fontFace, fontScale, color,
                  thickness=1, lineType=cv2.LINE_8, bottomLeftOrigin=False)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `text` | Type: `str`；text content |
| `org` | Type: `tuple`；bottom-left position of the text |
| `fontFace` | Type: `int`；font (see the font constants table) |
| `fontScale` | Type: `float`；font scaling factor |

##### arrowedLine

**Description**

Draws a line segment with an arrow.

**Syntax**

```python
img = cv2.arrowedLine(img, pt1, pt2, color, thickness=1, line_type=cv2.LINE_8, shift=0, tipLength=None)
```

##### drawMarker

**Description**

Draws a marker point.

See the marker constants table for `markerType`.

**Syntax**

```python
img = cv2.drawMarker(img, position, color, markerType=cv2.MARKER_CROSS,
                     markerSize=20, thickness=1, line_type=cv2.LINE_8)
```

##### fillPoly

**Description**

Fills a polygon.

`pts` is a list of contour points, where each contour is an Nx2 ndarray.

```python
tri = np.array([[20, 20], [80, 20], [50, 80]], dtype=np.float)
cv2.fillPoly(img, [tri], (0, 255, 0))
```

**Syntax**

```python
img = cv2.fillPoly(img, pts, color, lineType=cv2.LINE_8, shift=0, offset=None)
```

##### polylines

**Description**

Draws a polygon outline.

**Syntax**

```python
img = cv2.polylines(img, pts, isClosed, color, thickness=1, lineType=cv2.LINE_8, shift=0)
```

##### getTextSize

**Description**

Gets the rendered dimensions of text.

**Syntax**

```python
size, baseline = cv2.getTextSize(text, fontFace, fontScale, thickness)
```

**Return Value**

`((width, height), baseline)`

#### Contour Analysis

##### findContours

**Description**

Finds contours in a binary image.

**Syntax**

```python
contours, hierarchy = cv2.findContours(image, mode, method, contours=None, hierarchy=None, offset=None)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `mode` | Type: `int`; contour retrieval mode (`RETR_EXTERNAL`/`RETR_LIST`/`RETR_CCOMP`/`RETR_TREE`) |
| `method` | Type: `int`; contour approximation method (`CHAIN_APPROX_SIMPLE`/`CHAIN_APPROX_NONE`, etc.) |

**Return Value**

`(list[ndarray], ndarray)` — List of contours and hierarchy.

##### drawContours

**Description**

Draws contours.

When `contourIdx=-1`, all contours are drawn.

**Syntax**

```python
img = cv2.drawContours(image, contours, contourIdx, color, thickness=1,
                       lineType=cv2.LINE_8, hierarchy=None, maxLevel=INT_MAX, offset=None)
```

##### contourArea

**Description**

Calculates the contour area.

**Syntax**

```python
area = cv2.contourArea(contour, oriented=False)
```

##### arcLength

**Description**

Calculates the contour perimeter.

**Syntax**

```python
perimeter = cv2.arcLength(curve, closed)
```

##### boundingRect

**Description**

Calculates the upright bounding rectangle.

**Syntax**

```python
x, y, w, h = cv2.boundingRect(array)
```

##### approxPolyDP

**Description**

Polygon approximation.

`epsilon` is usually set to `0.02 * cv2.arcLength(curve, True)`.

**Syntax**

```python
approx = cv2.approxPolyDP(curve, epsilon, closed)
```

##### convexHull

**Description**

Calculates the convex hull.

**Syntax**

```python
hull = cv2.convexHull(points, hull=None, clockwise=False, returnPoints=True)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `returnPoints` | Type: `bool`; `True` returns point coordinates; `False` returns point indices of the contour (used for `convexityDefects`) |

##### minAreaRect

**Description**

Minimum-area rotated bounding rectangle.

**Syntax**

```python
center, size, angle = cv2.minAreaRect(points)
```

**Return Value**

`((cx, cy), (w, h), angle)` — Center, size, and rotation angle.

##### minEnclosingCircle

**Description**

Minimum enclosing circle.

**Syntax**

```python
center, radius = cv2.minEnclosingCircle(points)
```

##### fitEllipse

**Description**

Fits an ellipse.

> At least 5 points are required as input.

**Syntax**

```python
center, size, angle = cv2.fitEllipse(points)
```

##### fitLine

**Description**

Fits a line.

**Syntax**

```python
line = cv2.fitLine(points, distType, param, reps, aeps)
```

**Return Value**

`(vx, vy, x0, y0)` — Unit direction vector + a point on the line.

##### pointPolygonTest

**Description**

Tests the positional relationship between a point and a contour.

| `measureDist` | Behavior |
| --- | --- |
| `True` | Returns the signed shortest distance |
| `False` | Returns +1 (inside), 0 (on the edge), or -1 (outside) |

**Syntax**

```python
dist = cv2.pointPolygonTest(contour, pt, measureDist)
```

##### convexityDefects

**Description**

Calculates convex hull defects.

`convexhull` must be a 1D index array (i.e., the output of `convexHull(..., returnPoints=False)`).

**Syntax**

```python
defects = cv2.convexityDefects(contour, convexhull)
```

##### matchShapes

**Description**

Shape matching (based on Hu moments).

**Syntax**

```python
score = cv2.matchShapes(contour1, contour2, method, parameter)
```

##### isContourConvex

**Description**

Determines whether a contour is convex.

Returns `bool`.

**Syntax**

```python
result = cv2.isContourConvex(contour)
```

#### Template Matching

##### matchTemplate

**Description**

Template matching.

For the optional values of `method`, see the `TM_*` constants table.

```python
result = cv2.matchTemplate(img, templ, cv2.TM_CCOEFF_NORMED)
_, max_val, _, max_loc = cv2.minMaxLoc(result)
```

**Syntax**

```python
result = cv2.matchTemplate(image, templ, method, result=None, mask=None)
```

#### Image Moments

##### moments

**Description**

Calculates image moments.

Returns a `dict` containing spatial moments (`m00`, `m10`, ...), central moments (`mu20`, ...), and normalized central moments (`nu20`, ...).

```python
m = cv2.moments(binary)
cx = m['m10'] / m['m00']  # Centroid X
cy = m['m01'] / m['m00']  # Centroid Y
```

**Syntax**

```python
m = cv2.moments(array, binaryImage=False)
```

#### Hough Transform

##### HoughLines

**Description**

Standard Hough line detection.

**Syntax**

```python
lines = cv2.HoughLines(image, rho, theta, threshold, lines=None,
                       srn=None, stn=None, min_theta=None, max_theta=None)
```

**Return Value**

Nx2 ndarray, with each row being `(rho, theta)`.

##### HoughLinesP

**Description**

Probabilistic Hough line detection (line segments).

**Syntax**

```python
lines = cv2.HoughLinesP(image, rho, theta, threshold, lines=None,
                        minLineLength=None, maxLineGap=None)
```

**Return Value**

Nx4 ndarray, with each row being `(x1, y1, x2, y2)`.

```python
lines = cv2.HoughLinesP(edges, 1, np.pi/180, 50, minLineLength=30)
for i in range(lines.shape[0]):
    x1, y1, x2, y2 = lines[i, 0], lines[i, 1], lines[i, 2], lines[i, 3]
```

##### HoughCircles

**Description**

Hough circle detection.

**Syntax**

```python
circles = cv2.HoughCircles(image, method, dp, minDist, circles=None,
                           param1=None, param2=None, minRadius=0, maxRadius=0)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `method` | Type: `int`; detection method (3 = `HOUGH_GRADIENT`) |
| `dp` | Type: `float`; inverse ratio of the accumulator resolution to the image resolution |
| `minDist` | Type: `float`; minimum distance between circle centers |
| `param1` | Type: `float`; Canny high threshold, default 100 |
| `param2` | Type: `float`; circle center accumulator threshold, default 100 |
| `minRadius` | Type: `int`; minimum radius |
| `maxRadius` | Type: `int`; maximum radius |

**Return Value**

Nx3 ndarray, with each row being `(cx, cy, r)`.

#### Histogram

##### calcHist

**Description**

Computes the histogram of an image.

**Syntax**

```python
hist = cv2.calcHist(images, channels, mask, histSize, ranges)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `images` | Type: `list[ndarray]`; list of input images |
| `channels` | Type: `list[int]`; list of channel indices to calculate |
| `mask` | Type: `ndarray` or `None`; optional 8-bit single-channel mask |
| `histSize` | Type: `list[int]`; number of bins in each dimension |
| `ranges` | Type: `list[float]`; value range of each dimension (flattened list) |

```python
hist = cv2.calcHist([img], [0], None, [32], [0, 256])
```

##### calcBackProject

**Description**

Histogram backprojection.

Used to find regions in an image that match a histogram.

**Syntax**

```python
dst = cv2.calcBackProject(images, channels, hist, dst=None, ranges, scale=None)
```

##### compareHist

**Description**

Compares two histograms.

See the `HISTCMP_*` constant table for the possible values of `method`.

**Syntax**

```python
score = cv2.compareHist(H1, H2, method)
```

##### equalizeHist

**Description**

Equalizes the histogram.

**Syntax**

```python
dst = cv2.equalizeHist(src, dst=None)
```

#### Corner Detection

##### cornerHarris

**Description**

Harris corner detection.

**Syntax**

```python
dst = cv2.cornerHarris(src, blockSize, ksize, k, dst=None, borderType=cv2.BORDER_DEFAULT)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `blockSize` | Type: `int`; neighborhood size for corner detection |
| `ksize` | Type: `int`; Sobel aperture size |
| `k` | Type: `float`; free parameter of the Harris detector (typically 0.04-0.06) |

##### goodFeaturesToTrack

**Description**

Shi-Tomasi corner detection.

**Syntax**

```python
corners = cv2.goodFeaturesToTrack(image, maxCorners, qualityLevel, minDistance,
                                  mask=None, blockSize=3, useHarrisDetector=False, k=None)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `maxCorners` | Type: `int`; maximum number of corners |
| `qualityLevel` | Type: `float`; quality threshold (0.01-0.1) |
| `minDistance` | Type: `float`; minimum Euclidean distance between corners |
| `blockSize` | Type: `int`; window size for gradient computation |

**Return Value**

Nx2 ndarray, with each row containing `(x, y)` (float coordinates).

##### cornerSubPix ⚠

**Description**

Precise subpixel corner localization.

**Syntax**

```python
refined = cv2.cornerSubPix(image, corners, winSize, zeroZone, criteria)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `corners` | Type: `ndarray`; initial corner coordinates (such as the output of `goodFeaturesToTrack`) |
| `winSize` | Type: `tuple`; half-width of the search window |
| `zeroZone` | Type: `tuple`; half-width of the dead zone |
| `criteria` | Type: `tuple`; termination conditions `(type, maxCount, epsilon)`, such as `(3, 30, 0.001)` |

> **Platform limitation**: The `InputOutputArray(std::vector<Point2f>&)` wrapper path in this ported version of OpenCV is inconsistent with the standard version, and calling it will trigger a `count >= 0` assertion failure. Use `goodFeaturesToTrack` instead for real-time detection scenarios.

#### Image Segmentation

##### watershed

**Description**

Watershed segmentation.

**Syntax**

```python
markers = cv2.watershed(image, markers)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `image` | Type: `ndarray`; 3-channel 8-bit input image |
| `markers` | Type: `ndarray`; int32 marker map (input/output parameter) |

##### distanceTransform

**Description**

Distance transform.

**Syntax**

```python
dst = cv2.distanceTransform(src, distanceType, maskSize, dst=None, dstType=cv2.CV_32F, labelType=cv2.DIST_LABEL_CCOMP)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `distanceType` | Type: `int`; distance type (`DIST_L1`/`DIST_L2`/`DIST_C`) |
| `maskSize` | Type: `int`; distance transform mask size (3 or 5) |

##### floodFill

**Description**

Flood fill.

**Syntax**

```python
filled, rect = cv2.floodFill(image, mask, seedPoint, newVal, loDiff=None, upDiff=None, flags=4)
```

**Return Value**

`(ndarray, (x, y, w, h))` — Filled image and bounding box of the filled region.

```python
filled, rect = cv2.floodFill(img, None, (50, 50), (0, 255, 0))
```

##### grabCut ⚠

**Description**

GrabCut foreground segmentation.

**Syntax**

```python
mask, bgd, fgd = cv2.grabCut(img, mask, rect, bgdModel, fgdModel, iterCount, mode=cv2.GC_INIT_WITH_RECT)
```

> **Note**: The internal GMM iteration stack consumes substantial memory and may overflow with the default 128KB thread stack. It is recommended to increase the stack size or call this from the main REPL thread.

##### connectedComponents

**Description**

Connected component labeling.

**Syntax**

```python
nlabels, labels = cv2.connectedComponents(image, labels=None, connectivity=8, ltype=cv2.CV_32S)
```

**Return Value**

`(int, ndarray)` — Number of labels and label map.

### highgui — Interaction

#### waitKey

**Description**

Waits for a key press.

| `delay` | Behavior |
| --- | --- |
| 0 | Wait indefinitely |
| >0 | Wait for `delay` milliseconds and then time out, returning -1 |

On K230 MicroPython, reads input from the serial REPL.

**Syntax**

```python
key = cv2.waitKey(delay=0)
```

#### waitKeyEx

**Description**

An enhanced version of `waitKey` with the same behavior as `waitKey`.

**Syntax**

```python
key = cv2.waitKeyEx(delay=0)
```

## Constant Reference

### Morphology Constants

| Constant | Value | Description |
| --- | --- | --- |
| `MORPH_ERODE` | 0 | Erosion |
| `MORPH_DILATE` | 1 | Dilation |
| `MORPH_OPEN` | 2 | Opening |
| `MORPH_CLOSE` | 3 | Closing |
| `MORPH_GRADIENT` | 4 | Morphological gradient |
| `MORPH_TOPHAT` | 5 | Top hat |
| `MORPH_BLACKHAT` | 6 | Black hat |
| `MORPH_HITMISS` | 7 | Hit-or-miss transform |
| `MORPH_RECT` | 0 | Rectangular structuring element |
| `MORPH_CROSS` | 1 | Cross-shaped structuring element |
| `MORPH_ELLIPSE` | 2 | Elliptical structuring element |

### Threshold Constants

| Constant | Value | Description |
| --- | --- | --- |
| `THRESH_BINARY` | 0 | Binary thresholding |
| `THRESH_BINARY_INV` | 1 | Inverse binary thresholding |
| `THRESH_TRUNC` | 2 | Truncation |
| `THRESH_TOZERO` | 3 | To zero |
| `THRESH_TOZERO_INV` | 4 | Inverse to zero |
| `THRESH_OTSU` | 8 | OTSU (can be combined with the above) |
| `THRESH_TRIANGLE` | 16 | Triangle method |

### Adaptive Threshold Constants

| Constant | Value | Description |
| --- | --- | --- |
| `ADAPTIVE_THRESH_MEAN_C` | 0 | Mean method |
| `ADAPTIVE_THRESH_GAUSSIAN_C` | 1 | Gaussian method |

### Border Constants

| Constant | Value |
| --- | --- |
| `BORDER_CONSTANT` | 0 |
| `BORDER_REPLICATE` | 1 |
| `BORDER_REFLECT` | 2 |
| `BORDER_WRAP` | 3 |
| `BORDER_REFLECT_101` | 4 |
| `BORDER_DEFAULT` | 4 |
| `BORDER_TRANSPARENT` | 5 |
| `BORDER_ISOLATED` | 16 |

### Interpolation Constants

| Constant | Value | Description |
| --- | --- | --- |
| `INTER_NEAREST` | 0 | Nearest neighbor |
| `INTER_LINEAR` | 1 | Bilinear (default) |
| `INTER_CUBIC` | 2 | Bicubic |
| `INTER_AREA` | 3 | Area interpolation |
| `INTER_LANCZOS4` | 4 | Lanczos |
| `INTER_LINEAR_EXACT` | 5 | Exact bilinear |
| `INTER_MAX` | 7 | Interpolation mask |
| `WARP_FILL_OUTLIERS` | 8 | Fill outliers |
| `WARP_INVERSE_MAP` | 16 | Inverse mapping |

### Color Conversion Constants

| Constant | Value | Description |
| --- | --- | --- |
| `COLOR_BGR2GRAY` | 6 | BGR → grayscale |
| `COLOR_RGB2GRAY` | 7 | RGB → grayscale |
| `COLOR_GRAY2BGR` | 8 | Grayscale → BGR |
| `COLOR_GRAY2RGB` | 8 | Grayscale → RGB |
| `COLOR_BGR2RGB` | 4 | BGR ↔ RGB |
| `COLOR_BGR2HSV` | 40 | BGR → HSV |
| `COLOR_HSV2BGR` | 54 | HSV → BGR |
| `COLOR_RGB2HSV` | 41 | RGB → HSV |
| `COLOR_HSV2RGB` | 55 | HSV → RGB |
| `COLOR_BGR2YUV` | 82 | BGR → YUV |
| `COLOR_YUV2BGR` | 84 | YUV → BGR |
| `COLOR_BGR2YCR_CB` | 36 | BGR → YCrCb |
| `COLOR_YCR_CB2BGR` | 38 | YCrCb → BGR |
| `COLOR_BGR2LAB` | 44 | BGR → LAB |
| `COLOR_LAB2BGR` | 56 | LAB → BGR |
| `COLOR_BGR2LUV` | 50 | BGR → LUV |
| `COLOR_LUV2BGR` | 58 | LUV → BGR |
| `COLOR_BGR2XYZ` | 32 | BGR → XYZ |
| `COLOR_XYZ2BGR` | 34 | XYZ → BGR |
| `COLOR_BGR2HLS` | 52 | BGR → HLS |
| `COLOR_HLS2BGR` | 60 | HLS → BGR |
| `COLOR_BGRA2BGR` | 45 | BGRA → BGR |
| `COLOR_BGR2BGRA` | 43 | BGR → BGRA |

### Font Constants

| Constant | Value |
| --- | --- |
| `FONT_HERSHEY_SIMPLEX` | 0 |
| `FONT_HERSHEY_PLAIN` | 1 |
| `FONT_HERSHEY_DUPLEX` | 2 |
| `FONT_HERSHEY_COMPLEX` | 3 |
| `FONT_HERSHEY_TRIPLEX` | 4 |
| `FONT_HERSHEY_COMPLEX_SMALL` | 5 |
| `FONT_HERSHEY_SCRIPT_SIMPLEX` | 6 |
| `FONT_HERSHEY_SCRIPT_COMPLEX` | 7 |
| `FONT_ITALIC` | 16 (can be combined with the above) |

### Line Constants

| Constant | Value | Description |
| --- | --- | --- |
| `LINE_4` | 4 | 4-connected line |
| `LINE_8` | 8 | 8-connected line |
| `LINE_AA` | 16 | Anti-aliased line |
| `FILLED` | -1 | Filled (for the thickness parameter) |

### Contour Constants

| Constant | Value | Description |
| --- | --- | --- |
| `RETR_EXTERNAL` | 0 | Detect only the outermost contour |
| `RETR_LIST` | 1 | Detect all contours |
| `RETR_CCOMP` | 2 | Two-level hierarchy |
| `RETR_TREE` | 3 | Full hierarchy tree |
| `RETR_FLOODFILL` | 4 | Flood fill |
| `CHAIN_APPROX_NONE` | 1 | Store all contour points |
| `CHAIN_APPROX_SIMPLE` | 2 | Compress and retain endpoints |
| `CHAIN_APPROX_TC89_L1` | 3 | Teh-Chin chain L1 |
| `CHAIN_APPROX_TC89_KCOS` | 4 | Teh-Chin chain kCos |

### Shape Matching Constants

| Constant | Value | Description |
| --- | --- | --- |
| `CONTOURS_MATCH_I1` | 1 | Method 1 |
| `CONTOURS_MATCH_I2` | 2 | Method 2 |
| `CONTOURS_MATCH_I3` | 3 | Method 3 |

### Connected Components Constants

| Constant | Value | Description |
| --- | --- | --- |
| `CONNECTED_4` | 4 | 4-connectivity |
| `CONNECTED_8` | 8 | 8-connectivity |
| `CCL_DEFAULT` | -1 | Default algorithm |
| `CCL_WU` | 0 | Wu |
| `CCL_GRANA` | 1 | Grana |
| `CCL_BOLELLI` | 2 | Bolelli |
| `CCL_SAUF` | 3 | SAUF |
| `CCL_BBDT` | 4 | BBDT |
| `CCL_SPAGHETTI` | 5 | Spaghetti |

### Distance Transform Constants

| Constant | Value | Description |
| --- | --- | --- |
| `DIST_L1` | 1 | Manhattan distance |
| `DIST_L2` | 2 | Euclidean distance |
| `DIST_C` | 3 | Chessboard distance |
| `DIST_L12` | 4 | L1-L2 hybrid |
| `DIST_FAIR` | 5 | Fair |
| `DIST_WELSCH` | 6 | Welsch |
| `DIST_HUBER` | 7 | Huber |
| `DIST_LABEL_CCOMP` | 0 | CComp labeling |
| `DIST_LABEL_PIXEL` | 1 | Pixel labeling |

### Template Matching Constants

| Constant | Value | Description |
| --- | --- | --- |
| `TM_SQDIFF` | 0 | Squared difference |
| `TM_SQDIFF_NORMED` | 1 | Normalized squared difference |
| `TM_CCORR` | 2 | Correlation |
| `TM_CCORR_NORMED` | 3 | Normalized correlation |
| `TM_CCOEFF` | 4 | Correlation coefficient |
| `TM_CCOEFF_NORMED` | 5 | Normalized correlation coefficient |

### Marker Type Constants

| Constant | Value |
| --- | --- |
| `MARKER_CROSS` | 0 |
| `MARKER_TILTED_CROSS` | 1 |
| `MARKER_STAR` | 2 |
| `MARKER_DIAMOND` | 3 |
| `MARKER_SQUARE` | 4 |
| `MARKER_TRIANGLE_UP` | 5 |
| `MARKER_TRIANGLE_DOWN` | 6 |

### Histogram Comparison Constants

| Constant | Value | Description |
| --- | --- | --- |
| `HISTCMP_CORREL` | 0 | Correlation |
| `HISTCMP_CHISQR` | 1 | Chi-square |
| `HISTCMP_INTERSECT` | 2 | Intersection |
| `HISTCMP_BHATTACHARYYA` | 3 | Bhattacharyya |
| `HISTCMP_HELLINGER` | 3 | Hellinger (same as Bhattacharyya) |
| `HISTCMP_CHISQR_ALT` | 4 | Alternative chi-square |
| `HISTCMP_KL_DIV` | 5 | KL divergence |

### GrabCut Constants

| Constant | Value | Description |
| --- | --- | --- |
| `GC_BGD` | 0 | Definite background |
| `GC_FGD` | 1 | Definite foreground |
| `GC_PR_BGD` | 2 | Probable background |
| `GC_PR_FGD` | 3 | Probable foreground |
| `GC_INIT_WITH_RECT` | 0 | Rectangle initialization |
| `GC_INIT_WITH_MASK` | 1 | Mask initialization |
| `GC_EVAL` | 2 | Evaluation mode |
| `GC_EVAL_FREEZE_MODEL` | 3 | Frozen-model evaluation |

### Termination Criteria Constants

| Constant | Value | Description |
| --- | --- | --- |
| `TERM_CRITERIA_COUNT` | 1 | Iteration count |
| `TERM_CRITERIA_EPS` | 2 | Accuracy |
| `TERM_CRITERIA_MAX_ITER` | 1 | Maximum iterations (same as COUNT) |

## Usage Examples

### Full workflow: reading, processing, and saving

```python
import cv2
from ulab import numpy as np

img = cv2.imread("/sdcard/input.jpg")
if img is None:
    img = np.zeros((240, 320, 3), dtype=np.uint8)
    cv2.circle(img, (160, 120), 80, (0, 255, 0), -1)

gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
blurred = cv2.GaussianBlur(gray, (5, 5), 0)
edges = cv2.Canny(blurred, 50, 150)

contours, _ = cv2.findContours(edges, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
result = cv2.cvtColor(gray, cv2.COLOR_GRAY2BGR)
cv2.drawContours(result, contours, -1, (0, 255, 0), 2)

for cnt in contours:
    x, y, w, h = cv2.boundingRect(cnt)
    cv2.rectangle(result, (x, y), (x + w, y + h), (0, 0, 255), 2)

cv2.imwrite("/sdcard/output.jpg", result)
```

### Image arithmetic blending

```python
img1 = cv2.imread("/sdcard/img1.jpg")
img2 = cv2.imread("/sdcard/img2.jpg")
blended = cv2.addWeighted(img1, 0.6, img2, 0.4, 0)
cv2.imwrite("/sdcard/blended.jpg", blended)
```

### Color segmentation (inRange)

```python
hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
green_lo = np.array([35, 50, 50], dtype=np.uint8)
green_hi = np.array([85, 255, 255], dtype=np.uint8)
mask = cv2.inRange(hsv, green_lo, green_hi)
result = cv2.bitwise_and(img, img, mask=mask)
```

### Histogram analysis

```python
hist = cv2.calcHist([img], [0], None, [256], [0, 256])
hist2 = cv2.calcHist([img2], [0], None, [256], [0, 256])
score = cv2.compareHist(hist, hist2, cv2.HISTCMP_CORREL)
```

### Real-time camera detection

Capture frames from the camera, convert them to numpy, and process them in real time using OpenCV. An image resolution of 320x240 is recommended to achieve a higher frame rate.

```python
import time, gc
from media.sensor import *
from media.display import *
from media.media import *
import cv2
from ulab import numpy as np

sensor = Sensor(width=1280, height=960, fps=90)
sensor.reset()
sensor.set_framesize(width=320, height=240)
sensor.set_pixformat(Sensor.RGB888)    # OpenCV requires RGB888
sensor.run()

Display.init(Display.ST7701, width=800, height=480, to_ide=True)

try:
    while True:
        img = sensor.snapshot()            # image.Image
        img_np = img.to_numpy_ref()        # Convert shared memory to ndarray

        gray = cv2.cvtColor(img_np, cv2.COLOR_BGR2GRAY)
        edges = cv2.Canny(gray, 60, 150)

        lines = cv2.HoughLinesP(edges, 1, np.pi / 180, 60,
                                minLineLength=40, maxLineGap=15)
        if lines is not None:
            for i in range(lines.shape[0]):
                x1, y1, x2, y2 = lines[i, 0], lines[i, 1], lines[i, 2], lines[i, 3]
                cv2.line(img_np, (int(x1), int(y1)), (int(x2), int(y2)), (0, 255, 0), 2)

        gc.collect()
        Display.show_image(img)  # Display directly (OpenCV has modified the shared memory)
finally:
    sensor.stop()
    Display.deinit()
```

> More real-time detection examples can be found in the development board firmware's `/sdcard/examples/24-OpenCV/`, corresponding to the SDK
> source directory `src/canmv/resources/examples/24-OpenCV/`, with filenames
> `demo_camera_*.py`.
