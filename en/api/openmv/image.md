# Image Processing (image) API Reference

## Overview

This module is ported from `openmv` and is basically identical in functionality. For details, see the [official documentation](https://docs.openmv.io/v5.0.0/library/omv.image.html). This article lists the differences from the official API, newly added APIs, and references for some native APIs.

## API Reference

### Class Image

The `Image` class is the basic object for machine vision processing. It supports creating image objects from memory regions such as MicroPython GC, MMZ, the system heap, and the VB region. Images can also be created directly by referencing external memory (ALLOC_REF). Unused image objects are automatically released during garbage collection, and memory can also be released manually.

Supported image formats are as follows:

- BINARY
- GRAYSCALE
- RGB565
- BAYER
- YUV422
- JPEG
- PNG
- ARGB8888 (new)
- RGB888 (new)
- RGBP888 (new)
- YUV420 (new)

Supported memory allocation regions:

- **ALLOC_MPGC**: Memory managed by MicroPython
- **ALLOC_HEAP**: System heap memory
- **ALLOC_MMZ**: Multimedia memory
- **ALLOC_VB**: Video buffer
- **ALLOC_REF**: Memory that uses a referenced object without allocating new memory

#### Constructor

**Description**

Supports creating an image from a file path, or creating an image based on width, height, and pixel format.

**Syntax**

```python
image.Image(path, alloc=ALLOC_MMZ, cache=True, phyaddr=0, virtaddr=0, poolid=0, data=None)
```

Creates an image object from the file path `path`. BMP, PGM, PPM, JPG, and JPEG formats are supported.

```python
image.Image(w, h, format, alloc=ALLOC_MMZ, cache=True, phyaddr=0, virtaddr=0, poolid=0, data=None)
```

Creates an image object with the specified size and format.

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `w` | Image width |
| `h` | Image height |
| `format` | Image format |
| `alloc` | Memory allocation method (ALLOC_MMZ by default) |
| `cache` | Whether to enable memory caching (enabled by default) |
| `phyaddr` | Physical memory address, applicable only to the VB region |
| `virtaddr` | Virtual memory address, applicable only to the VB region |
| `poolid` | Pool ID of the VB region, applicable only to the VB region |
| `data` | Reference to an external data object (optional) |

**Example**

```python
# Create a 640x480 image in ARGB8888 format in the MMZ region
img = image.Image(640, 480, image.ARGB8888)

# Create a 640x480 image in YUV420 format in the VB region
img = image.Image(640, 480, image.YUV420, alloc=image.ALLOC_VB, phyaddr=xxx, virtaddr=xxx, poolid=xxx)

# Create a 640x480 image in RGB888 format using an external reference
img = image.Image(640, 480, image.RGB888, alloc=image.ALLOC_REF, data=buffer_obj)
```

Manually release the image memory:

```python
del img
gc.collect()
```

#### phyaddr

**Description**

Gets the physical memory address of the image data.

**Syntax**

```python
image.phyaddr()
```

#### virtaddr

**Description**

Gets the virtual memory address of the image data.

**Syntax**

```python
image.virtaddr()
```

#### poolid

**Description**

Gets the VB pool ID of the image.

**Syntax**

```python
image.poolid()
```

#### to_rgb888

**Description**

Converts the image to RGB888 format and returns a new image object.

**Syntax**

```python
image.to_rgb888(x_scale=1.0, y_scale=1.0, roi=None, rgb_channel=-1, alpha=256, color_palette=None, alpha_palette=None, hint=0, alloc=ALLOC_MMZ, cache=True, phyaddr=0, virtaddr=0, poolid=0)
```

#### copy_from

**Description**

Copies the contents of `src_img` into the current image object.

**Syntax**

```python
image.copy_from(src_img)
```

#### copy_to

**Description**

Copies the contents of the current image object into `dst_img`.

**Syntax**

```python
image.copy_to(dst_img)
```

#### to_numpy_ref

**Description**

Converts the image object into a NumPy array. The returned NumPy array shares memory with the original image object.

Supported formats: GRAYSCALE, RGB565, ARGB8888, RGB888, RGBP888.

<a id="draw_string_advanced"></a>

**Syntax**

```python
image.to_numpy_ref()
```

#### draw_string_advanced

**Description**

An enhanced version of `draw_string` that supports Chinese text and allows users to customize the font through the `font` parameter.

**Syntax**

```python
image.draw_string_advanced(x, y, char_size, str, [color, font])
```

#### as_lvgl_img_src

**Description**

This method is an **LVGL helper utility** for quickly connecting an `image_t` object from the image processing library to the **LVGL** graphics library. It automatically sets the image as the data source for an LVGL image object (`lv.img`).

This function creates an LVGL image descriptor (`lv_img_dsc_t`) and directly points it to the current image's raw pixel buffer. It automatically handles format mapping and performs **in-place color conversion** for **RGB888** images to match the BGR byte order required by LVGL.

**Syntax**

```python
image.as_lvgl_img_src(lv_img_obj)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| ``lv_img_obj`` | Pointer to an existing LVGL image object (created with `lv.img(parent)`) |

**Return Value**

- Returns the passed-in `lv_img_obj` reference to support chained calls.

##### Important Restrictions and Notes

1. **Supported formats**: Currently, only `PIXFORMAT_RGB565` and `PIXFORMAT_RGB888` are supported.
1. **In-place modification**: For **RGB888** images, this function **directly modifies the original image buffer** (performing RGB-to-BGR conversion). If you still need the original RGB data afterward, first copy the image (`img.copy()`).
1. **Memory management**: This operation **does not copy the image pixel data**. The LVGL descriptor directly references the existing image memory. Therefore, you must ensure that the `image` object is not released while the LVGL object is displayed.
1. **Hardware acceleration**: On supported hardware, color conversion is implemented using **RISC-V Vector instructions**, processing approximately **2 times** faster than a standard C language loop (for example, taking approximately **500us** at a resolution of 640x480).

##### Usage Example

```python
import lvgl as lv

# 1. Capture an image
img = sensor.snapshot()

# 2. Create an LVGL image component
ui_img = lv.img(lv.scr_act())

# 3. Set the data source using the helper method
# This method automatically handles dsc_t allocation and BGR vector conversion
img.as_lvgl_img_src(ui_img)

# 4. Standard LVGL layout settings
ui_img.align(lv.ALIGN.CENTER, 0, 0)
```

#### Methods with implementation differences

##### APIs that remove the crop parameter

The `crop` parameter of the following APIs is invalid. A memory allocation method parameter has been added, and a new image object is always returned.

- `to_bitmap` method
- `to_grayscale` method
- `to_rgb565` method
- `to_rainbow` method
- `to_ironbow` method
- `to_jpeg` method
- `to_png` method
- `copy` method
- `crop` method
- `scale` method

##### Drawing APIs

Support for the `ARGB8888` and `RGB888` formats has been added; other formats are not supported.

##### BINARY API

The `binary` API has added a memory allocation method parameter, which takes effect only when `copy=True`.

##### POOL API

The `mean_pooled` and `midpoint_pooled` methods have added a memory allocation method parameter.

##### Other image algorithms

These algorithms support only the native image format. The `RGB888` format must be converted before it can be used.

#### width

**Description**

Returns the width of the image in pixels.

**Syntax**

```python
image.width()
```

#### height

**Description**

Returns the height of the image in pixels.

**Syntax**

```python
image.height()
```

#### format

**Description**

Returns the format of the image. Possible values include:

- `sensor.GRAYSCALE`: Grayscale image
- `sensor.RGB565`: RGB image
- `sensor.JPEG`: JPEG-compressed image

**Syntax**

```python
image.format()
```

#### size

**Description**

Returns the size of the image in bytes.

**Syntax**

```python
image.size()
```

#### get_pixel

**Description**

Gets the pixel value at the specified position `(x, y)` according to the image format:

- For grayscale images, returns the grayscale value.
- For RGB565 images, returns an RGB888 tuple `(r, g, b)`.
- For Bayer images, returns the pixel value at that position.

Compressed images are not supported.

> `get_pixel()` and `set_pixel()` are the only methods for working with Bayer-mode images. Bayer-mode images are a special format with `R/G/R/G/...` on even rows and `G/B/G/B/...` pixels on odd rows, with each pixel occupying 8 bits.

**Syntax**

```python
image.get_pixel(x, y[, rgbtuple])
```

#### set_pixel

**Description**

Sets the pixel value at the specified position `(x, y)` in the image:

- For grayscale images, sets the grayscale value.
- For RGB images, sets an RGB888 tuple `(r, g, b)`.

Compressed images are not supported.

> `get_pixel()` and `set_pixel()` are the only methods for working with Bayer-mode images.

**Syntax**

```python
image.set_pixel(x, y, pixel)
```

#### mean_pool

**Description**

Divides the image into rectangular regions of `x_div * y_div` and calculates the average value of each region, returning the modified image containing these average values.

This method can be used to quickly reduce the size of an image.

Compressed images and Bayer images are not supported.

**Syntax**

```python
image.mean_pool(x_div, y_div)
```

#### mean_pooled

**Description**

Similar to `mean_pool()`, but returns a new copy of the image.

**Syntax**

```python
image.mean_pooled(x_div, y_div)
```

#### midpoint_pool

**Description**

Divides the image into `x_div * y_div` regions and calculates the midpoint value of each region, returning the modified image containing these midpoint values.

- When the parameter is `bias=0.0`, the minimum value of the region is returned; when `bias=1.0`, the maximum value of the region is returned.

**Syntax**

```python
image.midpoint_pool(x_div, y_div[, bias=0.5])
```

#### midpoint_pooled

**Description**

Similar to `midpoint_pool()`, but returns a new copy of the image.

**Syntax**

```python
image.midpoint_pooled(x_div, y_div[, bias=0.5])
```

#### to_grayscale

**Description**

Converts the image to grayscale. If `copy=True`, a new copy of the image is created on the heap. Returns an image object.

**Syntax**

```python
image.to_grayscale([copy=False])
```

#### to_rgb565

**Description**

Converts the image to an RGB565 color image. If `copy=True`, a new copy of the image is created on the heap. Returns an image object.

**Syntax**

```python
image.to_rgb565([copy=False])
```

#### to_rainbow

**Description**

Converts the image to a rainbow color image. Returns an image object.

**Syntax**

```python
image.to_rainbow([copy=False])
```

#### compress

**Description**

Compresses the image using JPEG at the specified `quality` (0-100).

**Syntax**

```python
image.compress([quality=50])
```

#### compress_for_ide

**Description**

Compresses the image and formats it for display in the OpenMV IDE.

**Syntax**

```python
image.compress_for_ide([quality=50])
```

#### compressed

**Description**

Returns the JPEG-compressed image.

**Syntax**

```python
image.compressed([quality=50])
```

#### compressed_for_ide

**Description**

Returns the JPEG-compressed image formatted for display in the OpenMV IDE.

**Syntax**

```python
image.compressed_for_ide([quality=50])
```

#### copy

**Description**

Creates a copy of the image object, with support for specifying a region of interest `roi`.

**Syntax**

```python
image.copy([roi[, copy_to_fb=False]])
```

#### save

**Description**

Saves the image to the specified path `path`, with support for specifying a region of interest `roi` and JPEG compression quality `quality`.

**Syntax**

```python
image.save(path[, roi[, quality=50]])
```

#### clear

**Description**

Quickly sets all pixels in the image to zero. Returns an image object.

**Syntax**

```python
image.clear()
```

#### draw_line

**Description**

Draws a line on the image from `(x0, y0)` to `(x1, y1)`. The arguments can be passed separately as `x0, y0, x1, y1`, or together as the tuple `(x0, y0, x1, y1)`.

- **color**: An RGB888 tuple representing the color, suitable for grayscale or RGB565 images. The default is white. For grayscale images, a pixel value (range 0-255) can also be passed; for RGB565 images, a byte-swapped RGB565 value can be passed.
- **thickness**: Controls the pixel width of the line. The default is 1.

This method returns an image object, allowing other methods to be called through chaining.

Compressed images and Bayer-format images are not supported.

**Syntax**

```python
image.draw_line(x0, y0, x1, y1[, color[, thickness=1]])
```

#### draw_rectangle

**Description**

Draws a rectangle on the image. The arguments can be passed separately as `x, y, w, h`, or together as the tuple `(x, y, w, h)`.

- **color**: An RGB888 tuple representing the color, suitable for grayscale or RGB565 images. The default is white. For grayscale images, a pixel value (range 0-255) can also be passed; for RGB565 images, a byte-swapped RGB565 value can be passed.
- **thickness**: Controls the pixel width of the rectangle's border. The default is 1.
- **fill**: When set to `True`, fills the inside of the rectangle. The default is `False`.

This method returns an image object, allowing other methods to be called through chaining.

Compressed images and Bayer-format images are not supported.

**Syntax**

```python
image.draw_rectangle(x, y, w, h[, color[, thickness=1[, fill=False]]])
```

#### draw_ellipse-1

```python
image.draw_ellipse(cx, cy, rx, ry, rotation[, color[, thickness=1[, fill=False]]])
```

Draws an ellipse on the image. The arguments can be passed separately as `cx, cy, rx, ry, rotation`, or together as the tuple `(cx, cy, rx, ry, rotation)`.

- **color**: An RGB888 tuple representing the color, suitable for grayscale or RGB565 images. The default is white. For grayscale images, a pixel value (range 0-255) can also be passed; for RGB565 images, a byte-swapped RGB565 value can be passed.
- **thickness**: Controls the pixel width of the ellipse's border. The default is 1.
- **fill**: When set to `True`, fills the inside of the ellipse. The default is `False`.

This method returns an image object, allowing other methods to be called through chaining.

Compressed images and Bayer-format images are not supported.

#### draw_circle

**Description**

Draws a circle on the image. The arguments can be passed separately as `x, y, radius`, or together as the tuple `(x, y, radius)`.

- **color**: An RGB888 tuple representing the color, suitable for grayscale or RGB565 images. The default is white. For grayscale images, a pixel value (range 0-255) can also be passed; for RGB565 images, a byte-swapped RGB565 value can be passed.
- **thickness**: Controls the pixel width of the circle's border. The default is 1.
- **fill**: When set to `True`, fills the inside of the circle. The default is `False`.

This method returns an image object, allowing other methods to be called through chaining.

Compressed images and Bayer-format images are not supported.

**Syntax**

```python
image.draw_circle(x, y, radius[, color[, thickness=1[, fill=False]]])
```

#### draw_string

**Description**

Draws 8x10 text starting at position `(x, y)` in the image. The arguments can be passed separately as `x, y`, or together as the tuple `(x, y)`.

- **text**: The string to draw. The newline characters `\n`, `\r`, or `\r\n` move the cursor to the next line.
- **color**: An RGB888 tuple representing the color, suitable for grayscale or RGB565 images. The default is white. For grayscale images, a pixel value (range 0-255) can also be passed; for RGB565 images, a byte-swapped RGB565 value can be passed.
- **scale**: Controls the scale of the text. The default is 1. It must be an integer.
- **x_spacing**: Adjusts the horizontal spacing between characters. A positive value increases the spacing, while a negative value decreases it.
- **y_spacing**: Adjusts the vertical spacing between lines. A positive value increases the spacing, while a negative value decreases it.
- **mono_space**: Defaults to `True`, giving characters a fixed width. When set to `False`, character spacing is adjusted dynamically according to character width.

This method returns an image object, allowing other methods to be called through chaining.

Compressed images and Bayer-format images are not supported.

**Syntax**

```python
image.draw_string(x, y, text[, color[, scale=1[, x_spacing=0[, y_spacing=0[, mono_space=True]]]]])
```

#### draw_cross

**Description**

Draws a cross marker on the image. The arguments can be passed separately as `x, y`, or together as the tuple `(x, y)`.

- **color**: An RGB888 tuple representing the color, suitable for grayscale or RGB565 images. The default is white. For grayscale images, a pixel value (range 0-255) can also be passed; for RGB565 images, a byte-swapped RGB565 value can be passed.
- **size**: Controls the size of the cross marker. The default is 5.
- **thickness**: Controls the pixel width of the cross lines. The default is 1.

This method returns an image object, allowing other methods to be called through chaining.

Compressed images and Bayer-format images are not supported.

**Syntax**

```python
image.draw_cross(x, y[, color[, size=5[, thickness=1]]])
```

#### draw_arrow

**Description**

Draws an arrow on the image from `(x0, y0)` to `(x1, y1)`. The arguments can be passed separately as `x0, y0, x1, y1`, or together as the tuple `(x0, y0, x1, y1)`.

- **color**: An RGB888 tuple representing the color, suitable for grayscale or RGB565 images. The default is white. For grayscale images, a pixel value (range 0-255) can also be passed; for RGB565 images, a byte-swapped RGB565 value can be passed.
- **thickness**: Controls the pixel width of the arrow's line. The default is 1.

This method returns an image object, allowing other methods to be called through chaining.

Compressed images and Bayer-format images are not supported.

**Syntax**

```python
image.draw_arrow(x0, y0, x1, y1[, color[, thickness=1]])
```

#### draw_image

**Description**

This function is used to draw an image at the specified position (x, y), aligning the top-left corner of the image with that position. The x and y arguments can be passed separately, or together as the tuple (x, y).

- `x_scale`: Controls the horizontal scale of the image (floating-point number).
- `y_scale`: Controls the vertical scale of the image (floating-point number).
- `mask`: A pixel-level mask image applied to the drawing operation. The mask should be a binary image (black and white pixels), and its dimensions should match the target image.
- `alpha`: Sets the opacity of the source image during drawing, with a range of 0-256. A value of 256 means fully opaque, smaller values indicate the degree to which the source and target images are blended, and 0 means the target image is not modified at all.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.draw_image(image, x, y[, x_scale=1.0[, y_scale=1.0[, mask=None[, alpha=256]]]])
```

#### draw_keypoints

**Description**

Draws keypoints on the image.

- `color`: Specifies the color, suitable for grayscale or RGB565 images. The default is white. For grayscale images, a grayscale value (0-255) can be passed; for RGB565 images, a byte-swapped RGB565 value can be passed.
- `size`: Controls the size of the keypoints.
- `thickness`: Controls the thickness of the lines (in pixels).
- `fill`: If True, fills the keypoints.

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.draw_keypoints(keypoints[, color[, size=10[, thickness=1[, fill=False]]]])
```

#### flood_fill

**Description**

Fills a region of the image starting at position (x, y). `x` and `y` can be passed separately, or together as the tuple (x, y).

- `seed_threshold`: Controls the difference between pixels in the fill region and the seed pixel.
- `floating_threshold`: Controls the difference between adjacent pixels in the fill region.
- `color`: The fill color, suitable for grayscale or RGB565 images. The default is white, and a grayscale value or byte-swapped RGB565 value can also be passed.
- `invert`: If set to True, reverses the fill logic, filling everything except the target region.
- `clear_background`: If set to True, zeros the unfilled pixels.
- `mask`: A pixel-level mask image used to limit the fill region. The mask should be a binary image (black and white pixels), with the same dimensions as the target image.

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.flood_fill(x, y[, seed_threshold=0.05[, floating_threshold=0.05[, color[, invert=False[, clear_background=False[, mask=None]]]]]])
```

#### binary

**Description**

Converts all pixels in the image to a black-and-white binary image according to the specified threshold list `thresholds`.

- `thresholds`: A list of tuples in the format `[(lo, hi), ...]`. For grayscale images, each tuple defines a grayscale value range (lowest and highest values); for RGB565 images, each tuple contains six values representing the ranges of the L, A, and B channels in LAB space.
- `invert`: If set to True, reverses the threshold operation, converting pixels outside the thresholds to white.
- `zero`: If set to True, sets pixels matching the thresholds to zero while retaining the remaining pixels.
- `mask`: A mask image applied to the binarization operation. The mask should be a binary image, with the same dimensions as the target image.

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.binary(thresholds[, invert=False[, zero=False[, mask=None]]])
```

#### invert

**Description**

Quickly inverts the pixel values in a binary image, converting 0 (black) to 1 (white), and 1 (white) to 0 (black).

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.invert()
```

#### b_and

**Description**

Performs a bitwise AND operation on two images.

- `image`: Can be an image object, the path to an uncompressed image file (bmp/pgm/ppm), or a scalar value. A scalar value can be an RGB888 tuple or a base pixel value for a grayscale image (for example, an 8-bit grayscale value).
- `mask`: A mask image used to limit the operation. The mask should be a binary image, with the same dimensions as the target image.

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.b_and(image[, mask=None])
```

#### b_nand

**Description**

Performs a bitwise NAND operation on two images.

The other arguments are the same as for `b_and`.

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.b_nand(image[, mask=None])
```

#### b_or

**Description**

Performs a bitwise OR operation on two images.

The other arguments are the same as for `b_and`.

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.b_or(image[, mask=None])
```

#### b_nor

**Description**

Performs a bitwise NOR operation on two images.

The other arguments are the same as for `b_and`.

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.b_nor(image[, mask=None])
```

#### b_xor

**Description**

Performs a bitwise XOR operation on two images.

The other arguments are the same as for `b_and`.

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.b_xor(image[, mask=None])
```

#### b_xnor

**Description**

Performs a bitwise XNOR operation on two images.

The other arguments are the same as for `b_and`.

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.b_xnor(image[, mask=None])
```

#### erode

**Description**

Performs erosion by removing pixels from the edges of segmented regions.

- `size`: Defines the convolution kernel size for the erosion operation as `((size*2)+1)x((size*2)+1)`.
- `threshold`: If unspecified, performs a standard erosion operation; if specified, pixels are eroded based on whether the sum of neighboring pixels is less than the threshold.

Returns an image object so that subsequent methods can be called through chaining.

**Syntax**

```python
image.erode(size[, threshold[, mask=None]])
```

#### dilate

**Description**

Performs dilation by adding pixels to the edges of segmented regions.

The other arguments are the same as for `erode`.

Returns an image object so that subsequent methods can be called through chaining.

**Syntax**

```python
image.dilate(size[, threshold[, mask=None]])
```

#### open

**Description**

Performs erosion followed by dilation on the image. For details, see the `erode()` and `dilate()` methods.

Returns an image object so that subsequent methods can be called through chaining.

**Syntax**

```python
image.open(size[, threshold[, mask=None]])
```

#### close

**Description**

Performs dilation followed by erosion on the image. For details, see the `erode()` and `dilate()` methods.

Returns an image object so that subsequent methods can be called through chaining.

**Syntax**

```python
image.close(size[, threshold[, mask=None]])
```

#### top_hat

**Description**

This function returns the difference between the original image and the image after performing the `image.open()` operation.

- `size`: Defines the convolution kernel size for the operation as `((size*2)+1)x((size*2)+1)`.
- `threshold`: Controls the intensity of the operation. If unspecified, the standard operation is performed by default.
- `mask`: A pixel-level mask image. The mask should be a binary image (black and white pixels), and its dimensions should match the target image. Only pixels that are white in the mask are operated on.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.top_hat(size[, threshold[, mask=None]])
```

#### black_hat

**Description**

This function returns the difference between the original image and the image after performing the `image.close()` operation.

- `size`: Defines the convolution kernel size for the operation as `((size*2)+1)x((size*2)+1)`.
- `threshold`: Controls the intensity of the operation. If unspecified, the standard operation is performed by default.
- `mask`: A pixel-level mask image. The mask should be a binary image, and its dimensions need to match the target image. Only pixels that are white in the mask are operated on.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.black_hat(size[, threshold[, mask=None]])
```

#### negate

**Description**

Quickly inverts all pixel values in the image by numerically inverting the pixels of each color channel (for example: `255 - pixel`).

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.negate()
```

#### replace

**Description**

This function replaces the current image with the specified image.

- `image`: Can be an image object, the path to an uncompressed image file (bmp/pgm/ppm), or a scalar value. A scalar value can be an RGB888 tuple or a base pixel value (for example, an 8-bit grayscale value for a grayscale image).
- `hmirror`: If True, horizontally mirrors the replacement image.
- `vflip`: If True, vertically flips the replacement image.
- `mask`: A pixel-level mask image. The mask should be a binary image, and its dimensions need to match the target image. Only pixels that are white in the mask are modified.

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.replace(image[, hmirror=False[, vflip=False[, mask=None]]])
```

#### add

**Description**

Performs pixel-wise addition on two images.

- `image`: Can be an image object, the path to an uncompressed image file (bmp/pgm/ppm), or a scalar value. A scalar value can be an RGB888 tuple or a base pixel value (for example, an 8-bit grayscale value for a grayscale image).
- `mask`: A pixel-level mask image. The mask should be a binary image, and its dimensions should match the target image. Only pixels that are white in the mask are modified.

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.add(image[, mask=None])
```

#### sub

**Description**

Performs pixel-wise subtraction on two images.

- `image`: Can be an image object, the path to an uncompressed image file (bmp/pgm/ppm), or a scalar value. A scalar value can be an RGB888 tuple or a base pixel value (for example, an 8-bit grayscale value for a grayscale image).
- `reverse`: If True, reverses the order of the subtraction, changing `this_image - image` to `image - this_image`.
- `mask`: A pixel-level mask image. The mask should be a binary image, and its dimensions should match the target image. Only pixels that are white in the mask are modified.

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.sub(image[, reverse=False[, mask=None]])
```

#### mul

**Description**

Performs pixel-wise multiplication on two images.

- `image`: Can be an image object, the path to an uncompressed image file (bmp/pgm/ppm), or a scalar value. A scalar value can be an RGB888 tuple or a base pixel value (for example, an 8-bit grayscale value for a grayscale image).
- `invert`: If True, the multiplication operation changes from `a * b` to `1 / ((1 / a) * (1 / b))`, which brightens the image instead of darkening it (similar to a "screen blend" effect).
- `mask`: A pixel-level mask image. The mask should be a binary image, and its dimensions should match the target image. Only pixels that are white in the mask are modified.

Returns an image object so that subsequent methods can be called through chaining.

This method does not support compressed images or Bayer-format images.

**Syntax**

```python
image.mul(image[, invert=False[, mask=None]])
```

#### div

**Description**

Performs pixel-wise division of the current image by another image.

The `image` argument can be an image object, the path to an uncompressed image file (bmp/pgm/ppm formats are supported), or a scalar value. For scalar values, an RGB888 tuple or base pixel value is supported (for example, a grayscale value for an 8-bit grayscale image, or a byte-swapped RGB565 value for an RGB image).

Setting `invert=True` reverses the order of the division from `a/b` to `b/a`.

`mask` is a mask image used for pixel-level operations. The mask image should be a black-and-white image, and its dimensions must match the current image. Only pixels set to white in the mask are modified.

Returns the modified image object, allowing other methods to be called through the dot operator.

Compressed images and Bayer-format images are not supported.

**Syntax**

```python
image.div(image[, invert=False[, mask=None]])
```

#### min

**Description**

Replaces the pixels in the current image with the pixel-wise minimum of two images.

The `image` argument can be an image object, the path to an uncompressed image file (bmp/pgm/ppm formats are supported), or a scalar value. For scalar values, an RGB888 tuple or base pixel value is supported (such as a grayscale value for an 8-bit grayscale image, or a byte-swapped RGB565 value for an RGB image).

`mask` is a pixel-level mask image used for drawing operations. It must be a black-and-white image, and its size must match the current image. Only the regions corresponding to white pixels in the mask are modified.

Returns a new image object so that other methods can be called subsequently.

Compressed images and Bayer-format images are not supported.

This method is not available on OpenMV4.

**Syntax**

```python
image.min(image[, mask=None])
```

#### max

**Description**

Replaces the pixels in the current image with the pixel-wise maximum of two images.

The `image` argument can be an image object, the path to an uncompressed image file (bmp/pgm/ppm formats are supported), or a scalar value. For scalar values, an RGB888 tuple or base pixel value is supported (such as a grayscale value for an 8-bit grayscale image, or a byte-swapped RGB565 value for an RGB image).

`mask` is a pixel-level mask image used for drawing operations. It must be a black-and-white image, and its size must match the current image. Only the regions corresponding to white pixels in the mask are modified.

Returns a new image object so that other methods can be called subsequently.

Compressed images and Bayer-format images are not supported.

**Syntax**

```python
image.max(image[, mask=None])
```

#### difference

**Description**

Takes the absolute difference of the pixel values of two images. The pixel value of each color channel is updated as follows: `ABS(this.pixel - image.pixel)`.

The `image` argument can be an image object, the path to an uncompressed image file (bmp/pgm/ppm formats are supported), or a scalar value. For scalar values, an RGB888 tuple or base pixel value is supported (such as a grayscale value for an 8-bit grayscale image, or a byte-swapped RGB565 value for an RGB image).

`mask` is a pixel-level mask image used for drawing operations. It must be a black-and-white image, and its size must match the current image. Only the regions corresponding to white pixels in the mask are modified.

Returns the modified image object, allowing other methods to be called subsequently.

Compressed images and Bayer-format images are not supported.

**Syntax**

```python
image.difference(image[, mask=None])
```

#### blend

**Description**

Blends another image with the current image.

The `image` argument can be an image object, the path to an uncompressed image file (bmp/pgm/ppm formats are supported), or a scalar value. For scalar values, an RGB888 tuple or base pixel value is supported (such as a grayscale value for an 8-bit grayscale image, or a byte-swapped RGB565 value for an RGB image).

`alpha` controls the blending ratio, with a range from 0 to 256. Values closer to 0 produce a higher degree of blending, while values closer to 256 have the opposite effect.

`mask` is a mask image used for pixel-level operations. It must be a black-and-white image, and its size must match the current image. Only the regions corresponding to white pixels in the mask are modified.

Returns the blended image object, allowing other methods to be called subsequently.

Compressed images and Bayer-format images are not supported.

**Syntax**

```python
image.blend(image[, alpha=128[, mask=None]])
```

#### histeq

**Description**

Performs histogram equalization on the image to normalize the image's contrast and brightness.

If `adaptive=True`, the adaptive histogram equalization method is enabled. It generally produces better results than the non-adaptive method, but is slower.

`clip_limit` controls the contrast of adaptive histogram equalization. Smaller values (such as 10) can produce an image with limited contrast.

`mask` is a mask image used for pixel-level operations. It must be a black-and-white image, and its size must match the current image. Only the regions corresponding to white pixels in the mask are modified.

Returns the processed image object, allowing other methods to be called subsequently.

Compressed images and Bayer-format images are not supported.

**Syntax**

```python
image.histeq([adaptive=False[, clip_limit=-1[, mask=None]]])
```

#### mean

**Description**

Performs standard mean blurring on the image using a box filter.

`size` specifies the filter size. The value can be 1 (for a 3x3 kernel), 2 (for a 5x5 kernel), or larger.

To apply adaptive thresholding to the filter output, set `threshold=True` to binarize the target pixels according to the brightness of neighboring pixels. A negative `offset` causes more pixels to be set to 1, while a positive value sets only the pixels with the strongest contrast to 1. Set `invert=True` to invert the output binary image.

`mask` is a mask image used for pixel-level operations. It must be a black-and-white image, and its size must match the current image. Only the regions corresponding to white pixels in the mask are modified.

Returns the blurred image object, allowing other methods to be called subsequently.

Compressed images and Bayer-format images are not supported.

**Syntax**

```python
image.mean(size[, threshold=False[, offset=0[, invert=False[, mask=None]]]])
```

#### median

**Description**

Applies median filtering to the image. This filter smooths the image while preserving edge details, but is slower.

`size` specifies the filter size. The value can be 1 (for a 3x3 kernel), 2 (for a 5x5 kernel), or larger.

The `percentile` argument controls the percentile of the selected pixels. By default, the middle value (the 50th percentile) is selected. Setting `percentile` to 0 implements min filtering, while setting it to 1 implements max filtering.

To apply adaptive thresholding to the filter result, pass `threshold=True`. The `offset` and `invert` arguments control the output of the binarization operation.

`mask` is a mask image used for pixel-level operations. It must be a black-and-white image, and its size must match the current image. Only the regions corresponding to white pixels in the mask are modified.

Returns the filtered image object.

Compressed images and Bayer-format images are not supported.

**Syntax**

```python
image.median(size, percentile=0.5[, threshold=False[, offset=0[, invert=False[, mask=None]]]])
```

#### mode

**Description**

Applies mode filtering to the image, replacing each pixel with the mode of its neighboring pixels. This method works well on grayscale images, but due to its nonlinear nature, it may produce artifacts at the edges of RGB images.

**Syntax**

```python
image.mode(size[, threshold=False, offset=0, invert=False, mask])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `size` | Kernel size, which can be 1 (3x3 kernel) or 2 (5x5 kernel) |
| `threshold` | If set to `True`, enables adaptive threshold processing and adjusts pixel values (setting them to 1 or 0) according to the brightness of surrounding pixels |
| `offset` | A negative value increases the number of pixels set to 1, while a positive value limits it to setting only the pixels with the strongest contrast to 1 |
| `invert` | Set to `True` to invert the output binary image result |
| `mask` | A pixel-level mask image used for drawing operations. The mask image must contain only black or white pixels, and its dimensions must match the image being processed. Only pixels set in the mask are modified |

**Return Value**

Returns an image object so that other methods can be called subsequently.

**Notes**

Compressed images and Bayer images are not supported.

#### midpoint

**Description**

Applies midpoint filtering to the image, calculating the midpoint value ((max-min)/2) for each pixel neighborhood.

**Syntax**

```python
image.midpoint(size[, bias=0.5, threshold=False, offset=0, invert=False, mask])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `size` | Kernel size, which can be 1 (3x3 kernel), 2 (5x5 kernel), or higher |
| `bias` | Controls the minimum/maximum degree of image blending. A value of 0 performs only min filtering, 1 performs only max filtering, and a value between 0 and 1 enables blended filtering |
| `threshold` | If set to `True`, enables adaptive threshold processing and adjusts pixel values (setting them to 1 or 0) according to the brightness of surrounding pixels |
| `offset` | A negative value increases the number of pixels set to 1, while a positive value limits it to setting only the pixels with the strongest contrast to 1 |
| `invert` | Set to `True` to invert the output binary image result |
| `mask` | A pixel-level mask image used for drawing operations. The mask image must contain only black or white pixels, and its dimensions must match the image being processed. Only pixels set in the mask are modified |

**Return Value**

Returns an image object so that other methods can be called subsequently.

**Notes**

Compressed images and Bayer images are not supported.

#### morph

**Description**

Performs a general convolution on the image using the specified convolution kernel.

**Syntax**

```python
image.morph(size, kernel, mul=Auto, add=0)
```

**Parameters**

- **size**: Kernel size, controlled as `((size*2)+1)x((size*2)+1)` pixels.
- **kernel**: The kernel used for convolution. It can be a tuple or a list with values in the range [-128:127].
- **mul**: The number multiplied by the convolution result. If not set, a default value is used to prevent scaling of the convolution output.
- **add**: The value added to the convolution result of each pixel.

`mul` can be used for global contrast adjustment, and `add` can be used for global brightness adjustment.

**Return Value**

Returns an image object so that other methods can be called subsequently.

**Notes**

Compressed images and Bayer images are not supported.

#### gaussian

**Description**

Convolves the image with a Gaussian kernel to smooth it.

**Syntax**

```python
image.gaussian(size[, unsharp=False[, mul[, add=0[, threshold=False[, offset=0[, invert=False[, mask=None]]]]]]])
```

**Parameters**

- **size**: Kernel size, which can be 1 (3x3 kernel), 2 (5x5 kernel), or higher.
- **unsharp**: If set to `True`, performs an unsharp mask operation to enhance the sharpness of image edges.
- **mul**: The number multiplied by the convolution result. If not set, a default value is used to prevent scaling of the convolution output.
- **add**: The value added to the convolution result of each pixel.

`mul` can be used for global contrast adjustment, and `add` can be used for global brightness adjustment.

**Return Value**

Returns an image object so that other methods can be called subsequently.

**Notes**

Compressed images and Bayer images are not supported.

#### laplacian

**Description**

Convolves the image with a Laplacian kernel for edge detection.

**Syntax**

```python
image.laplacian(size[, sharpen=False[, mul[, add=0[, threshold=False[, offset=0[, invert=False[, mask=None]]]]]]])
```

**Parameters**

- **size**: Kernel size, which can be 1 (3x3 kernel), 2 (5x5 kernel), or higher.
- **sharpen**: If set to `True`, sharpens the image instead of only outputting an edge image without thresholding.
- **mul**: The number multiplied by the convolution result. If not set, a default value is used to prevent scaling of the convolution output.
- **add**: The value added to the convolution result of each pixel.

`mul` can be used for global contrast adjustment, and `add` can be used for global brightness adjustment.

**Return Value**

Returns an image object so that other methods can be called subsequently.

**Notes**

Compressed images and Bayer images are not supported.

#### bilateral

**Description**

Convolves the image with a bilateral filter, smoothing the image while preserving edge features.

**Syntax**

```python
image.bilateral(size[, color_sigma=0.1[, space_sigma=1[, threshold=False[, offset=0[, invert=False[, mask=None]]]]]])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `size` | Kernel size, which can be 1 (3x3 kernel), 2 (5x5 kernel), or higher |
| `color_sigma` | Controls how closely the bilateral filter matches colors. Increasing this value increases color blurring |
| `space_sigma` | Controls the degree of spatial pixel blurring. Increasing this value increases pixel blurring |

**Return Value**

Returns an image object so that other methods can be called subsequently.

**Notes**

Compressed images and Bayer images are not supported.

#### cartoon

**Description**

Processes the image using the Flood-Fill algorithm, causing all pixel regions in the image to be filled and effectively removing texture.

**Syntax**

```python
image.cartoon(size[, seed_threshold=0.05[, floating_threshold=0.05[, mask=None]]])
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `size` | Controls the size of the fill region |
| `seed_threshold` | Controls the difference between pixels in the fill region and the original seed pixel |
| `floating_threshold` | Controls the difference between pixels in the fill region and neighboring pixels |

**Return Value**

Returns an image object so that other methods can be called subsequently.

**Notes**

Compressed images and Bayer images are not supported.

#### remove_shadows

**Description**

Removes shadows from the current image.

- If the current image does not have a "shadowless" version, the method attempts to remove shadows from the image and is suitable for removing shadows from flat, uniform backgrounds.
- If the current image has a "shadowless" version, this method removes shadows based on the "true source" background image while retaining non-shadow pixels, making it easier to add new objects.

**Syntax**

```python
image.remove_shadows([image])
```

**Return Value**

Returns an image object so that other methods can be called subsequently.

**Notes**

Only RGB565 images are supported.

#### chrominvar

**Description**

Removes illumination effects from the image, retaining only color gradients. This method is fast but somewhat sensitive to shadows.

**Syntax**

```python
image.chrominvar()
```

**Return Value**

Returns an image object so that other methods can be called subsequently.

**Notes**

Only RGB565 images are supported.

#### illuminvar

**Description**

Removes illumination effects from the image, retaining only color gradients. This method is slow but insensitive to shadows.

**Syntax**

```python
image.illuminvar()
```

**Return Value**

Returns an image object so that other methods can be called subsequently.

**Notes**

Only RGB565 images are supported.

#### linpolar

**Description**

This method reprojects the image from Cartesian coordinates to linear polar coordinates.

- **Arguments**:
  - `reverse`: A boolean value, defaulting to `False`. If set to `True`, the image is reprojected in the opposite direction.

Reprojection to linear polar coordinates converts the rotation of the image into a translation in the x direction.

**Syntax**

```python
image.linpolar([reverse=False])
```

**Notes**

This feature does not support compressed images.

#### logpolar

**Description**

This method reprojects the image from Cartesian coordinates to log-polar coordinates.

- **Arguments**:
  - `reverse`: A boolean value, defaulting to `False`. If set to `True`, the image is reprojected in the opposite direction.

Reprojection to log-polar coordinates converts the rotation of the image into a translation in the x direction and a scaling in the y direction.

**Syntax**

```python
image.logpolar([reverse=False])
```

**Notes**

This feature does not support compressed images.

#### lens_corr

**Description**

This method performs lens distortion correction to eliminate the fisheye effect caused by the lens.

- **Arguments**:
  - `strength`: A floating-point number that determines the degree to which the fisheye effect is removed. The default is 1.8, and users can adjust it according to the appearance of the image.
  - `zoom`: A floating-point number used to scale the image. The default is 1.0.

This method returns an image object so that users can continue to call other methods.

**Syntax**

```python
image.lens_corr([strength=1.8[, zoom=1.0]])
```

**Notes**

This feature does not support compressed images or Bayer images.

#### rotation_corr

**Description**

Corrects perspective issues in the image by performing a 3D rotation of the framebuffer.

- **Arguments**:
  - `x_rotation`: The angle by which the image rotates around the x axis (up and down).
  - `y_rotation`: The angle by which the image rotates around the y axis (left and right).
  - `z_rotation`: The angle by which the image rotates around the z axis (adjusting the orientation of the image).
  - `x_translation`: The number of units the image moves along the x axis after rotation, measured in units of 3D space.
  - `y_translation`: The number of units the image moves along the y axis after rotation, measured in units of 3D space.
  - `zoom`: The image scaling factor. The default is 1.0.
  - `fov`: The field of view used for 2D->3D projection. When this value is close to 0, the image is infinitely far from the viewport; when it is close to 180, the image is within the viewport. Changing this value is generally not recommended, but it can be adjusted to change the 2D->3D mapping effect.
  - `corners`: A list containing four `(x, y)` tuples that represent the four corner points used to create a four-point correspondence homography, mapping the first corner point to (0,0), the second to (image_width-1, 0), the third to (image_width-1, image_height-1), and the fourth to (0, image_height-1). This argument allows users to perform bird's-eye-view transformations using `rotation_corr`.

This method returns an image object so that users can continue to call other methods.

**Syntax**

```python
img.rotation_corr([x_rotation=0.0[, y_rotation=0.0[, z_rotation=0.0[, x_translation=0.0[, y_translation=0.0[, zoom=1.0[, fov=60.0[, corners]]]]]]]])
```

**Notes**

This feature does not support compressed images or Bayer images.

#### get_similarity

**Description**

This method returns a "similarity" object that uses the SSIM algorithm to describe the similarity between two images based on comparisons of 8x8 pixel patches.

- **Arguments**:
  - `image`: Can be an image object, the path to an uncompressed image file (bmp/pgm/ppm), or a scalar value. For scalar values, an RGB888 tuple or base pixel value can be used (such as an 8-bit grayscale value for a grayscale image or a byte-swapped RGB565 value for an RGB image).

**Syntax**

```python
image.get_similarity(image)
```

**Notes**

This feature does not support compressed images or Bayer images.

#### get_histogram

**Description**

This method performs normalized histogram operations on all color channels within the ROI and returns a histogram object. For details about the histogram object, refer to the corresponding documentation. This method can also be called using `image.get_hist` or `image.histogram`.

- **Arguments**:
  - `thresholds`: A list of tuples defining the color ranges to track. For grayscale images, each tuple must contain two values (minimum and maximum grayscale values); for RGB565 images, each tuple must contain six values (l_lo, l_hi, a_lo, a_hi, b_lo, b_hi).
  - `invert`: A boolean value, defaulting to `False`. If set to `True`, reverses the threshold operation, causing pixels to match outside the known color ranges.
  - `roi`: The rectangular tuple `(x, y, w, h)` defining the region of interest. If unspecified, the entire image is used.
  - `bins`: The number of bins used for grayscale images or for each channel of RGB565 images.

**Syntax**

```python
image.get_histogram([thresholds[, invert=False[, roi[, bins[, l_bins[, a_bins[, b_bins]]]]]]])
```

**Notes**

This feature does not support compressed images or Bayer images.

#### get_statistics

**Description**

This method calculates the mean, median, mode, standard deviation, minimum, maximum, lower quartile, and upper quartile of each color channel within the ROI, and returns a data object.

- **Arguments**:
  - `thresholds`: A list of tuples defining the color ranges to track. For grayscale images, each tuple must contain two values (minimum and maximum grayscale values); for RGB565 images, each tuple must contain six values (l_lo, l_hi, a_lo, a_hi, b_lo, b_hi).
  - `invert`: A boolean value, defaulting to `False`. If set to `True`, reverses the threshold operation, causing pixels to match outside the known color ranges.
  - `roi`: The rectangular tuple `(x, y, w, h)` defining the region of interest. If unspecified, the entire image is used.
  - `bins`: The number of bins used for grayscale images or for each channel of RGB565 images.

**Syntax**

```python
image.get_statistics([thresholds[, invert=False[, roi[, bins[, l_bins[, a_bins[, b_bins]]]]]]])
```

**Notes**

This feature does not support compressed images or Bayer images.

#### get_regression

**Description**

This method performs a linear regression calculation on all pixels in the image that meet the thresholds. The calculation uses the least squares method, which is fast but cannot handle outliers. If `robust` is set to `True`, the median of the slopes between pixels is calculated using the Theil index.

- **Arguments**:
  - `thresholds`: A list of tuples defining the color ranges to track.
  - `invert`: A boolean value, defaulting to `False`. If set to `True`, reverses the threshold operation.
  - `roi`: The rectangular tuple `(x, y, w, h)` defining the region of interest. If unspecified, the entire image is used.
  - `x_stride`: The number of x pixels skipped when calling the function.
  - `y_stride`: The number of y pixels skipped when calling the function.
  - `area_threshold`: If the bounding box region after regression is smaller than this value, `None` is returned.
  - `pixels_threshold`: If the number of pixels after regression is smaller than this value, `None` is returned.

This method returns an `image.line` object. For details, see the following blog post: [Linear Regression Line Following](https://openmv.io/blogs/news/linear-regression-line-following).

**Syntax**

```python
image.get_regression(thresholds[, invert=False[, roi[, x_stride=2[, y_stride=1[, area_threshold=10[, pixels_threshold=10[, robust=False]]]]]]])
```

**Notes**

This feature does not support compressed images or Bayer images.

#### find_blobs

**Description**

This function finds all blobs in an image and returns a list containing each blob object. For more information about `image.blob` objects, please refer to the relevant documentation.

The `thresholds` parameter must be a list of tuples in the form `[(lo, hi), (lo, hi), ...]`, defining the color ranges to track. For grayscale images, each tuple should contain two values: the minimum and maximum grayscale values. The function will only consider pixel regions that fall within these thresholds. For RGB565 images, each tuple requires six values `(l_lo, l_hi, a_lo, a_hi, b_lo, b_hi)`, corresponding to the minimum and maximum values of the L, A, and B channels in the LAB color space, respectively. The function automatically corrects cases where the minimum and maximum values are swapped. If a tuple contains more than six values, the remaining values will be ignored; if it contains fewer, the missing thresholds are assumed to cover the full range.

**Syntax**

```python
image.find_blobs(thresholds[, invert=False[, roi[, x_stride=2[, y_stride=1[, area_threshold=10[, pixels_threshold=10[, merge=False[, margin=0[, threshold_cb=None[, merge_cb=None]]]]]]]]]])
```

**Notes**

To obtain the thresholds for a target object, simply select (click and drag) the object to track in the IDE frame buffer, and the histogram will update in real time. Then, record the start and end positions of the color distribution in each histogram channel, and use these values as the low and high values for `thresholds`. It is recommended to manually determine the thresholds to avoid slight differences between the upper and lower quartiles.

You can also determine the color thresholds by going to “Tools” -> “Machine Vision” -> “Threshold Editor” in the OpenMV IDE and dragging the sliders through the GUI.

- The `invert` parameter is used to invert the threshold operation so that only pixels outside the known color range are matched.
- The `roi` parameter is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the rectangle of the entire image. The operation is limited to pixels within this region.
- `x_stride` is the number of x pixels to skip when looking for blobs. After a blob is found, the straight-line fill algorithm will process that region precisely. If the blobs are known to be large, increasing `x_stride` can improve lookup speed.
- `y_stride` is the number of y pixels to skip when looking for blobs. After a blob is found, the straight-line fill algorithm will process that region precisely. If the blobs are known to be large, increasing `y_stride` can improve lookup speed.
- `area_threshold` is used to filter out blobs whose bounding box area is smaller than this value.
- `pixels_threshold` is used to filter out blobs with fewer pixels than this value.
- If `merge` is `True`, all blobs that have not been filtered out will be merged, and their bounding rectangles overlap one another. `margin` can be used to increase or decrease the size of the blob bounding rectangles during the merge test. For example, two overlapping blobs with a margin of 1 will be merged.

Merged blobs can be used to track color codes. Each blob object has a `code` value, which is a bit vector. For example, if two color thresholds are entered in `image.find_blobs`, the code for the first threshold is 1, and the code for the second is 2 (the third code is 4, the fourth is 8, and so on). When blobs are merged, all their `code` values are combined using a logical OR to indicate the colors that produced them. This makes it possible to track two colors simultaneously; if both colors produce the same blob object, it may correspond to either color code.

When using strict color ranges, it may not be possible to fully track all pixels of the target object, in which case merging blobs should be considered. If you want to merge blobs but do not want blobs with different thresholds to be merged, call `image.find_blobs` twice separately.

- `threshold_cb` can be set to a callback function that is called after each blob has been threshold-filtered, to filter out specific blobs from the list of blobs to be merged. The callback function receives one argument: the blob object to be filtered. The callback function should return `True` to keep the blob, or `False` otherwise.
- `merge_cb` can be set to a callback function that is called between two blobs that are about to be merged, to control whether the merge is approved or prohibited. The callback function receives two arguments, namely the two blob objects to be merged. The callback function should return `True` to merge the blobs, or `False` otherwise.

**Notes**

This feature does not support compressed images and Bayer images.

#### find_lines

**Description**

This function uses the Hough transform to find all lines in an image and returns a list of `image.line` objects.

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the rectangle of the entire image. The operation is limited to pixels within this region.
- `x_stride` is the number of x pixels to skip during the Hough transform. If the lines are known to be long, `x_stride` can be increased.
- `y_stride` is the number of y pixels to skip during the Hough transform. If the lines are known to be long, `y_stride` can be increased.
- `threshold` controls which lines detected by the Hough transform are returned. Only lines greater than or equal to this threshold are returned. The appropriate threshold depends on the image content. Note that the magnitude of a line is the sum of the magnitudes of all the Sobel-filtered pixels that make up the line.
- `theta_margin` controls the merging of detected lines. Lines are merged if their angles are within the `theta_margin` range.
- `rho_margin` also controls the merging of detected lines. Lines are merged if their rho values are within the `rho_margin` range.

This method applies a Sobel filter to the image and uses its magnitude and gradient response to perform the Hough transform. No image preprocessing is required, although image cleanup and filtering will produce more stable results.

**Syntax**

```python
image.find_lines([roi[, x_stride=2[, y_stride=1[, threshold=1000[, theta_margin=25[, rho_margin=25]]]]]])
```

**Notes**

This feature does not support compressed images and Bayer images.

#### find_line_segments

**Description**

This function uses the Hough transform to find line segments in an image and returns a list of `image.line` objects.

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the rectangle of the entire image. The operation is limited to pixels within this region.
- `merge_distance` specifies the maximum pixel distance between two line segments. If the distance is less than this value, they are merged into one line segment.
- `max_theta_difference` is the maximum angle difference between two line segments to be merged.

This method uses the LSD library (also used by OpenCV) to find line segments in an image. Although it is slower, it is highly accurate, and line segments do not exhibit jumps.

**Syntax**

```python
image.find_line_segments([roi[, merge_distance=0[, max_theta_difference=15]]])
```

**Notes**

This feature does not support compressed images and Bayer images.

#### find_circles

**Description**

This function uses the Hough transform to find circles in an image and returns a list of `image.circle` objects.

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the rectangle of the entire image. The operation is limited to pixels within this region.
- `x_stride` is the number of x pixels to skip during the Hough transform. If the circles are known to be large, `x_stride` can be increased.
- `y_stride` is the number of y pixels to skip during the Hough transform. If the circles are known to be large, `y_stride` can be increased.
- `threshold` controls the size of detected circles, and only circles greater than or equal to this threshold are returned. The appropriate threshold depends on the image content. Note that the magnitude of a circle is the sum of the magnitudes of all the Sobel-filtered pixels

that make up the circle.

- `x_margin` is the maximum pixel deviation allowed when merging x coordinates.
- `y_margin` is the maximum pixel deviation allowed when merging y coordinates.
- `r_margin` is the maximum pixel deviation allowed when merging radii.

This method applies a Sobel filter to the image and uses its magnitude and gradient response to perform the Hough transform. No image preprocessing is required, although image cleanup and filtering will produce more stable results.

**Syntax**

```python
image.find_circles([roi[, x_stride=2[, y_stride=1[, threshold=2000[, x_margin=10[, y_margin=10[, r_margin=10]]]]]]])
```

**Notes**

This feature does not support compressed images and Bayer images.

#### find_rects

**Description**

This function uses the same quadrilateral detection algorithm as AprilTag to find rectangles in an image. The algorithm works best with rectangles that contrast sharply with the background. AprilTag quadrilateral detection can handle arbitrarily scaled, rotated, and clipped rectangles and returns a list containing `image.rect` objects.

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the entire image. The operation is limited to pixels within this region.

In the returned list of rectangles, rectangles whose edge magnitude (calculated by sliding the Sobel operator over all pixels on the rectangle edges and accumulating their values) is less than `threshold` will be filtered out. An appropriate `threshold` value depends on the specific application.

**Syntax**

```python
image.find_rects([roi=Auto, threshold=10000])
```

**Notes**

Compressed images and Bayer images are not supported.

#### find_qrcodes

**Description**

This function finds all QR codes within the specified ROI and returns a list containing `image.qrcode` objects. For more information, please refer to the relevant documentation for `image.qrcode` objects.

To ensure that this method works successfully, QR codes on the image must be as flat as possible. A flat QR code unaffected by lens distortion can be obtained by using the `sensor.set_windowing` function to zoom in at the center of the lens, using the `image.lens_corr` function to remove barrel distortion from the lens, or replacing the lens with one that has a narrower field of view. Some machine vision lenses do not produce barrel distortion, but they cost more than the standard lenses provided by OpenMV. These are distortion-free lenses.

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the entire image. The operation is limited to pixels within this region.

**Syntax**

```python
image.find_qrcodes([roi])
```

**Notes**

Compressed images and Bayer images are not supported.

#### find_apriltags

**Description**

This function finds all AprilTags within the specified ROI and returns a list containing `image.apriltag` objects. For more information, please refer to the relevant documentation for `image.apriltag` objects.

Compared with QR codes, AprilTags can be detected effectively at greater distances, under poorer lighting conditions, and in more distorted image environments. AprilTags can handle various image distortion problems that QR codes cannot. Therefore, AprilTags encode only a numeric ID as their payload.

In addition, AprilTags can be used for localization. Each `image.apriltag` object returns its three-dimensional position information and rotation angle. The position information is determined by `fx`, `fy`, `cx`, and `cy`, which represent the focal lengths and center point of the image in the X and Y directions, respectively.

> AprilTags can be created using the built-in tag generator tool in the OpenMV IDE. This tool can generate printable AprilTags in the 8.5"x11" format.

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the entire image. The operation is limited to pixels within this region.

- `families` is the bitmask of the tag families to decode, represented in logical OR form:
  - `image.TAG16H5`
  - `image.TAG25H7`
  - `image.TAG25H9`
  - `image.TAG36H10`
  - `image.TAG36H11`
  - `image.ARTOOLKIT`

The default is the most commonly used `image.TAG36H11` tag family. Note that enabling each tag family will slightly reduce the speed of `find_apriltags`.

- `fx` is the camera focal length in the X direction in pixels. For a standard OpenMV Cam, the value is \((2.8 / 3.984) \times 656\), calculated by dividing the focal length in millimeters by the length of the image sensor in the X direction and then multiplying by the number of pixels of the image sensor in the X direction (for the OV7725 image sensor).

- `fy` is the camera focal length in the Y direction in pixels. For a standard OpenMV Cam, the value is \((2.8 / 2.952) \times 488\), calculated by dividing the focal length in millimeters by the length of the image sensor in the Y direction and then multiplying by the number of pixels of the image sensor in the Y direction (for the OV7725 image sensor).

- `cx` is the center of the image, namely `image.width()/2`, rather than `roi.w()/2`.

- `cy` is the center of the image, namely `image.height()/2`, rather than `roi.h()/2`.

**Syntax**

```python
image.find_apriltags([roi[, families=image.TAG36H11[, fx[, fy[, cx[, cy]]]]]])
```

**Notes**

Compressed images and Bayer images are not supported.

#### find_datamatrices

**Description**

This function finds all data matrices within the specified ROI and returns a list containing `image.datamatrix` objects. For more information, please refer to the relevant documentation for `image.datamatrix` objects.

To ensure that this method works successfully, rectangular codes on the image must be as flat as possible. A flat rectangular code unaffected by lens distortion can be obtained by using the `sensor.set_windowing` function to zoom in at the center of the lens, using the `image.lens_corr` function to remove barrel distortion from the lens, or replacing the lens with one that has a narrower field of view. Some machine vision lenses do not produce barrel distortion, but they cost more than the standard lenses provided by OpenMV. These are distortion-free lenses.

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the entire image. The operation is limited to pixels within this region.

- `effort` controls the amount of computation time required to find rectangular code matches. The default value is 200, which is suitable for all use cases. However, you can increase the frame rate at the expense of the detection rate, or increase the detection rate at the expense of the frame rate. Note that no detection can be performed when `effort` is set below approximately 160; conversely, it can be set to any higher value, but the detection rate will not increase further if it is set above 240.

**Syntax**

```python
image.find_datamatrices([roi[, effort=200]])
```

**Notes**

Compressed images and Bayer images are not supported.

#### find_barcodes

**Description**

This function finds all one-dimensional barcodes within the specified ROI and returns a list containing `image.barcode` objects. For more information, please refer to the relevant documentation for `image.barcode` objects.

For best results, it is recommended to use a window that is 640 pixels long and 40/80/160 pixels wide. The lower the window's vertical extent, the faster it runs. Since a barcode is a linear one-dimensional image, it requires a higher resolution in one direction and may have a lower resolution in the other direction. Note that this function performs both horizontal and vertical scans, so you can use a window that is 40/80/160 pixels wide and 480 pixels long. Be sure to adjust the lens so that the barcode is located in the area where the focal length is sharpest. Blurred barcodes cannot be decoded.

This function supports all of the following one-dimensional barcodes:

- `image.EAN2`
- `image.EAN5`
- `image.EAN8`
- `image.UPCE`
- `image.ISBN10`
- `image.UPCA`
- `image.EAN13`
- `image.ISBN13`
- `image.I25`
- `image.DATABAR (RSS-14)`
- `image.DATABAR_EXP (RSS-Expanded)`
- `image.CODABAR`
- `image.CODE39`
- `image.PDF417`
- `image.CODE93`
- `image.CODE128`

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the entire image. The operation is limited to pixels within this region.

**Syntax**

```python
image.find_barcodes([roi])
```

**Notes**

Compressed images and Bayer images are not supported.

#### find_displacement

**Description**

This function finds the transformation offset of an image relative to a template. This method can be used to perform optical flow analysis. The result is an `image.displacement`

 object containing a displacement calculation based on phase correlation.

- `roi` is the rectangular region `(x, y, w, h)` to be processed. If not specified, it defaults to the entire image.

- `template_roi` is the template region `(x, y, w, h)` to be processed. If not specified, it defaults to the entire image.

`roi` and `template_roi` must have the same width and height, but their `x` and `y` coordinates may be located anywhere in the image. You can slide a smaller ROI over a larger image to obtain an optical flow gradient image.

`image.find_displacement` is typically used to calculate X/Y translation between two images. However, if `logpolar=True` is set, changes in rotation and scale will also be found. The same `image.displacement` object can provide both results.

**Syntax**

```python
image.find_displacement(template[, roi[, template_roi[, logpolar=False]]])
```

**Notes**

Compressed images and Bayer images are not supported.

**Notes**

Please use this method on images with equal length and width (for example, `sensor.B64X64`).

#### find_number

**Description**

This function detects digits in any 28x28 ROI in an image using a LENET-6 convolutional neural network (CNN) trained on the MINST dataset. It returns a tuple containing the detected digit (0-9) and the corresponding confidence (0-1).

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the entire image. The operation is limited to pixels within this region.

**Syntax**

```python
image.find_number(roi)
```

**Notes**

This method only supports grayscale images and is experimental. It may be removed in the future if any CNN trained on a PC using Caffe is run. This function was removed in the latest version (3.0.0) of the firmware.

#### classify_object

**Description**

This function performs object classification on the region of interest (ROI) of an image using a CIFAR-10 convolutional neural network (CNN), capable of recognizing categories such as airplanes, automobiles, birds, cats, deer, dogs, frogs, horses, ships, and trucks. This method automatically scales the input image to 32x32 pixels for CNN processing.

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the entire image. The operation is limited to pixels within this region.

**Syntax**

```python
image.classify_object(roi)
```

**Notes**

This method only supports images in RGB565 format.

**Notes**

This method is experimental and may be removed in the future if a CNN trained on a PC using Caffe is implemented.

#### find_template

**Description**

This function uses the normalized cross-correlation (NCC) algorithm to find the first location in the image that matches the template and returns the bounding box tuple `(x, y, w, h)` of the matching location; if no match is found, it returns `None`.

- `template` is a small image object that must be matched against the target image object. Note that both images must be grayscale images.

- `threshold` is a floating-point number (in the range 0.0 to 1.0). A smaller value can increase the detection rate but may also increase false positives; conversely, a higher value reduces the detection rate while also reducing false positives.

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the entire image. The operation is limited to pixels within this region.

- `step` is the number of pixels to skip when searching for the template, and skipping pixels can significantly increase the algorithm's running speed. This parameter applies to the algorithm in `SEARCH_EX` mode.

- `search` can be either `image.SEARCH_DS` or `image.SEARCH_EX`. The algorithm used by `image.SEARCH_DS` to search for the template is faster than `image.SEARCH_EX`, but it may fail to search successfully when the template is at the edge of the image. `image.SEARCH_EX` performs a more exhaustive search of the image, but runs more slowly than `image.SEARCH_DS`.

**Syntax**

```python
image.find_template(template, threshold[, roi[, step=2[, search=image.SEARCH_EX]]])
```

**Notes**

This method only supports grayscale images.

#### find_features

**Description**

This method searches an image for all regions matching a Haar Cascade model and returns a list of bounding box rectangle tuples `(x, y, w, h)` for those features. If no features are found, it returns an empty list.

- `cascade` is a Haar Cascade object. For details, please refer to `image.HaarCascade()`.

- `threshold` is a floating-point number (in the range 0.0 to 1.0). A smaller value can increase the detection rate but may also increase false positives; conversely, a higher value reduces the detection rate while also reducing false positives.

- `scale` is a floating-point number greater than 1.0. A higher scaling factor runs faster but provides relatively poorer image matching. The ideal value is between 1.35 and 1.5.

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the entire image. The operation is limited to pixels within this region.

**Syntax**

```python
image.find_features(cascade[, threshold=0.5[, scale=1.5[, roi]]])
```

**Notes**

This method only supports grayscale images.

#### find_eye

**Description**

This function searches for a pupil within the specified region of interest `(x, y, w, h)` and returns the pupil position tuple `(x, y)` in the image. If no pupil is found, it returns `(0, 0)`.

Before using this function, you must first search for a face using `image.find_features()` and the Haar operator `frontalface`, and then search for eyes on the face using `image.find_features()` and the Haar operator `find_eye`. Finally, call this method on each eye ROI returned by `image.find_features()` to obtain the pupil coordinates.

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the entire image. The operation is limited to pixels within this region.

**Syntax**

```python
image.find_eye(roi)
```

**Notes**

This method only supports grayscale images.

#### find_lbp

**Description**

This function extracts local binary pattern (LBP) keypoints from the specified ROI tuple `(x, y, w, h)`. You can use the `image.match_descriptor` function to compare two sets of keypoints and obtain a match distance.

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the entire image. The operation is limited to pixels within this region.

**Syntax**

```python
image.find_lbp(roi)
```

**Notes**

This method only supports grayscale images.

#### find_keypoints

**Description**

This function extracts ORB keypoints from the specified ROI tuple `(x, y, w, h)`. You can use the `image.match_descriptor` function to compare two sets of keypoints and obtain the matching regions. If no keypoints are found, it returns `None`.

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the entire image. The operation is limited to pixels within this region.

- `threshold` controls the number of keypoints extracted (in the range 0-255). For the default AGAST corner detector, this value should be set to approximately 20; for the FAST corner detector, it should be set to approximately 60 to 80. The lower the threshold, the more corners will be extracted.

- `normalized` is a Boolean value. If it is `True`, keypoint extraction is disabled at multiple resolutions. If you do not care about handling extended issues and want the algorithm to run faster, set it to `True`.

- `scale_factor` is a floating-point number greater than 1.0. A higher scaling factor runs faster but provides relatively poorer image matching. The ideal value is between 1.35 and 1.5.

- `max_keypoints` is the maximum number of keypoints that the keypoint object can hold. If the keypoint object is too large and causes memory issues, appropriately lower this value.

- `corner_detector` is the corner detector algorithm used to extract keypoints. The available values are `image.CORNER_FAST` and `image.CORNER_AGAST`. The FAST corner detector is faster but less accurate.

**Syntax**

```python
image.find_keypoints([roi[, threshold=20[, normalized=False[, scale_factor=1.5[, max_keypoints=100[, corner_detector=image.CORNER_AGAST]]]]]])
```

**Notes**

This method only supports grayscale images.

#### find_edges

**Description**

This function converts an image into a black-and-white image, retaining only the edges as white pixels.

- The available values for `edge_type` include:
  - `image.EDGE_SIMPLE` - A simple thresholded high-pass filter algorithm
  - `image.EDGE_CANNY` - The Canny edge detection algorithm

- `threshold` is a binary tuple containing the low and high thresholds. You can control the edge quality by adjusting this value. The default is `(100, 200)`.

**Syntax**

```python
image.find_edges(edge_type[, threshold])
```

**Notes**

This method only supports grayscale images.

#### find_hog

**Description**

This function replaces the pixels in the ROI using the HOG (Histogram of Oriented Gradients) algorithm.

- `roi` is a rectangular tuple `(x, y, w, h)` specifying the region of interest. If not specified, the ROI defaults to the entire image. The operation is limited to pixels within this region.

**Syntax**

```python
image.find_hog([roi[, size=8]])
```

**Notes**

This method only supports grayscale images.

#### draw_ellipse-2

```python
image.draw_ellipse(cx, cy, rx, ry, color, thickness=1)
```

The `draw_ellipse` function is used to draw an ellipse on an image.

- `cx, cy`: The coordinates of the center of the ellipse.
- `rx, ry`: The radii of the ellipse in the x-axis and y-axis

directions.

- `color`: The color of the ellipse.
- `thickness`: The thickness of the ellipse border (defaults to 1).

This function returns an image object so that you can call other methods using the `.` notation.

**Notes**

This method does not support compressed images and Bayer images.

**OpenMV Native API** Ported from `openmv`, with identical functionality. Users can refer to the native documentation for more API details.

### image Module Functions

#### rgb_to_lab

**Description**

Converts RGB888 to the LAB color space.

**Syntax**

```python
image.rgb_to_lab(rgb_tuple)
```

#### lab_to_rgb

**Description**

Converts the LAB color space to RGB888.

**Syntax**

```python
image.lab_to_rgb(lab_tuple)
```

#### rgb_to_grayscale

**Description**

Converts RGB888 to a grayscale value.

**Syntax**

```python
image.rgb_to_grayscale(rgb_tuple)
```

#### grayscale_to_rgb

**Description**

Converts a grayscale value to RGB888.

**Syntax**

```python
image.grayscale_to_rgb(g_value)
```

#### load_descriptor

**Description**

Loads a descriptor object from a file.

**Syntax**

```python
image.load_descriptor(path)
```

#### save_descriptor

**Description**

Saves a descriptor object to a file.

**Syntax**

```python
image.save_descriptor(path, descriptor)
```

#### match_descriptor

**Description**

Compares two descriptor objects and returns the matching result.

**Syntax**

```python
image.match_descriptor(descriptor0, descriptor1, threshold=70, filter_outliers=False)
```

### HaarCascade Class

The `HaarCascade` feature descriptor is used with the `image.find_features()` method and does not provide any directly callable methods.

#### Constructor

**Description**

This constructor loads a Haar Cascade from a Haar Cascade binary file (in a format suitable for OpenMV Cam). If you pass the string "frontalface" instead of a path, the constructor will load the built-in frontal face Haar Cascade. Similarly, you can pass "eye" to load the corresponding Haar Cascade. This method returns the loaded Haar Cascade object for subsequent use with `image.find_features()`.

The default value of `stages` is the number of stages in the Haar Cascade, but you can specify a lower value to speed up the feature detector, although this may increase the false-positive rate.

> You can create custom Haar Cascades suitable for OpenMV Cam. First, search Google for "Haar Cascade" to find out whether someone has already created an OpenCV Haar Cascade for the object you want to detect. If not, you may need to create one yourself (which requires considerable effort). For information on how to create a custom Haar Cascade, see the relevant documentation; for information on how to convert OpenCV Haar Cascades into a format readable by OpenMV Cam, refer to the corresponding script.

**Q: What is a Haar Cascade?**

**A:** A Haar Cascade is a series of contrast checks used to determine whether an object is present in an image. These contrast checks are divided into multiple stages, with the execution of each subsequent stage depending on the result of the previous stage. Although the contrast checks themselves are not complex—for example, checking whether the brightness at the center of an image is lower than the brightness at the edges—they are an efficient feature-detection tool. The initial stages perform broad checks, while subsequent stages focus on smaller regions.

**Q: How are Haar Cascades created?**

**A:** Haar Cascades are trained using an algorithm with image pairs containing positive and negative labels. For example, the algorithm is trained using hundreds of images containing cats (labeled as positive examples) and hundreds of images not containing cats (labeled as negative examples). The resulting model is the Haar Cascade used to detect cats.

**Syntax**

```python
class image.HaarCascade(path[, stages=Auto])
```

### Class Similarity

Similarity objects are returned by the `image.get_similarity` function.

#### Constructor

**Description**

Create this object by calling the `image.get_similarity()` function.

**Syntax**

```python
class image.similarity
```

#### mean

**Description**

This function returns the mean of the structural similarity difference for 8x8 pixel blocks, with a range of [-1, +1], where -1 means completely different and +1 means completely identical. You can also obtain this value directly through index [0].

**Syntax**

```python
similarity.mean()
```

#### stdev

**Description**

This function returns the standard deviation of the structural similarity difference for 8x8 pixel blocks. You can also obtain this value through index [1].

**Syntax**

```python
similarity.stdev()
```

#### min

**Description**

This function returns the minimum of the structural similarity difference for 8x8 pixel blocks, with a range of [-1, +1], where -1 means completely different and +1 means completely identical. You can also obtain this value through index [2].

> By examining this value, you can quickly determine whether there is a significant difference in any 8x8 pixel block between two images, that is, whether the value is much lower than +1.

**Syntax**

```python
similarity.min()
```

#### max

**Description**

This function returns the maximum of the structural similarity difference for 8x8 pixel blocks, with a range of [-1, +1], where -1 means completely different and +1 means completely identical. You can also obtain this value through index [3].

> By examining this value, you can quickly determine whether any 8x8 pixel block between two images is completely identical, that is, whether the value is much greater than -1.

**Syntax**

```python
similarity.max()
```

### Histogram class

The histogram object is returned by the `image.get_histogram` method. A grayscale histogram contains multiple normalized binary channels whose sum is 1. An RGB565-format histogram has three binary channels, which are likewise normalized to ensure that their sum is 1.

#### Constructor

**Description**

Create this object by calling the `image.get_histogram()` function.

**Syntax**

```python
class image.histogram
```

#### bins

**Description**

Returns a list of floating-point values for the grayscale histogram. You can also access this value by index [0].

**Syntax**

```python
histogram.bins()
```

#### l_bins

**Description**

Returns a list of floating-point values for the L channel of LAB in an RGB565-format histogram. You can access this value by index [0].

**Syntax**

```python
histogram.l_bins()
```

#### a_bins

**Description**

Returns a list of floating-point values for the A channel of LAB in an RGB565-format histogram. You can access this value by index [1].

**Syntax**

```python
histogram.a_bins()
```

#### b_bins

**Description**

Returns a list of floating-point values for the B channel of LAB in an RGB565-format histogram. You can access this value by index [2].

**Syntax**

```python
histogram.b_bins()
```

#### get_percentile

**Description**

Calculates the cumulative distribution function (CDF) of the histogram channels and returns the histogram value corresponding to the specified percentile (0.0 - 1.0).

For example, if 0.1 is passed in, this method will indicate which binary value causes the accumulator to exceed 0.1 during the accumulation process. In the absence of outlier effects interfering with adaptive color-tracking results, this method is particularly effective for determining the minimum (0.1) and maximum (0.9) values of the color distribution.

**Syntax**

```python
histogram.get_percentile(percentile)
```

#### get_threshold

**Description**

Calculates the optimal threshold using the Otsu method to divide each channel of the histogram in two. This method returns an `image.threshold` object and is particularly useful for determining the optimal `image.binary()` threshold.

**Syntax**

```python
histogram.get_threshold()
```

#### get_statistics

**Description**

Calculates the mean, median, mode, standard deviation, minimum, maximum, lower quartile, and upper quartile of each color channel in the histogram, and returns a `statistics` object. You can also use `histogram.statistics()` and `histogram.get_stats()` as aliases for this method.

**Syntax**

```python
histogram.get_statistics()
```

### Percentile Class

The percentile value object is returned by the `histogram.get_percentile` method. A grayscale percentile value contains one channel and does not use the `l_*`, `a_*`, or `b_*` methods. An RGB565-format percentile value contains three channels and must use the `l_*`, `a_*`, and `b_*` methods.

#### Constructor

**Description**

Create this object by calling the `histogram.get_percentile()` function.

**Syntax**

```python
class image.percentile
```

#### value

**Description**

Returns the grayscale percentile value (with a range of 0–255).

You can also access this value by index [0].

**Syntax**

```python
percentile.value()
```

#### l_value

**Description**

Returns the percentile value of the LAB L channel in RGB565 format (with a range of 0–100).

You can also access this value by index [0].

**Syntax**

```python
percentile.l_value()
```

#### a_value

**Description**

Returns the percentile value of the LAB A channel in RGB565 format (with a range of -128 to 127).

You can also access this value by index [1].

**Syntax**

```python
percentile.a_value()
```

#### b_value

**Description**

Returns the percentile value of the LAB B channel in RGB565 format (with a range of -128 to 127).

You can also access this value by index [2].

**Syntax**

```python
percentile.b_value()
```

### Class Threshold

The threshold object is returned by the `histogram.get_threshold` method.

Grayscale images contain one channel and do not include the `l_*`, `a_*`, and `b_*` methods.

Thresholds in RGB565 format contain three channels and require the `l_*`, `a_*`, and `b_*` methods.

#### Constructor

**Description**

Create this object by calling the `histogram.get_threshold()` function.

**Syntax**

```python
class image.threshold
```

#### value

**Description**

Returns the threshold of a grayscale image (in the range from 0 to 255).

You can also obtain this value by indexing [0].

**Syntax**

```python
threshold.value()
```

#### l_value

**Description**

Returns the threshold of the L channel of LAB in RGB565 format (in the range from 0 to 100).

You can also obtain this value by indexing [0].

**Syntax**

```python
threshold.l_value()
```

#### a_value

**Description**

Returns the threshold of the A channel of LAB in RGB565 format (in the range from -128 to 127).

You can also obtain this value by indexing [1].

**Syntax**

```python
threshold.a_value()
```

#### b_value

**Description**

Returns the threshold of the B channel of LAB in RGB565 format (in the range from -128 to 127).

You can also obtain this value by indexing [2].

**Syntax**

```python
threshold.b_value()
```

### Class Statistics

The statistics object is returned by the `histogram.get_statistics` or `image.get_statistics` method.

Grayscale statistics contain one channel and do not use the `l_*`, `a_*`, or `b_*` methods.

RGB565-format statistics contain three channels and require the `l_*`, `a_*`, and `b_*` methods.

#### Constructor

**Description**

Create this object by calling the `histogram.get_statistics()` or `image.get_statistics()` function.

**Syntax**

```python
class image.statistics
```

##### mean

**Description**

Returns the grayscale mean (in the range 0-255, of type int).

You can also obtain this value by indexing with [0].

**Syntax**

```python
statistics.mean()
```

#### median

**Description**

Returns the grayscale median (range 0-255, type int).

You can also obtain this value via index [1].

**Syntax**

```python
statistics.median()
```

#### mode

**Description**

Returns the grayscale mode (range 0-255, type int).

You can also obtain this value via index [2].

**Syntax**

```python
statistics.mode()
```

#### stdev

**Description**

Returns the grayscale standard deviation (range 0-255, type int).

You can also obtain this value via index [3].

**Syntax**

```python
statistics.stdev()
```

#### min

**Description**

Returns the grayscale minimum value (range 0-255, type int).

You can also obtain this value via index [4].

**Syntax**

```python
statistics.min()
```

#### max

**Description**

Returns the grayscale maximum value (range 0-255, type int).

You can also obtain this value via index [5].

**Syntax**

```python
statistics.max()
```

#### lq

**Description**

Returns the grayscale lower quartile (range 0-255, type int).

You can also obtain this value via index [6].

**Syntax**

```python
statistics.lq()
```

#### uq

**Description**

Returns the grayscale upper quartile (range 0-255, type int).

You can also obtain this value via index [7].

**Syntax**

```python
statistics.uq()
```

#### l_mean

**Description**

Returns the mean of the L channel of LAB in RGB565 format (range 0-255, type int).

You can also obtain this value via index [0].

**Syntax**

```python
statistics.l_mean()
```

#### l_median

**Description**

Returns the median of the L channel of LAB in RGB565 format (range 0-255, type int).

You can also obtain this value via index [1].

**Syntax**

```python
statistics.l_median()
```

#### l_mode

**Description**

Returns the mode of the L channel of LAB in RGB565 format (range 0-255, type int).

You can also obtain this value via index [2].

**Syntax**

```python
statistics.l_mode()
```

#### l_stdev

**Description**

Returns the standard deviation of the L channel of LAB in RGB565 format

(range 0-255, type int).

You can also obtain this value via index [3].

**Syntax**

```python
statistics.l_stdev()
```

#### l_min

**Description**

Returns the minimum value of the L channel of LAB in RGB565 format (range 0-255, type int).

You can also obtain this value via index [4].

**Syntax**

```python
statistics.l_min()
```

#### l_max

**Description**

Returns the maximum value of the L channel of LAB in RGB565 format (range 0-255, type int).

You can also obtain this value via index [5].

**Syntax**

```python
statistics.l_max()
```

#### l_lq

**Description**

Returns the lower quartile of the L channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [6].

**Syntax**

```python
statistics.l_lq()
```

#### l_uq

**Description**

Returns the upper quartile of the L channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [7].

**Syntax**

```python
statistics.l_uq()
```

#### a_mean

**Description**

Returns the mean of the A channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [8].

**Syntax**

```python
statistics.a_mean()
```

#### a_median

**Description**

Returns the median of the A channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [9].

**Syntax**

```python
statistics.a_median()
```

#### a_mode

**Description**

Returns the mode of the A channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [10].

**Syntax**

```python
statistics.a_mode()
```

#### a_stdev

**Description**

Returns the standard deviation of the A channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [11].

**Syntax**

```python
statistics.a_stdev()
```

#### a_min

**Description**

Returns the minimum value of the A channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [12].

**Syntax**

```python
statistics.a_min()
```

#### a_max

**Description**

Returns the maximum value of the A channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [13].

**Syntax**

```python
statistics.a_max()
```

#### a_lq

**Description**

Returns the lower quartile of the A channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [14].

**Syntax**

```python
statistics.a_lq()
```

#### a_uq

**Description**

Returns the upper quartile of the A channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [15].

**Syntax**

```python
statistics.a_uq()
```

#### b_mean

**Description**

Returns the mean of the B channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [16].

**Syntax**

```python
statistics.b_mean()
```

#### b_median

**Description**

Returns the median of the B channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [17].

**Syntax**

```python
statistics.b_median()
```

#### b_mode

**Description**

Returns the mode of the B channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [18].

**Syntax**

```python
statistics.b_mode()
```

#### b_stdev

**Description**

Returns the standard deviation of the B channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [19].

**Syntax**

```python
statistics.b_stdev()
```

#### b_min

**Description**

Returns the minimum value of the B channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [20].

**Syntax**

```python
statistics.b_min()
```

#### b_max

**Description**

Returns the maximum value of the B channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [21].

**Syntax**

```python
statistics.b_max()
```

#### b_lq

**Description**

Returns the lower quartile of the B channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [22].

**Syntax**

```python
statistics.b_lq()
```

#### b_uq

**Description**

Returns the upper quartile of the B channel of LAB in RGB565 format, with a value range from 0 to 255 (type int). You can also obtain this value via index [23].

**Syntax**

```python
statistics.b_uq()
```

### Class Blob

The blob object is returned by the `image.find_blobs` method.

#### Constructor

**Description**

Call the `image.find_blobs()` function to create this object.

**Syntax**

```python
class image.blob
```

#### rect

**Description**

Returns a rectangle tuple (x, y, w, h) for other image processing methods, such as `image.draw_rectangle`, that draw the blob's bounding box on the image.

**Syntax**

```python
blob.rect()
```

#### x

**Description**

Returns the x coordinate of the blob's bounding box (type: int). You can also access this value via index [0].

**Syntax**

```python
blob.x()
```

#### y

**Description**

Returns the y coordinate of the blob's bounding box (type: int). You can also access this value via index [1].

**Syntax**

```python
blob.y()
```

#### w

**Description**

Returns the width of the blob's bounding box (type: int). You can also access this value via index [2].

**Syntax**

```python
blob.w()
```

#### h

**Description**

Returns the height of the blob's bounding box (type: int). You can also access this value via index [3].

**Syntax**

```python
blob.h()
```

#### pixels

**Description**

Returns the number of pixels belonging to the blob (type: int). You can also access this value via index [4].

**Syntax**

```python
blob.pixels()
```

#### cx

**Description**

Returns the x coordinate of the blob's center (type: int). You can also access this value via index [5].

**Syntax**

```python
blob.cx()
```

#### cy

**Description**

Returns the y coordinate of the blob's center (type: int). You can also access this value via index [6].

**Syntax**

```python
blob.cy()
```

#### rotation

**Description**

Returns the rotation angle of the blob (in radians). For blob-like objects such as pencils or pens, this value is between 0 and 180. If the blob is circular, this value is invalid; if the blob is completely asymmetric, the rotation angle ranges from 0 to 360 degrees. You can also access this value via index [7].

**Syntax**

```python
blob.rotation()
```

#### code

**Description**

Returns a 16-bit binary number with one bit for each color threshold, indicating the blob's properties. For example, if three color thresholds are found via `image.find_blobs`, the blob can be assigned to bits 0/1/2. Note that each blob can only have one bit set unless `merge=True` is specified when calling `image.find_blobs`. Therefore, multiple blobs with different color thresholds can be merged together. You can also use this method to track color codes by combining multiple thresholds. You can also access this value via index [8].

**Syntax**

```python
blob.code()
```

#### count

**Description**

Returns the number of multiple blobs merged into this blob. This number is greater than 1 only if `merge=True` is specified when calling `image.find_blobs`. You can also access this value via index [9].

**Syntax**

```python
blob.count()
```

#### area

**Description**

Returns the area of the border around the blob (calculated as w * h).

**Syntax**

```python
blob.area()
```

#### density

**Description**

Returns the density ratio of the blob, which represents the number of pixels within the blob's bounding box area. Generally, a lower density ratio indicates that the object is not well locked onto.

**Syntax**

```python
blob.density()
```

### Line Class

The line object is returned by the `image.find_lines`, `image.find_line_segments`, or `image.get_regression` methods.

#### Constructor

**Description**

Create this object by calling the `image.find_lines()`, `image.find_line_segments()`, or `image.get_regression()` function.

**Syntax**

```python
class image.line
```

#### line

**Description**

Returns a line tuple (x1, y1, x2, y2), used for image drawing and other image processing methods, such as `image.draw_line`.

**Syntax**

```python
line.line()
```

#### x1

**Description**

Returns the x-coordinate component of the first vertex (p1) of the line. You can also access this value by index [0].

**Syntax**

```python
line.x1()
```

#### y1

**Description**

Returns the y-coordinate component of the first vertex (p1) of the line. You can also access this value by index [1].

**Syntax**

```python
line.y1()
```

#### x2

**Description**

Returns the x-coordinate component of the second vertex (p2) of the line. You can also access this value by index [2].

**Syntax**

```python
line.x2()
```

#### y2

**Description**

Returns the y-coordinate component of the second vertex (p2) of the line. You can also access this value by index [3].

**Syntax**

```python
line.y2()
```

#### length

**Description**

Returns the length of the line, calculated as \(\sqrt{((x2-x1)^2) + ((y2-y1)^2)}\). You can also access this value by index [4].

**Syntax**

```python
line.length()
```

#### magnitude

**Description**

Returns the length of the line after the Hough transform. You can also access this value by index [5].

**Syntax**

```python
line.magnitude()
```

#### theta

**Description**

Returns the angle of the line after the Hough transform (range: 0-179 degrees). You can also access this value by index [7].

**Syntax**

```python
line.theta()
```

#### rho

**Description**

Returns the ρ value of the line after the Hough transform. You can also access this value by index [8].

**Syntax**

```python
line.rho()
```

### Class Circle

A circle object is returned by the `image.find_circles` method.

#### Constructor

**Description**

Create this object by calling the `image.find_circles()` function.

**Syntax**

```python
class image.circle
```

#### x

**Description**

Returns the x-coordinate of the circle's center. You can also obtain this value by index [0].

**Syntax**

```python
circle.x()
```

#### y

**Description**

Returns the y-coordinate of the circle's center. You can also obtain this value by index [1].

**Syntax**

```python
circle.y()
```

#### r

**Description**

Returns the radius of the circle. You can also obtain this value by index [2].

**Syntax**

```python
circle.r()
```

#### magnitude

**Description**

Returns the magnitude of the circle. You can also obtain this value by index [3].

**Syntax**

```python
circle.magnitude()
```

### class Rect

Rectangle objects are returned by the `image.find_rects` function.

#### Constructor

**Description**

Use the `image.find_rects()` function to create an instance of this object.

**Syntax**

```python
class image.rect
```

#### corners

**Description**

This method returns a list of tuples containing the four corners of the rectangle, with each tuple in the format (x, y). The four corners are usually ordered starting from the lower-left corner and proceeding counterclockwise.

**Syntax**

```python
rect.corners()
```

#### rect

**Description**

This method returns a rectangle tuple (x, y, w, h), which can be used as a bounding box in other image processing methods, such as `image.draw_rectangle`.

**Syntax**

```python
rect.rect()
```

#### x

**Description**

This method returns the x-coordinate of the upper-left corner of the rectangle. You can also obtain this value by index [0].

**Syntax**

```python
rect.x()
```

#### y

**Description**

This method returns the y-coordinate of the upper-left corner of the rectangle. You can also obtain this value by index [1].

**Syntax**

```python
rect.y()
```

#### w

**Description**

This method returns the width of the rectangle. You can also obtain this value by index [2].

**Syntax**

```python
rect.w()
```

#### h

**Description**

This method returns the height of the rectangle. You can also obtain this value by index [3].

**Syntax**

```python
rect.h()
```

#### magnitude

**Description**

This method returns the size of the rectangle. You can also obtain this value by index [4].

**Syntax**

```python
rect.magnitude()
```

### Class QRCode

The QR code object is returned by the `image.find_qrcodes` function.

#### Constructor

**Description**

Use the `image.find_qrcodes()` function to create this object.

**Syntax**

```python
class image.qrcode
```

#### corners

**Description**

This method returns a list of tuples containing the four corners of the QR code, with each tuple in the format (x, y). The corners are usually ordered clockwise, starting from the upper-left corner.

**Syntax**

```python
qrcode.corners()
```

#### rect

**Description**

This method returns a rectangle tuple (x, y, w, h), which can be used for the QR code bounding box in other image processing methods, such as `image.draw_rectangle`.

**Syntax**

```python
qrcode.rect()
```

#### x

**Description**

This method returns the x coordinate of the QR code bounding box (int). You can also obtain this value through index [0].

**Syntax**

```python
qrcode.x()
```

#### y

**Description**

This method returns the y coordinate of the QR code bounding box (int). You can also obtain this value through index [1].

**Syntax**

```python
qrcode.y()
```

#### w

**Description**

This method returns the width of the QR code bounding box (int). You can also obtain this value through index [2].

**Syntax**

```python
qrcode.w()
```

#### h

**Description**

This method returns the height of the QR code bounding box (int). You can also obtain this value through index [3].

**Syntax**

```python
qrcode.h()
```

#### payload

**Description**

This method returns the payload string of the QR code, such as a URL. You can also obtain this value through index [4].

**Syntax**

```python
qrcode.payload()
```

#### version

**Description**

This method returns the version number of the QR code (int). You can also obtain this value through index [5].

**Syntax**

```python
qrcode.version()
```

#### ecc_level

**Description**

This method returns the error correction level of the QR code (int). You can also obtain this value through index [6].

**Syntax**

```python
qrcode.ecc_level()
```

#### mask

**Description**

This method returns the mask of the QR code (int). You can also obtain this value through index [7].

**Syntax**

```python
qrcode.mask()
```

#### data_type

**Description**

This method returns the data type of the QR code. You can also obtain this value through index [8].

**Syntax**

```python
qrcode.data_type()
```

#### eci

**Description**

This method returns the ECI (Encoding Character Indicator) of the QR code, which is used to store the encoding of data bytes in the QR code. This value should be checked when processing QR codes containing non-standard ASCII text. You can also obtain this value through index [9].

**Syntax**

```python
qrcode.eci()
```

#### is_numeric

**Description**

Returns True if the data type of the QR code is numeric format.

**Syntax**

```python
qrcode.is_numeric()
```

#### is_alphanumeric

**Description**

Returns True if the data type of the QR code is alphanumeric format.

**Syntax**

```python
qrcode.is_alphanumeric()
```

#### is_binary

**Description**

Returns True if the data type of the QR code is binary format. To accurately handle all types of text, check whether `eci` is True to determine the text encoding of the data. It is usually standard ASCII, but it may be UTF-8 containing two-byte characters.

**Syntax**

```python
qrcode.is_binary()
```

#### is_kanji

**Description**

Returns True if the data type of the QR code is Japanese Kanji format. If the return value is True, you must decode the string yourself because each Japanese Kanji character is 10 bits, and MicroPython does not support parsing such text.

**Syntax**

```python
qrcode.is_kanji()
```

### AprilTag Class

An AprilTag object is returned by the `image.find_apriltags` function.

#### Constructor

**Description**

Use the `image.find_apriltags()` function to create this object.

**Syntax**

```python
class image.apriltag
```

#### corners

**Description**

This method returns a list of tuples containing the four corners of the AprilTag, with each tuple in the format (x, y). The four corners are usually ordered clockwise, starting from the upper-left corner.

**Syntax**

```python
apriltag.corners()
```

#### rect

**Description**

This method returns a rectangle tuple (x, y, w, h), which can be used for other image processing methods, such as the AprilTag bounding box in `image.draw_rectangle`.

**Syntax**

```python
apriltag.rect()
```

#### x

**Description**

This method returns the x coordinate of the AprilTag bounding box (int). You can also obtain this value through index [0].

**Syntax**

```python
apriltag.x()
```

#### y

**Description**

This method returns the y coordinate of the AprilTag bounding box (int). You can also obtain this value through index [1].

**Syntax**

```python
apriltag.y()
```

#### w

**Description**

This method returns the width of the AprilTag bounding box (int). You can also obtain this value through index [2].

**Syntax**

```python
apriltag.w()
```

#### h

**Description**

This method returns the height of the AprilTag bounding box (int). You can also obtain this value through index [3].

**Syntax**

```python
apriltag.h()
```

#### id

**Description**

This method returns the numeric ID of the AprilTag.

- TAG16H5 -> 0 to 29
- TAG25H7 -> 0 to 241
- TAG25H9 -> 0 to 34
- TAG36H10 -> 0 to 2319
- TAG36H11 -> 0 to 586
- ARTOOLKIT -> 0 to 511

You can also obtain this value through index [4].

**Syntax**

```python
apriltag.id()
```

#### family

**Description**

This method returns the numeric family of the AprilTag.

- image.TAG16H5
- image.TAG25H7
- image.TAG25H9
- image.TAG36H10
- image.TAG36H11
- image.ARTOOLKIT

You can also obtain this value through index [5].

**Syntax**

```python
apriltag.family()
```

#### cx

**Description**

This method returns the center x coordinate of the AprilTag (int). You can also obtain this value through index [6].

**Syntax**

```python
apriltag.cx()
```

#### cy

**Description**

This method returns the center y coordinate of the AprilTag (int). You can also obtain this value through index [7].

**Syntax**

```python
apriltag.cy()
```

#### rotation

**Description**

This method returns the rotation angle of the AprilTag in radians (int). You can also obtain this value through index [8].

**Syntax**

```python
apriltag.rotation()
```

#### decision_margin

**Description**

This method returns the decision margin of the AprilTag, indicating the confidence of the detection (float). You can also obtain this value through index [9].

**Syntax**

```python
aprilt

ag.decision_margin()
```

#### hamming

**Description**

This method returns the maximum acceptable Hamming distance for the AprilTag (that is, the acceptable number of bit errors). Specifically:

- TAG16H5: Up to 0 bit errors acceptable
- TAG25H7: Up to 1 bit error acceptable
- TAG25H9: Up to 3 bit errors acceptable
- TAG36H10: Up to 3 bit errors acceptable
- TAG36H11: Up to 4 bit errors acceptable
- ARTOOLKIT: Up to 0 bit errors acceptable

You can obtain this value through index [10].

**Syntax**

```python
apriltag.hamming()
```

#### goodness

**Description**

This method returns the color saturation of the AprilTag image, with a range from 0.0 to 1.0, where 1.0 indicates the best condition.

> This value is currently usually 0.0. In the future, we plan to enable a feature called “tag refinement” to support the detection of smaller AprilTags. However, this feature may currently reduce the frame rate to below 1 FPS.

You can obtain this value through index [11].

**Syntax**

```python
apriltag.goodness()
```

#### x_translation

**Description**

This method returns the displacement of the camera in the x direction, in unknown units.

This method is very useful for determining the position of an AprilTag away from the camera. However, factors such as the size of the AprilTag and the lens you use will affect what the x unit represents. For ease of use, we recommend using a lookup table to convert the output of this method into information suitable for your application.

**Syntax**

```python
apriltag.x_translation()
```

**Notes**

The direction here is from left to right.

You can obtain this value through index [12].

#### y_translation

**Description**

This method returns the displacement of the camera in the y direction, in unknown units.

This method is very useful for determining the position of an AprilTag away from the camera. However, factors such as the size of the AprilTag and the lens you use will affect what the y unit represents. For ease of use, we recommend using a lookup table to convert the output of this method into information suitable for your application.

**Syntax**

```python
apriltag.y_translation()
```

**Notes**

The direction here is from top to bottom.

You can obtain this value through index [13].

#### z_translation

**Description**

This method returns the displacement of the camera in the z direction, in unknown units.

This method is very useful for determining the position of an AprilTag away from the camera. However, factors such as the size of the AprilTag and the lens you use will affect what the z unit represents. For ease of use, we recommend using a lookup table to convert the output of this method into information suitable for your application.

**Syntax**

```python
apriltag.z_translation()
```

**Notes**

The direction here is from front to back.

You can obtain this value through index [14].

#### x_rotation

**Description**

This method returns the rotation angle of the AprilTag on the x plane, in radians. For example, this method can be used if you move the camera from left to right to observe the AprilTag.

You can obtain this value through index [15].

**Syntax**

```python
apriltag.x_rotation()
```

#### y_rotation

**Description**

This method returns the rotation angle of the AprilTag on the y plane, in radians. For example, this method can be used if you move the camera from top to bottom to observe the AprilTag.

You can obtain this value through index [16].

**Syntax**

```python
apriltag.y_rotation()
```

#### z_rotation

**Description**

This method returns the rotation angle of the AprilTag on the z plane, in radians. For example, this method can be used if you rotate the camera to observe the AprilTag.

**Syntax**

```python
apriltag.z_rotation()
```

**Notes**

This method is a renamed version of `apriltag.rotation()`.

You can obtain this value through index [17].

### DataMatrix-like

The data matrix object is returned by the `image.find_datamatrices` function.

#### Constructor

**Description**

Call the `image.find_datamatrices()` function to create this object.

**Syntax**

```python
class image.datamatrix
```

#### corners

**Description**

This method returns a list of tuples containing the four corners of the data matrix, with each tuple in the format (x, y). The four corners are usually arranged clockwise, starting from the top-left corner.

**Syntax**

```python
datamatrix.corners()
```

#### rect

**Description**

This method returns a rectangle tuple (x, y, w, h), which can be used in other image processing methods, such as the data matrix bounding box in `image.draw_rectangle`.

**Syntax**

```python
datamatrix.rect()
```

#### x

**Description**

This method returns the x-coordinate of the data matrix bounding box (an integer). You can also access this value by index [0].

**Syntax**

```python
datamatrix.x()
```

#### y

**Description**

This method returns the y-coordinate of the data matrix bounding box (an integer). You can also access this value by index [1].

**Syntax**

```python
datamatrix.y()
```

#### w

**Description**

This method returns the width of the data matrix bounding box (an integer). You can also access this value by index [2].

**Syntax**

```python
datamatrix.w()
```

#### h

**Description**

This method returns the height of the data matrix bounding box (an integer). You can also access this value by index [3].

**Syntax**

```python
datamatrix.h()
```

#### payload

**Description**

This method returns the payload string of the data matrix. For example: “string”.

You can also access this value by index [4].

**Syntax**

```python
datamatrix.payload()
```

#### rotation

**Description**

This method returns the rotation angle of the data matrix (in radians, as a floating-point number).

You can also access this value by index [5].

**Syntax**

```python
datamatrix.rotation()
```

#### rows

**Description**

This method returns the number of rows in the data matrix (an integer).

You can also access this value by index [6].

**Syntax**

```python
datamatrix.rows()
```

#### columns

**Description**

This method returns the number of columns in the data matrix (an integer).

You can also access this value by index [7].

**Syntax**

```python
datamatrix.columns()
```

#### capacity

**Description**

This method returns the number of characters that the data matrix can hold.

You can also access this value by index [8].

**Syntax**

```python
datamatrix.capacity()
```

#### padding

**Description**

This method returns the number of unused characters in the data matrix.

You can also access this value by index [9].

**Syntax**

```python
datamatrix.padding()
```

### BarCode Class

A barcode object is returned by the `image.find_barcodes` function.

#### Constructor

**Description**

Call the `image.find_barcodes()` function to create this object.

**Syntax**

```python
class image.barcode
```

#### corners

**Description**

This method returns a list of tuples containing the four corners of the barcode, with each tuple in the format (x, y). The four corners are usually ordered clockwise, starting from the top-left corner.

**Syntax**

```python
barcode.corners()
```

#### rect

**Description**

This method returns a rectangle tuple (x, y, w, h), which can be used for the barcode bounding box in other image processing methods, such as `image.draw_rectangle`.

**Syntax**

```python
barcode.rect()
```

#### x

**Description**

This method returns the x-coordinate of the barcode bounding box (integer). You can also obtain this value through index [0].

**Syntax**

```python
barcode.x()
```

#### y

**Description**

This method returns the y-coordinate of the barcode bounding box (integer). You can also obtain this value through index [1].

**Syntax**

```python
barcode.y()
```

#### w

**Description**

This method returns the width of the barcode bounding box (integer). You can also obtain this value through index [2].

**Syntax**

```python
barcode.w()
```

#### h

**Description**

This method returns the height of the barcode bounding box (integer). You can also obtain this value through index [3].

**Syntax**

```python
barcode.h()
```

#### payload

**Description**

This method returns the barcode payload string, for example: “quantity”.

You can also obtain this value through index [4].

**Syntax**

```python
barcode.payload()
```

#### type

**Description**

This method returns the barcode type (integer). Possible types include:

- image.EAN2
- image

.EAN5

- image.EAN8
- image.UPCE
- image.ISBN10
- image.UPCA
- image.EAN13
- image.ISBN13
- image.I25
- image.DATABAR
- image.DATABAR_EXP
- image.CODABAR
- image.CODE39
- image.PDF417 (to be enabled in the future; currently unavailable)
- image.CODE93
- image.CODE128

You can also obtain this value through index [5].

**Syntax**

```python
barcode.type()
```

#### rotation

**Description**

This method returns the rotation angle of the barcode (in radians, as a floating-point number).

You can also obtain this value through index [6].

**Syntax**

```python
barcode.rotation()
```

#### quality

**Description**

This method returns the number of times the barcode was detected in the image (integer).

When scanning a barcode, each new scan line can decode the same barcode. The barcode value increases each time this process occurs.

You can also obtain this value through index [7].

**Syntax**

```python
barcode.quality()
```

### Class Displacement

The displacement object is returned by the `image.find_displacement` function.

#### Constructor

**Description**

Create this object by calling the `image.find_displacement()` function.

**Syntax**

```python
class image.displacement
```

#### x_translation

**Description**

This method returns the translation in the x-direction between two images, in pixels. The return value is a floating-point number representing the precise subpixel displacement.

You can also obtain this value via index [0].

**Syntax**

```python
displacement.x_translation()
```

#### y_translation

**Description**

This method returns the translation in the y-direction between two images, in pixels. The return value is a floating-point number representing the precise subpixel displacement.

You can also obtain this value via index [1].

**Syntax**

```python
displacement.y_translation()
```

#### rotation

**Description**

This method returns the rotation between two images, in radians. The return value is a floating-point number representing the precise subpixel rotation.

You can also obtain this value via index [2].

**Syntax**

```python
displacement.rotation()
```

#### scale

**Description**

This method returns the scaling ratio between two images, represented as a floating-point number.

You can also obtain this value via index [3].

**Syntax**

```python
displacement.scale()
```

#### response

**Description**

This method returns a quality assessment of the displacement matching result between two images, with values ranging from 0 to 1. If the return value is less than 0.1, the displacement object may be considered noise.

You can also obtain this value via index [4].

**Syntax**

```python
displacement.response()
```

### Kptmatch-like Class

The feature point object is returned by the `image.match_descriptor` function.

#### Constructor

**Description**

Create this object by calling the `image.match_descriptor()` function.

**Syntax**

```python
class image.kptmatch
```

#### rect

**Description**

This method returns a rectangle tuple (x, y, w, h), which can be used by other image processing methods that draw feature point bounding boxes, such as `image.draw_rectangle`.

**Syntax**

```python
kptmatch.rect()
```

#### cx

**Description**

This method returns the x-coordinate of the center of the feature point as an integer.

You can also access this value by index [0].

**Syntax**

```python
kptmatch.cx()
```

#### cy

**Description**

This method returns the y-coordinate of the center of the feature point as an integer.

You can also access this value by index [1].

**Syntax**

```python
kptmatch.cy()
```

#### x

**Description**

This method returns the x-coordinate of the feature point bounding box as an integer.

You can also access this value by index [2].

**Syntax**

```python
kptmatch.x()
```

#### y

**Description**

This method returns the y-coordinate of the feature point bounding box as an integer.

You can also access this value by index [3].

**Syntax**

```python
kptmatch.y()
```

#### w

**Description**

This method returns the width of the feature point bounding box as an integer.

You can also access this value by index [4].

**Syntax**

```python
kptmatch.w()
```

#### h

**Description**

This method returns the height of the feature point bounding box as an integer.

You can also access this value by index [5].

**Syntax**

```python
kptmatch.h()
```

#### count

**Description**

This method returns the number of matched feature points as an integer.

You can also access this value by index [6].

**Syntax**

```python
kptmatch.count()
```

#### theta

**Description**

This method returns the estimated curl of the feature point as an integer.

You can also access this value by index [7].

**Syntax**

```python
kptmatch.theta()
```

#### match

**Description**

This method returns a list of (x, y) tuples of matched keypoints.

You can also access this value by index [8].

**Syntax**

```python
kptmatch.match()
```

## Constants

### image.SEARCH_EX

Used to perform exhaustive template matching searches.

### image.SEARCH_DS

Used to perform faster template matching searches.

### image.EDGE_CANNY

Applies the Canny edge detection algorithm to detect edges in an image.

### image.EDGE_SIMPLE

Uses a threshold high-pass filtering algorithm to detect edges in an image.

### image.CORNER_FAST

A fast, low-accuracy corner detection algorithm for ORB feature points.

### image.CORNER_AGAST

A slow, high-accuracy corner detection algorithm for ORB feature points.

### image.TAG16H5

Enumeration of bitmask tag groups for AprilTags TAG16H5.

### image.TAG25H7

Enumeration of bitmask tag groups for AprilTags TAG25H7.

### image.TAG25H9

Enumeration of bitmask tag groups for AprilTags TAG25H9.

### image.TAG36H10

Enumeration of bitmask tag groups for AprilTags TAG36H10.

### image.TAG36H11

Enumeration of bitmask tag groups for AprilTags TAG36H11.

### image.ARTOOLKIT

Enumeration of bitmask tag groups for AprilTags ARTOLKIT.

### image.EAN2

Enumeration of the EAN2 barcode type.

### image.EAN5

Enumeration of the EAN5 barcode type.

### image.EAN8

Enumeration of the EAN8 barcode type.

### image.UPCE

Enumeration of the UPCE barcode type.

### image.ISBN10

Enumeration of the ISBN10 barcode type.

### image.UPCA

Enumeration of the UPCA barcode type.

### image.EAN13

Enumeration of the EAN13 barcode type.

### image.ISBN13

Enumeration of the ISBN13 barcode type.

### image.I25

Enumeration of the I25 barcode type.

### image.DATABAR

Enumeration of the DATABAR barcode type.

### image.DATABAR_EXP

Enumeration of the DATABAR_EXP barcode type.

### image.CODABAR

Enumeration of the CODABAR barcode type.

### image.CODE39

Enumeration of the CODE39 barcode type.

### image.PDF417

Enumeration of the PDF417 barcode type (currently not implemented).

### image.CODE93

Enumeration of the CODE93 barcode type.

### image.CODE128

Enumeration of the CODE128 barcode type.
