# AI-Assisted Tools (Utils) API Reference

## Overview

This manual is intended to provide developers with some common processing methods used when developing AI Demo with MicroPython.

## API Reference

### Timing Module ScopedTiming

**Description**

The ScopedTiming class is a context manager used to measure the execution time of a code block. A context manager is created by defining a class that contains the `__enter__` and `__exit__` methods. When an instance of this class is used in a with statement, `__enter__` is called when entering the with block, and `__exit__` is called when leaving.

```python
from libs.Utils import ScopedTiming

def test_time():
    with ScopedTiming("test",1):
        #####code#####
        # ...
        ##############
```

**Parameters**

| Parameter | Description |
| --- | --- |
| info | Description of the timing section; default "" |
| enable_profile | Whether to debug-print timing information; default True |

**Return Value**

| Return Value | Description |
| --- | --- |
| - | No return value |

### read_json

**Description**

Reads fields from a JSON file based on the file path, mainly used for reading configuration files of scripts deployed on the online training platform.

**Syntax**

```python
from libs.Utils import read_json

json_path="/sdcard/examples/test.json"
json_data=read_json(json_path)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| json_path | Path to the JSON file on the development board; required |

**Return Value**

| Return Value | Description |
| --- | --- |
| dict | JSON field content |

### read_image

**Description**

Reads image data based on the image path, used during AI inference to read static images and feed them to the model to complete inference.

**Syntax**

```python
from libs.Utils import read_image

img_path="/sdcard/examples/test.jpg"
img_chw,img_rgb888=read_image(img_path)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| img_path | Path to image files in development board; must be filled |

**Return Value**

| Return Value | Description |
| --- | --- |
| img_chw | Image data in CHW layout in `ulab.numpy.ndarray` format, which can be used to create `nncase_runtime.tensor` for AI model inference |
| img_rgb888 | Image instance in rgb888 format, which can be used for drawing results |

### get_colors

**Description**

Gets an ARGB color array based on the number of labels, e.g., [255,191,162,208]. 80 colors are preset; when the number exceeds 80, the modulo operation is applied.

**Syntax**

```python
from libs.Utils import get_colors

classes_num=30
colors=get_colors(classes_num)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| classes_num | number of labels; required |

**Return Value**

| Return Value | Description |
| --- | --- |
| list[tuple] | A list of ARGB colors, where each element is an `(A, R, G, B)` quadruple, e.g., `(255, 220, 20, 60)`. The built-in palette contains 80 colors; when `classes_num` exceeds 80, colors are cycled |

### center_crop_param

**Description**

center_crop_param is a rectangular centre crop function that receives an input parameter for image size input_size, which is usually a list of two elements, representing the width and height of the image, respectively. The function calculates the top left corner coordinates (top and left) of the crop area and the edge length m of the crop area when cropping is based on the image centre, and ultimately returns these parameters.

**Syntax**

```python
from libs.Utils import center_crop_param

input_size=[640,320]
top,left,m=center_crop_param(input_size)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| input_size | Input width and height list; required |

**Return Value**

| Return Value | Description |
| --- | --- |
| top | Distance from the top-left corner of the crop to the top boundary |
| left | Distance from the top-left corner of the crop to the left boundary |
| m | Crop side length |

### letterbox_pad_param

**Description**

The letterbox_pad_param function calculates the parameters that you need to fill the input image. This fill is a way to zoom the image into the specified output size, and to add filling techniques around it, often used in computer visual tasks, such as target testing, to ensure that the image is fit for model input dimensions. This function will be filled unilaterally, i.e., only on the lower and right sides, returning the width of the upper and lower boundary and the scale of the filling area. This method is commonly used in conjunction with the results of resize.

**Syntax**

```python
from libs.Utils import letterbox_pad_param

input_size=[1920,1080]
output_size=[640,640]
top,bottom,left,right,scale=letterbox_pad_param(input_size,output_size)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| input_size | Input resolution before scaling and padding; required |
| output_size | Output resolution after scaling and padding; required |

**Return Value**

| Return Value | Description |
| --- | --- |
| top | Top padding value |
| bottom | Bottom padding value |
| left | Left padding value |
| right | Right padding value |
| scale | Scale ratio |

### center_pad_param

**Description**

The main purpose of the center_pad_param function is to calculate the parameters that are required to fill the input image in a centered manner and to zoom in to the specified output dimensions. When processing images, in order to fit the image with a specific output size while maintaining its original width ratio, a scaling operation is usually carried out, and then a fill is added around the image so that the image is displayed in the middle of the output area. This function returns the width of the upper and lower boundary and the scale of the filling area. This method is commonly used in conjunction with the results of resize.

**Syntax**

```python
from libs.Utils import center_pad_param

input_size=[1920,1080]
output_size=[640,640]
top,bottom,left,right,scale=center_pad_param(input_size,output_size)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| input_size | Input resolution before scaling and padding; required |
| output_size | Output resolution after scaling and padding; required |

**Return Value**

| Return Value | Description |
| --- | --- |
| top | Top padding value |
| bottom | Bottom padding value |
| left | Left padding value |
| right | Right padding value |
| scale | Scale ratio |

### softmax

**Description**

The softmax function is widely used in classification problems. Its main function is to convert a real vector into a probabilistic distribution, so that each element of the vector is within the [0,1] interval and the sum of all elements is 1. In this way, the output of the model can be interpreted as the probability corresponding to each category.

**Syntax**

```python
from libs.Utils import softmax

input_data=[1,2,3]
output_data=softmax(input_data)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| x | One-dimensional data returned by the classification model; required |

**Return Value**

| Return Value | Description |
| --- | --- |
| softmax_res | Probability distribution of categories |

### sigmoid

**Description**

The sigmoid function is widely used in binary classification models. Its purpose is to map any real number to the (0, 1) interval, which is commonly used to convert model output into probability values for probability judgment or classification decisions.

**Syntax**

```python
from libs.Utils import sigmoid

input_data = 0.5
output_data = sigmoid(input_data)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| input_data | any real number; required |

**Return Value**

| Return Value | Description |
| --- | --- |
| sigmoid_res | A value or array mapped to the (0, 1) interval |

### chw2hwc

**Description**

Converts `ulab.numpy.ndarray` data in CHW layout to HWC layout. Only applicable to 3-dimensional data.

**Syntax**

```python
from libs.Utils import chw2hwc

# chw_np is ulab.numpy.ndarray data in CHW layout
hwc_np = chw2hwc(chw_np)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| chw_np | 3D ulab.numpy.ndarray data; mandatory |

**Return Value**

| Return Value | Description |
| --- | --- |
| hwc_np | 3-dimensional `ulab.numpy.ndarray` data in HWC layout |

### hwc2chw

**Description**

Converts `ulab.numpy.ndarray` data in HWC layout to CHW layout. Only applicable to 3-dimensional data, commonly used to convert Image instance data before feeding it to AI models.

**Syntax**

```python
from libs.Utils import hwc2chw

# hwc_np is CHW-layout ulab.numpy.ndarray data
chw_np = hwc2chw(hwc_np)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| hwc_np | 3D ulab.numpy.ndarray data; mandatory |

**Return Value**

| Return Value | Description |
| --- | --- |
| chw_np | 3-dimensional `ulab.numpy.ndarray` data in CHW layout |
