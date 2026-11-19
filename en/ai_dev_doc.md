# AI Application Development Guide

## Introduction to KPU Hardware Fundamentals

In edge computing scenarios (such as IoT devices, smart cameras, industrial inspection terminals, wearable devices, etc.), devices are typically deployed at sites far from cloud data centers, facing challenges of **high real-time requirements, limited network bandwidth, sensitive data privacy, and strict power constraints**. Running complex AI models (such as image recognition, object detection, voice wake-up) in these scenarios, if relying solely on traditional general-purpose CPUs for computation, often encounters problems of **excessive computation, slow processing speed, and high power consumption**, making it difficult to meet the requirements of real-time response and energy efficiency.

**KPU (Knowledge Processing Unit)** is a hardware acceleration engine specifically designed by Canaan Technology to address edge AI computing challenges. It is essentially a highly optimized **deep learning coprocessor/accelerator**, whose core function is to **efficiently execute dense computation tasks in neural network models** (particularly operations such as convolution, matrix multiplication, and activation functions).

**Core advantages of KPU**: Specialization and efficiency. Compared with general-purpose CPUs, the advantages of KPU lie in its **specialized architecture**:

- **Parallel computing capability:** KPU internally contains a large number of processing units (PE) specifically designed for neural network computation, capable of simultaneously processing massive data (such as feature maps, weights), significantly accelerating the model inference process.
- **Optimized data flow and memory access:** Deep optimization for neural network computation patterns (such as data reuse), reducing unnecessary data transfer, maximizing memory bandwidth utilization, and lowering latency.
- **High energy efficiency ratio:** Specialized circuit design avoids the overhead of CPUs executing general instructions. When performing the same AI computation tasks, KPU typically provides **tens to hundreds of times the computational efficiency (TOPS/W) of CPUs**, achieving high-performance AI processing within the limited power budget of edge devices.
- **Reduced CPU load:** Offloading heavy AI computation tasks to KPU execution frees up valuable CPU resources to handle other key tasks such as device control, communication, and user interaction, improving overall system responsiveness and stability.

KPU supports various mainstream neural network model architectures, suitable for a wide range of edge vision AI application scenarios, including but not limited to:

- **Image classification:** Identifying object categories in images (such as recognizing fruit types, industrial parts).
- **Object detection:** Locating and recognizing multiple targets and their positions in images (such as detecting pedestrians, vehicles, defects).
- **Semantic segmentation:** Classifying each pixel in an image (such as distinguishing roads, sky, buildings; medical image analysis).
- **Face detection and recognition:** On-device face verification, access control attendance.
- **Pose estimation:** Analyzing human body joint positions (such as fitness action guidance).

**KPU's position in the system:**

It typically exists as an independent IP core in the SoC (System on Chip), working in coordination with CPU, memory, peripherals, etc. The CPU is responsible for system management, task scheduling, and application logic, while efficiently handing over computationally intensive AI model inference tasks to the KPU for execution. The figure below shows the position of KPU in a typical edge AI SoC.

![kpu_in_system](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/dc607bf20ffc.png)

## K230 AI Application Examples

To help developers quickly get started and intuitively experience the powerful edge AI capabilities of K230, the CanMV K230 image comes with rich and diverse AI example programs (AI Demo).

These out-of-the-box Demos cover two major categories: single-model applications (such as face detection) and multi-model applications (such as hand keypoints). Users can experience mainstream AI functions with zero configuration and one-click operation, without needing to set up an environment from scratch, including but not limited to:

- **Vision applications:** Object recognition, face detection, gesture recognition, human recognition, license plate recognition, OCR text recognition.
- **Audio applications:** Keyword spotting (KWS), text-to-speech (TTS), etc.

Through these Demos, developers can quickly verify model performance, become familiar with K230's AI inference capabilities, and lay a solid foundation for subsequent customized development.

**How to run:**

All Demo source code is open, clearly structured, and richly commented, uniformly stored in the `/CanMV/sdcard/examples/05-AI-Demo` directory. Users can conveniently open, run, debug, and deeply study this code through the CanMV IDE, understanding API calls, data processing workflows, and model integration methods, greatly accelerating the development of their own applications.

**Notes:**

- Some Demos may not run properly on the K230D chip due to high memory usage. Please select suitable examples for testing by referring to the compatibility table in the link below.

- For the differences between K230 and K230D, please refer to: **[Product Center](https://www.kendryte.com/zh/products)**

The complete Demo list, K230/K230D compatibility information, and descriptions of each Demo are maintained in the **[AI Demo User Manual](./example/ai/ai_demo_user_manual.md#ai-demo-list)**. They are not repeated here to avoid inconsistencies between the two locations.

## Basic Process of AI Model Inference

The basic process of deploying a trained AI model on K230 is shown in the flowchart below:

![pipeline_model_deploy](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/587bcb799ab8.png)

🏷️ **Data Collection**:

Data collection refers to the process of gathering raw input data through sensing devices such as cameras and microphones. The quality and quantity of collected data directly determine the effectiveness of model training and inference. Therefore, selecting appropriate collection devices and strategies is crucial.

For better deployment results, it is recommended to use K230 itself to collect image data to ensure that the data distribution is closer to the actual deployment environment.

🏷️ **Data Annotation**:

Data annotation is the process of adding semantic labels to collected data for supervised learning model training. This process can be done manually or semi-automatically with the help of annotation tools.

For example, image classification tasks require assigning correct category labels to each image; object detection tasks require adding bounding boxes and their category labels to each target in the image. Accurate annotation is essential for training high-performance models with strong generalization capabilities.

🏷️ **Model Training**:

The model training phase is one of the important steps in the entire AI application development workflow. Its main goal is to use labeled datasets to train neural network models with generalization capabilities through deep learning methods. During this process, the model continuously adjusts internal parameters to gradually fit the distribution characteristics of the data, so that it can make accurate and stable predictions when faced with unseen input data.

Model training typically requires a large amount of high-quality sample data, covering diverse scenarios and categories related to the task. The sufficiency of data and the accuracy of annotation directly affect the model's learning effectiveness and application performance. During training, neural network models extract features from input data, compute predicted outputs, and generate loss by comparing with true labels. With the help of backpropagation mechanisms, weight parameters in the network are adjusted to continuously optimize model performance.

To achieve efficient training, developers need to select a model architecture suitable for the current task, such as MobileNet, ResNet in image classification, YOLO series in object detection, etc. Model selection depends not only on accuracy requirements but also on inference speed, model size, and resource constraints of the deployment platform. Especially when targeting edge AI chips like K230, lightweight models have more practical value.

In addition, the training process often needs to be carried out on computing platforms with certain computing power support (such as GPU servers or local high-performance workstations) to ensure that the model completes optimization within a reasonable time. Modern deep learning training typically uses mature training frameworks such as **PyTorch** and **TensorFlow**, which provide rich neural network building modules, optimizers, loss functions, and data processing tools, greatly simplifying the model development workflow. You can choose a suitable framework for training based on your technical background and model requirements.

🏷️ **Model Conversion and Verification**:

Due to the limited computing resources of edge devices, models trained on high-computing platforms cannot be directly deployed. Models must be optimized and quantized through model conversion tools to generate inference formats suitable for the target hardware.

For the K230 chip:

- Use KPU (Knowledge Processing Unit) as the neural network acceleration unit;
- The supported model format is KModel;
- Use the nncase compiler to convert trained ONNX or TFLite models into KModel;
- Structural optimization and quantization are performed during the conversion process to reduce model size and computational complexity.

After conversion, functional verification is required to ensure that the model meets application requirements in terms of accuracy, latency, and resource usage.

🏷️ **Model Deployment**:

The verified KModel can be loaded onto the device through the API provided by the K230 MicroPython SDK.

The deployment process typically includes the following steps:

- Load kmodel;
- Read image/audio and other input data;
- Perform data preprocessing (such as scaling, normalization, channel arrangement, etc.);
- Run model inference;
- Perform result post-processing (such as classification decoding, bounding box filtering, etc.);
- Draw/output inference results.

Different models may have different preprocessing and post-processing flows, and corresponding code logic needs to be manually adapted according to the specific model.

🏷️ **Model Tuning**:

After deployment, the model still needs to be tuned in terms of performance and effectiveness to adapt to the actual needs of edge scenarios. Optimization measures include but are not limited to:

- Set more reasonable inference thresholds or output strategies;
- Adjust model conversion parameters (such as quantization strategy, input resolution);
- Improve model architecture or training hyperparameters;
- Enrich and optimize datasets;
- Optimize inference flow (such as thread scheduling, memory reuse).

Model tuning is a continuous iterative process that helps improve system stability, real-time performance, and energy efficiency.

The above six steps constitute the complete process of AI model deployment and inference on the K230 chip. Each step requires careful design and execution to ensure that the final application has good performance, stability, and user experience.

## Training the Model

```{note}
🤖 **【Scenario Definition】**: Implement "Recognition and Localization of Printed Numbers" on the K230 development board.

📌 **Task Background**:
In many AI applications, we often encounter the need to "recognize certain things in images," such as recognizing faces, objects in images, or like in this example, recognizing numbers. To better understand the basic process of object detection, we designed a simple small task——**recognize the four types of numbers "0", "1", "2", "3" printed on paper, and mark their positions in the image**.

This task is not complicated, but it can completely practice the entire process from model deployment to image processing and result display. As an introductory tutorial, it helps everyone quickly master how to deploy AI models on the K230 platform, perform object detection, and display detection results on the screen.

🎯 **Project Goal**:
Based on the Kendryte K230 AI SoC platform, develop a lightweight, high-performance visual recognition example that implements the following functions:

* ✅ **Recognition categories**: Only recognize the four categories of number characters "0", "1", "2", "3";
* ✅ **Recognition target**: Standard font numbers printed on paper;
* ✅ **Localization function**: Not only recognize number categories but also **accurately obtain the position coordinates of each number in the image** (draw bounding boxes), providing a foundation for subsequent processing or operations;
* ✅ **Running platform**: The application is deployed on the K230 development board, utilizing its **AI hardware acceleration, camera input, and screen display capabilities** to achieve on-device inference and real-time display.

🖼 **Expected Effect**:

![4_number_det](https://www.kendryte.com/api/post/attachment?id=635)
```

### Data Collection

```{note}
👉 Collecting training data is actually very simple! You just need to first flash the MicroPython firmware onto the development board, then find the script——/sdcard/examples/16-AI-Cube/DataCollectionCamera.py, rename it to main.py, and put it in the /sdcard directory. Then power on again (that is, restart the board), and after running, press the key button on the board to start collecting! Each press takes a photo, and the images are automatically saved to the /sdcard/examples/data/ folder, completely without your intervention, super worry-free!
```

Before training the model, data collection is the first step in the entire workflow and is also a crucial step. High-quality data not only improves model performance but also enhances the model's generalization ability in real application scenarios. Depending on different application requirements, data collection can be divided into **general scenarios** and **dedicated scenarios**, which will be described in detail below.

📌 **Data Collection in General Scenarios**

In general artificial intelligence tasks such as image classification, object detection, and semantic segmentation, existing public datasets can usually be used to build training samples. These datasets are organized and released by academic institutions, research organizations, or large enterprises, with good annotation quality and a wide range of application foundations.

For example, common public image datasets include: ImageNet, COCO, MNIST, Fashion-MNIST, CIFAR series, etc., or you can find open-source datasets for corresponding scenarios on the network.

Although public datasets are of high quality, appropriate screening and processing are still needed before actual use to ensure they meet project requirements:

- **Quality assurance processing:** Remove blurry, incorrectly annotated, or low-quality samples.
- **Class balance:** Ensure balanced sample sizes for each category to avoid model bias.
- **Format unification:** Convert data to a unified format (such as JPEG, PNG, etc.).
- **Data augmentation:** Expand data volume through rotation, cropping, flipping, adding noise, etc., to improve model robustness.
- **Build customized datasets:** Sometimes a single dataset may not meet specific needs. You can build customized datasets that better fit business scenarios by combining multiple datasets and re-annotating and cleaning them.

📌 **Data Collection in Dedicated Scenarios**

For some special industries or specific application scenarios (such as industrial quality inspection, agricultural monitoring, security surveillance, medical diagnosis, etc.), it is often necessary to collect data specifically for that scenario. In this case, public datasets may not accurately reflect the data distribution of real environments, so **customized data collection** is needed.

In some specific AI deployment scenarios, you can directly **use the K230 device** for data collection when conditions permit. The **collected data is closer to the actual deployment environment, helping to improve model performance on the device**.

⚠️ Here are some data collection process recommendations:

- **Clarify collection goals:** Define collection targets (such as object types, scenes), lighting conditions, angles, resolution, etc.
- **Clarify data tasks:** Different tasks have different requirements for datasets. On one hand, you need to consider actual deployment scenarios; on the other hand, you need to consider task requirements. For example, classification tasks may require objects to occupy a large area, and large areas of background may affect classification results; while object detection can have multiple objects of different sizes.
- **Use appropriate tools:** Use the K230 development board with a camera module, and you can write scripts for automatic collection.
- **Synchronize annotation information:** Try to record label information synchronously during the collection process for later annotation.
- **Preliminary quality check:** Eliminate invalid samples such as blurriness, overexposure, and serious occlusion.

### Data Annotation

```{note}
👉 After getting the collected images, you can start labeling them! According to the requirements of this task, you can use some common annotation tools, such as LabelImg, Labelme, or X-AnyLabeling, to add corresponding categories to the numbers in the images and draw target boxes. You can collect images yourself and annotate them manually, and the whole process is quite fun. Of course, if you don't want to do it from scratch, we have carefully prepared a ready-made "0/1/2/3 four-category printed number recognition" dataset. Just click here to download: [0/1/2/3 four-category printed number recognition dataset](https://download.kendryte.com/developer/k230/yolo_dataset/number_det.zip). Saves time and effort, and you can directly start training!
```

Data annotation is one of the key steps in training a model. It involves annotating raw data so that the model can learn the features and patterns of the data. When performing data annotation, the following aspects need to be considered:

- **Annotation format:** Select an annotation format suitable for the model, such as XML, JSON, TXT, etc.
- **Annotation tools:** Select appropriate annotation tools, such as LabelImg, Labelme, X-AnyLabeling, VIA, etc.
- **Annotation quality:** Ensure the accuracy and consistency of annotations, avoiding annotation errors.
- **Annotation strategy:** Select appropriate annotation strategies based on task requirements and data characteristics, such as bounding box annotation, keypoint annotation, etc.

For common vision tasks, it is recommended to use X-AnyLabeling for annotation. Download link: [X-AnyLabeling-release](https://github.com/CVHub520/X-AnyLabeling/releases).

### Model Training

```{note}
👉 There are many methods for model training, among which the YOLO series is a particularly commonly used choice now, such as YOLOv5, YOLOv8, or YOLO11. We recommend you use YOLO for training because it has good results, fast speed, and an active community. Even better, the dataset we provide has been organized and can be directly used to train YOLO models! You just need to jump to this example: [YOLO Detection Example](#yolov8-fall-detection), follow the process inside, and replace the dataset part in the example with our prepared "0/1/2/3 four-category printed number recognition dataset". The goal of this section is to first train the model well and export it in ONNX format. There are more interesting contents waiting for you to unlock later!
```

Model training is the most important step in the entire AI workflow. It involves model construction, training, and optimization. When performing model training, the following aspects need to be considered:

- **Model selection:** Select a suitable model based on task requirements and data characteristics.
- **Model construction:** Build the network structure of the model, including input layer, hidden layer, and output layer.
- **Model training:** Use annotated data for model training, including selecting appropriate loss functions and optimizers.
- **Model evaluation:** Use the test set to evaluate the model, assessing model performance and generalization ability.
- **Model optimization:** Based on model evaluation results, optimize the model to improve its performance and generalization ability.

The trained model needs to be converted into an onnx model or tflite model, preparing for subsequent use of nncase for model conversion to obtain a kmodel that can be inferred on K230.

## Model Conversion

After training is complete, we get an ONNX model file. However, this model cannot be run directly on the K230 using the KPU, because the KPU only supports the Kmodel format.

So we're going to use a compiler called ncase to "transform" the ONNX model to Kmodel so KPU can understand and run it.

Let's briefly get to know this key tool — nncase!

### What is nncase

#### Introduction to nncase

`nncase` is a **neural network compiler** designed specifically for AI accelerators. Currently supported backends (targets) include: **CPU, K210, K510, K230**, and other platforms.

**Core features provided by nncase**

- Supports **multi-input multi-output** network structures, compatible with common **multi-branch model topologies**;
- Adopts a **static memory allocation** strategy, requiring no runtime heap memory dependency, with controllable resource usage;
- Implements **operator fusion and graph optimization**, effectively reducing redundant computation and improving inference efficiency;
- Supports **floating-point (float) inference** and **fixed-point quantized inference (uint8/int8)**;
- Supports **Post-Training Quantization (PTQ)**, capable of generating efficient quantized models based on float models and calibration datasets;
- The compiled model is a **Flat Model** structure, with **Zero-Copy Loading** capability, suitable for resource-constrained embedded scenarios.

**Supported model formats**

nncase supports the following model formats exported from mainstream deep learning frameworks:

- **TFLite（TensorFlow Lite）**
- **ONNX（Open Neural Network Exchange）**

You can use training frameworks such as PyTorch and TensorFlow to export models to the above formats, and then convert them to KModel via nncase for deployment on devices such as K230.

**Architecture overview**

![nncase Architecture](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/9e869eeb5b09.png)

The nncase software stack mainly consists of the following two major components:

- **Compiler**: Converts TFLite or ONNX models exported by high-level frameworks into the KModel format suitable for target hardware platforms, and performs structural optimization, operator scheduling, and quantization processing;
- **Runtime**: Loads and runs KModel on target devices (such as K230), combined with hardware acceleration units (such as the KPU) to achieve high-performance model inference.

🏷️ **Compiler**: Used to compile neural network models on a PC, ultimately generating kmodel files. It mainly includes modules such as importer, IR, Evaluator, Quantize, Transform optimization, Tiling, Partition, Schedule, Codegen, etc.

- Importer: Imports models from other neural network frameworks into nncase;
- IR: Intermediate Representation, divided into Neutral IR (device-independent) imported by the importer and Target IR (device-dependent) generated by lowering from Neutral IR;
- Evaluator: The Evaluator provides interpretive execution capability for the IR, and is commonly used in scenarios such as Constant Folding/PTQ Calibration;
- Transform: Used for IR conversion and graph traversal optimization;
- Quantize: Post-training quantization, which adds quantization markers to the tensors to be quantized, calls the Evaluator for interpretive execution based on the input calibration set, collects the data range of tensors, inserts quantization/dequantization nodes, and finally optimizes to eliminate unnecessary quantization/dequantization nodes, etc.;
- Tiling: Limited by the relatively small memory capacity of the NPU, large blocks of computation need to be split. In addition, when computation involves a large amount of data reuse, choosing Tiling parameters will affect latency and bandwidth;
- Partition: Partitions the graph by ModuleType, and each subgraph after partitioning corresponds to a RuntimeModule. Different types of RuntimeModules correspond to different Devices (CPU/K230);
- Schedule: Generates the computation order and allocates Buffers based on the data dependency relationships in the optimized graph;
- Codegen: Calls the codegen corresponding to each ModuleType for each subgraph to generate RuntimeModules;

🏷️ **Runtime**: Integrated into user applications (App), providing model loading, input setting, inference execution, and output reading functions. The Runtime interface shields underlying hardware differences, allowing developers to focus more on integrating model inference logic and application development.

The Model Conversion chapter mainly introduces the usage of nncase compiler and simulator.

#### Installing the nncase Environment

- **Setting up nncase in a Linux environment**

First, please install `.NET SDK 7.0` and configure the `DOTNET_ROOT` environment variable. **Please note that it is not recommended to install `dotnet` in an Anaconda virtual environment, as this may cause compatibility issues.**

```bash
sudo apt-get update
sudo apt-get install dotnet-sdk-7.0
export DOTNET_ROOT=/usr/share/dotnet
```

Next, install `nncase` and `nncase-kpu` via pip:

```bash
pip install nncase nncase-kpu
```

- **Setting up nncase in a Windows environment**

First, install [.NET SDK 7.0](https://learn.microsoft.com/zh-cn/dotnet/core/install/windows), please follow the official Microsoft documentation to complete the installation process.
Install the `nncase` library. Main program `nncase` can be installed via pip online and from [GitHub Releases Page](https://github.com/kendryte/nncase/releases) Download the corresponding version of `nncase_kpu` and install it using pip offline.

```bash
pip install nncase
# 请将 `2.x.x` 替换为实际下载版本号。
pip install nncase_kpu-2.x.x-py2.py3-none-win_amd64.whl
```

- **Setting up the environment using Docker**

If you have not configured a local Ubuntu environment, you can directly use the officially provided `nncase` Docker image. This image is based on Ubuntu 20.04, with Python 3.8 and dotnet-sdk-7.0 pre-installed, for quick startup.

```bash
cd /path/to/nncase_sdk
docker pull ghcr.io/kendryte/k230_sdk
docker run -it --rm -v `pwd`:/mnt -w /mnt ghcr.io/kendryte/k230_sdk /bin/bash
```

- **Viewing nncase version information**

After entering the Python interactive environment, you can confirm the currently installed `nncase` version with the following command:

```python
>>> import _nncase
>>> print(_nncase.__version__)
2.11.0
```

> The example output is `2.11.0`, please refer to the actually installed version.

### Converting kmodel using nncase compiler

![compile_kmodel](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/3a16288edfb5.jpg)

The process of compiling kmodel mainly includes the following key steps, each of which has its specific purpose and technical considerations:

**Set compilation options**: The core purpose of this step is to adapt the model deployment to the target hardware platform. Since edge computing devices need to explicitly specify the running platform to ensure whether the generated kmodel needs to leverage hardware (kpu) acceleration. At the same time, configuring preprocessing parameters (such as input normalization parameters) into the kmodel internally can reduce computation overhead during inference and improve overall efficiency.

**Initialize the compiler**: The initialization of the nncase compiler is to build a standardized environment for subsequent conversion work. The compiler completes the initialization process based on the previously configured compilation options.

**Import the original model**: The ONNX/TFLite models generated by current mainstream training frameworks (such as TensorFlow/PyTorch) contain generic operators, but KPU, as a dedicated accelerator, requires specific operator formats. This step transforms the original model into an optimizable intermediate representation for the compiler through model parsing and operator transformation, laying the foundation for subsequent hardware-related optimization.

**Quantization processing**: This is a key step to improve edge-side inference performance. Although our trained FP32 model has high accuracy, it has problems such as high computation latency and high memory consumption. By quantizing to INT8/INT16: it significantly reduces model size, improves computation speed (utilizing hardware fixed-point acceleration instructions), and reduces power consumption (decreasing memory bandwidth requirements). Note that quantization introduces accuracy loss, so a calibration dataset is needed to help the model determine the range to which the weights and activation values of each layer should be mapped during the quantization process, in order to retain more information and reduce quantization errors. The quantization process requires configuring quantization parameters and calibration data. See [Compilation Parameters Description](#compilation-parameters) for quantization parameters.

**Compile and generate kmodel**: Based on the aforementioned optimizations, the final generated kmodel is deeply optimized and can be directly deployed to K230 devices for efficient inference.

#### Conversion Example

Let's take the **four-class printed digit recognition** scenario as an example and convert the ONNX model obtained above into a Kmodel. Here is the compilation example script:

```python
# 导入所需库
import os
import argparse
import numpy as np
from PIL import Image  # 用于图像读取和处理
import onnxsim         # ONNX 模型简化工具
import onnx            # ONNX 模型处理工具
import nncase          # nncase 编译器 SDK
import shutil
import math

def parse_model_input_output(model_file, input_shape):
    # 加载ONNX模型
    onnx_model = onnx.load(model_file)
    
    # 获取模型中所有输入节点名称
    input_all = [node.name for node in onnx_model.graph.input]
    
    # 获取模型中已经被初始化的参数（如权重等），这些不属于输入数据
    input_initializer = [node.name for node in onnx_model.graph.initializer]
    
    # 真实输入 = 所有输入 - 初始化器
    input_names = list(set(input_all) - set(input_initializer))
    
    # 从图中提取真实输入张量
    input_tensors = [node for node in onnx_model.graph.input if node.name in input_names]

    # 提取输入张量的名称、数据类型、形状等信息
    inputs = []
    for _, e in enumerate(input_tensors):
        onnx_type = e.type.tensor_type
        input_dict = {}
        input_dict['name'] = e.name
        # 转换为NumPy数据类型
        input_dict['dtype'] = onnx.mapping.TENSOR_TYPE_TO_NP_TYPE[onnx_type.elem_type]
        # 如果某维为0，说明ONNX模型未固定shape，使用传入的input_shape代替
        input_dict['shape'] = [(i.dim_value if i.dim_value != 0 else d) for i, d in zip(onnx_type.shape.dim, input_shape)]
        inputs.append(input_dict)

    return onnx_model, inputs

def onnx_simplify(model_file, dump_dir, input_shape):
    # 获取模型和输入形状信息
    onnx_model, inputs = parse_model_input_output(model_file, input_shape)

    # 自动推断缺失的shape信息
    onnx_model = onnx.shape_inference.infer_shapes(onnx_model)

    # 构造用于onnxsim的输入shape映射
    input_shapes = {input['name']: input['shape'] for input in inputs}

    # 简化模型
    onnx_model, check = onnxsim.simplify(onnx_model, input_shapes=input_shapes)
    assert check, "模型简化校验失败"

    # 保存简化后的模型
    model_file = os.path.join(dump_dir, 'simplified.onnx')
    onnx.save_model(onnx_model, model_file)
    return model_file

def read_model_file(model_file):
    with open(model_file, 'rb') as f:
        model_content = f.read()
    return model_content

def generate_data(shape, batch, calib_dir):
    # 获取数据集中的所有图片路径
    img_paths = [os.path.join(calib_dir, p) for p in os.listdir(calib_dir)]
    data = []

    for i in range(batch):
        assert i < len(img_paths), "校准图片数量不足"

        # 加载图片，转换为RGB格式
        img_data = Image.open(img_paths[i]).convert('RGB')

        # 按模型输入尺寸进行缩放
        img_data = img_data.resize((shape[3], shape[2]), Image.BILINEAR)

        # 转换为NumPy数组
        img_data = np.asarray(img_data, dtype=np.uint8)

        # 转换为 NCHW 格式
        img_data = np.transpose(img_data, (2, 0, 1))

        # 增加batch维度
        data.append([img_data[np.newaxis, ...]])

    return np.array(data)

def main():
    # 命令行参数定义
    parser = argparse.ArgumentParser(prog="nncase")
    parser.add_argument("--target", default="k230", type=str, help='编译目标，例如k230或cpu')
    parser.add_argument("--model", type=str, help='输入ONNX模型路径')
    parser.add_argument("--dataset_path", type=str, help='PTQ校准数据集路径')
    parser.add_argument("--input_width", type=int, default=320, help='模型输入宽度')
    parser.add_argument("--input_height", type=int, default=320, help='模型输入高度')
    parser.add_argument("--ptq_option", type=int, default=0, help='PTQ选项：0-5')

    args = parser.parse_args()

    # 输入尺寸向上对齐到32的整数倍，符合硬件要求
    input_width = int(math.ceil(args.input_width / 32.0)) * 32
    input_height = int(math.ceil(args.input_height / 32.0)) * 32
    input_shape = [1, 3, input_height, input_width]  # NCHW格式

    # 创建临时目录保存中间模型
    dump_dir = 'tmp'
    if not os.path.exists(dump_dir):
        os.makedirs(dump_dir)

    # 简化模型
    model_file = onnx_simplify(args.model, dump_dir, input_shape)

    # 编译选项设置
    compile_options = nncase.CompileOptions()
    compile_options.target = args.target                  # 指定目标平台
    compile_options.preprocess = True                     # 启用预处理
    compile_options.swapRB = False                        # 不交换RB通道
    compile_options.input_shape = input_shape             # 设置输入形状
    compile_options.input_type = 'uint8'                  # 输入图像数据类型
    compile_options.input_range = [0, 1]                  # 输入图像反量化范围
    compile_options.mean = [0, 0, 0]                      # 预处理均值
    compile_options.std = [1, 1, 1]                       # 标准差设为1，不进行归一化
    compile_options.input_layout = "NCHW"                 # 输入数据格式

    # 初始化编译器
    compiler = nncase.Compiler(compile_options)

    # 导入ONNX模型为IR
    model_content = read_model_file(model_file)
    import_options = nncase.ImportOptions()
    compiler.import_onnx(model_content, import_options)

    # PTQ选项设置（后训练量化）
    ptq_options = nncase.PTQTensorOptions()
    ptq_options.samples_count = 10  # 校准样本数量

    # 支持6种量化方案（根据精度与性能权衡选择）
    if args.ptq_option == 0:
        ptq_options.calibrate_method = 'NoClip'
        ptq_options.quant_type = 'uint8'
        ptq_options.w_quant_type = 'uint8'
    elif args.ptq_option == 1:
        ptq_options.calibrate_method = 'NoClip'
        ptq_options.quant_type = 'uint8'
        ptq_options.w_quant_type = 'int16'
    elif args.ptq_option == 2:
        ptq_options.calibrate_method = 'NoClip'
        ptq_options.quant_type = 'int16'
        ptq_options.w_quant_type = 'uint8'
    elif args.ptq_option == 3:
        ptq_options.calibrate_method = 'Kld'
        ptq_options.quant_type = 'uint8'
        ptq_options.w_quant_type = 'uint8'
    elif args.ptq_option == 4:
        ptq_options.calibrate_method = 'Kld'
        ptq_options.quant_type = 'uint8'
        ptq_options.w_quant_type = 'int16'
    elif args.ptq_option == 5:
        ptq_options.calibrate_method = 'Kld'
        ptq_options.quant_type = 'int16'
        ptq_options.w_quant_type = 'uint8'

    # 设置PTQ校准数据
    ptq_options.set_tensor_data(generate_data(input_shape, ptq_options.samples_count, args.dataset_path))

    # 应用PTQ
    compiler.use_ptq(ptq_options)

    # 编译模型
    compiler.compile()

    # 导出KModel文件
    base, ext = os.path.splitext(args.model)
    kmodel_name = base + ".kmodel"
    with open(kmodel_name, 'wb') as f:
        f.write(compiler.gencode_tobytes())

# Python程序主入口
if __name__ == '__main__':
    main()
```

Save the above code as the `to_kmodel.py` script, and use the following conversion command to complete the compilation:

```shell
# 你需要将onnx模型换成你训练好的模型
python to_kmodel.py --target k230 --model best.onnx --dataset_path test --input_width 320 --input_height 320 --ptq_option 0
```

Through the above code, we have successfully obtained the Kmodel model for recognizing four classes of digits. You may be curious: In the process of converting the model to Kmodel, what exactly do those parameters used mean? If I want to change a model for conversion in the future, do I need to change the parameters as well? Don't worry, the following chapters will guide you through the specific meaning of these conversion parameters, and teach you how to correctly configure them when converting other models, guiding you step by step without getting lost!

<a id="compilation-parameters"></a>

#### Compilation Parameters Description

Using `nncase compiler` to convert `tflite/onnx` models to `kmodel`, the key to the model conversion code is to configure the options according to your own needs, mainly `CompileOptions`, `PTQTensorOptions`, and `ImportOptions`.

The `nncase` user guide document can be found at: [github: user_guide](https://github.com/kendryte/nncase/tree/master/examples/user_guide) or [gitee: user_guide](https://gitee.com/kendryte/nncase/tree/master/examples/user_guide).

- **Compilation Options CompileOptions**

The `CompileOptions` class is used to configure `nncase` compilation options. The description of each property is as follows:

| Property Name | Type | Required | Description |
| :-- | :-: | :-: | --- |
| target | string | Yes | Specify the compilation target, e.g., 'cpu', 'k230' |
| dump_ir | bool | No | Specify whether to dump IR, default is False |
| dump_asm | bool | No | Specify whether to dump asm assembly file, default is False |
| dump_dir | string | No | After specifying the switches such as dump_ir above, specify the dump directory here, default is "" |
| input_file | string | No | When the ONNX model exceeds 2GB, used to specify the parameter file path, default is "" |
| preprocess | bool | No | Whether to enable preprocessing, default is False. The following parameters only take effect when `preprocess=True` |
| input_type | string | No | Specify the input data type when preprocessing is enabled, default is "float". When `preprocess` is `True`, it must be specified as "uint8" or "float32" |
| input_shape | list[int] | No | Specify the input data shape when preprocessing is enabled, default is []. It must be specified when `preprocess` is `True` |
| input_range | list[float] | No | Specify the floating-point range of the input data after dequantization when preprocessing is enabled, default is [ ]. It must be specified when `preprocess` is `True` and `input_type` is `uint8` |
| input_layout | string | No | Specify the layout of the input data, default is "" |
| swapRB | bool | No | Whether to reverse the data in the `channel` dimension, default is False |
| mean | list[float] | No | Preprocessing normalization parameter mean, default is [0,0,0] |
| std | list[float] | No | Preprocessing normalization parameter variance, default is [1,1,1] |
| letterbox_value | float | No | Specify the padding value of the preprocessing letterbox, default is 0 |
| output_layout | string | No | Specify the layout of the output data, default is "" |
| shape_bucket_enable | bool | Yes | Whether to enable the ShapeBucket function, default is False. Takes effect when `dump_ir=True` |
| shape_bucket_range_info | Dict[str, [int, int]] | Yes | The range of variables in each input shape dimension information, the minimum value must be greater than or equal to 1 |
| shape_bucket_segments_count | int | Yes | The range of input variables is divided into several segments |
| shape_bucket_fix_var_map | Dict[str, int] | No | Fix the variable in the shape dimension information to a specific value |

For the configuration description of preprocessing, please refer to the API documentation: [nncase Model Compilation API Manual Preprocessing Flow](https://www.kendryte.com/k230_rtos/zh/main/api_reference/nncase/nncase_compile.html#id2). Encapsulating part of the preprocessing operations inside the model can improve the preprocessing efficiency during inference on the development board. The supported preprocessing includes: `swapRB`(RGB->BGR or BGR->RGB), `Transpose`(NHWC->NCHW or NCHW->NHWC), `Normalization` (subtract mean and divide by variance), `Dequantize`, etc. For example: the onnx model requires the input to be `RGB`, but the image we read using `opencv` is `BGR`. Normally, the preprocessing for onnx model inference requires us to first convert `BGR` to `RGB` for use by the onnx model. When converting to kmodel, we can set `swapRB` to `True`, so that the kmodel itself contains the preprocessing step of swapping the `RB` channel. When performing the preprocessing of kmodel inference, we can ignore the step of swapping the `RB` channel and put this step inside the kmodel.

- **Import Options ImportOptions**

The ImportOptions class is used to configure nncase import options and configure the model to be converted by the compiler. `tflite/onnx` can be configured. The usage example is as follows:

```python
# Read and import the tflite model
model_content = read_model_file(model)
compiler.import_tflite(model_content, import_options)

# Read and import the onnx model
model_content = read_model_file(model)
compiler.import_onnx(model_content, import_options)
```

- **Post-Training Quantization Options PTQTensorOptions**

The `PTQTensorOptions` class is used to configure `nncase PTQ` options:

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| samples_count | int | No | Specify the number of calibration sets used for quantization |
| calibrate_method | string | No | Specify the quantization method, optional 'NoClip' or 'Kld', default is 'Kld' |
| finetune_weights_method | string | No | Specify whether to fine-tune the weights, optional 'NoFineTuneWeights' or 'UseSquant', default is 'NoFineTuneWeights' |
| quant_type | string | No | Specify the data quantization type, optional 'uint8', 'int8', 'int16', `quant_type` and `w_quant_type` cannot both be 'int16' at the same time |
| w_quant_type | string | No | Specify the weight quantization type, optional 'uint8', 'int8', 'int16', `quant_type` and `w_quant_type` cannot both be 'int16' at the same time |
| quant_scheme | string | No | Path to the imported quantization parameter configuration file |
| quant_scheme_strict_mode | bool | No | Whether to strictly perform quantization according to quant_scheme |
| export_quant_scheme | bool | No | Whether to export the quantization parameter configuration file |
| export_weight_range_by_channel | bool | No | Whether to export weights quantization parameters in `bychannel` form, this parameter is recommended to be set to `True` |

For the specific usage flow of mixed quantization, see [MixQuant Description](https://github.com/kendryte/nncase/blob/release/2.0/docs/MixQuant.md).

For the configuration description of quantization, please refer to the table above. If the converted kmodel does not achieve the desired effect, you can modify the `quant_type` and `w_quant_type` parameters to change the quantization types of the model data and weights, but these two parameters cannot be set to `int16` at the same time.

- **Quantization Calibration Set Settings**

| Name | Type | Description |
| --- | --- | --- |
| data | List[List[np.ndarray]] | Read calibration data |

The calibration data used in the quantization process is set through the `set_tensor_data` method. The interface parameter type is `List[List[np.ndarray]]`. For example: if the model has one input and the calibration data amount is set to 10, the dimension of the passed-in calibration data is `[10,1,3,320,320]`; if the model has two inputs and the calibration data amount is set to 10, the dimension of the passed-in calibration data is `[[10,1,3,224,224],[10,1,3,320,320]]`.

### Using the nncase Simulator to Verify Conversion Results

Earlier we discussed how to convert a model into a Kmodel. Now we're going to "check up" on this model to see whether the conversion went well!

Since ONNX and Kmodel may differ in preprocessing, we need to prepare input data according to each model's own requirements. Then, run inference using both the ONNX model and the Kmodel, save the results, and compute the **Cosine Similarity** between them—this is essentially comparing how "similar" their outputs are.

In a nutshell: we want to see whether the converted Kmodel produces outputs similar to those of the original ONNX model. If the difference is too large, it suggests there may be issues during the conversion process, and we should go back and check the parameter settings～

After a successful model conversion, you can use `nncase.Simulator` to load the Kmodel locally on a PC for inference, and judge whether the Kmodel's output is correct by calculating the cosine similarity between the ONNX model and the Kmodel. **Note that this process runs on the local computer, not on the k230 development board.**

First, you need to install the ONNX-related packages in the Python environment:

```shell
pip install onnx==1.15.0
pip install onnxruntime==1.19.0
pip install onnxsim==0.4.36
```

To execute the simulator inference script, you need to add the nncase plugin environment variable:

- **linux**：

```shell
# 下述命令中的路径为安装 nncase 的 Python 环境的路径，请按照您的环境适配修改
export NNCASE_PLUGIN_PATH=$NNCASE_PLUGIN_PATH:/usr/local/lib/python3.9/site-packages/
export PATH=$PATH:/usr/local/lib/python3.9/site-packages/
source /etc/profile
```

- **windows**：

Adds the `Lib/site-packages` path to the system variable `Path` in the `Python` environment for the installation of `nncase`.

For the **4-class printed digit recognition** scenario, here is example code for verifying output similarity:

```python
import os
import cv2
import numpy as np
import onnxruntime as ort
import nncase
import math

def get_onnx_input(img_path,mean,std,model_input_size):
    # 读取图片，图片数据一般是RGB三通道，颜色范围为[0, 255.0]
    image_fp32=cv2.imread(img_path)
    # 如果模型输入要求是RGB的，则转换为RGB格式，如果要求是BGR的，则不需要转换
    image_fp32=cv2.cvtColor(image_fp32, cv2.COLOR_BGR2RGB)
    # 缩放成模型输入大小
    image_fp32 = cv2.resize(image_fp32, (model_input_size[0], model_input_size[1]))
    # 数据类型为float32,
    image_fp32 = np.asarray(image_fp32, dtype=np.float32)
    # 数据标准化,先归一化到[0,1]范围内，然后减均值除方差
    image_fp32/=255.0
    for i in range(3):
        image_fp32[:, :, i] -= mean[i]
        image_fp32[:, :, i] /= std[i]
    # 按照模型输入要求处理成NCHW排布或者NHWC排布
    image_fp32 = np.transpose(image_fp32, (2, 0, 1))
    return image_fp32.copy()

def get_kmodel_input(img_path,mean,std,model_input_size):
    # 读取图片，图片数据一般是RGB三通道，颜色范围为[0, 255.0]
    image_uint8=cv2.imread(img_path)
    # 如果模型输入要求是RGB的，则转换为RGB格式，如果要求是BGR的，则不需要转换
    image_uint8=cv2.cvtColor(image_uint8, cv2.COLOR_BGR2RGB)
    # 缩放成模型输入大小
    image_uint8 = cv2.resize(image_uint8, (model_input_size[0], model_input_size[1]))
    # 数据类型为uint8,因为转换kmodel的时候开启了预处理，并且设定了标准化参数，因此这里的输入就不需要实现标准化了
    image_uint8 = np.asarray(image_uint8, dtype=np.uint8)
    # 按照模型输入要求处理成NCHW排布或者NHWC排布
    image_uint8 = np.transpose(image_uint8, (2, 0, 1))
    return image_uint8.copy()

def onnx_inference(onnx_path,onnx_input_data):
    # 创建 ONNX 推理会话（加载模型）
    ort_session = ort.InferenceSession(onnx_path)
    # 获取模型输出名称列表，用于后续调用推理
    output_names = []
    model_outputs = ort_session.get_outputs()
    for i in range(len(model_outputs)):
        output_names.append(model_outputs[i].name)

    # 获取模型的输入信息
    model_input = ort_session.get_inputs()[0]             # 第一个输入（通常只有一个）
    model_input_name = model_input.name                   # 输入的名称（键）
    model_input_type = np.float32                         # 输入数据类型，这里假设是 float32
    model_input_shape = model_input.shape                 # 输入张量的形状（维度）

    # 处理输入数据,需确保和模型输入形状一致
    model_input_data = onnx_input_data.astype(model_input_type).reshape(model_input_shape)

    # 执行推理，传入输入名称和数据，返回所有输出结果
    onnx_results = ort_session.run(output_names, { model_input_name : model_input_data })
    return onnx_results

def kmodel_inference(kmodel_path,kmodel_input_data,model_input_size):
    # 初始化nncase 模拟器
    sim = nncase.Simulator()
    # 读取kmodel
    with open(kmodel_path, 'rb') as f:
        kmodel = f.read()
    # 加载kmodel
    sim.load_model(kmodel)
    # 读取输入数据
    input_shape = [1, 3, model_input_size[1], model_input_size[0]]
    dtype = sim.get_input_desc(0).dtype
    # 处理输入数据,需确保和模型输入形状一致
    kmodel_input = kmodel_input_data.astype(dtype).reshape(input_shape)
    # 设置模拟器输入tensor,此处为单输入
    sim.set_input_tensor(0, nncase.RuntimeTensor.from_numpy(kmodel_input))
    # 模拟器推理kmodel模型
    sim.run()
    # 获取推理输出
    kmodel_results = []
    for i in range(sim.outputs_size):
        kmodel_result = sim.get_output_tensor(i).to_numpy()  # 转换为numpy数组
        kmodel_results.append(kmodel_result)  # 保存到列表中
    return kmodel_results

def cosine_similarity(onnx_results,kmodel_results):
    output_size=len(kmodel_results)
    # 将每个输出展成一维，然后计算余弦相似度
    for i in range(output_size):
        onnx_i=np.reshape(onnx_results[i], (-1))
        kmodel_i=np.reshape(kmodel_results[i], (-1))
        cos = (onnx_i @ kmodel_i) / (np.linalg.norm(onnx_i, 2) * np.linalg.norm(kmodel_i, 2))
        print('output {0} cosine similarity : {1}'.format(i, cos))
    return

if __name__ == '__main__':
    img_path="test.jpg"
    mean=[0,0,0]
    std=[1,1,1]
    model_input_size=[320,320]
    # ONNX 模型文件
    onnx_model = "best.onnx"
    # kmodel 模型文件
    kmodel_path="best.kmodel"
    # 生成onnx模型输入数据
    onnx_input_data = get_onnx_input(img_path,mean,std,model_input_size)
    # 生成kmodel模型输入数据
    kmodel_input_data = get_kmodel_input(img_path,mean,std,model_input_size)
    # onnx模型推理
    onnx_results = onnx_inference(onnx_model,onnx_input_data)
    # kmodel模型推理
    nncase_results = kmodel_inference(kmodel_path,kmodel_input_data,model_input_size)
    # 计算输出相似度
    cosine_similarity(onnx_results,nncase_results)
```

Save the above code into a file, replace the model in the code with your own converted model, and run the script to obtain output similar to the following:

```shell
output 0 cosine similarity : 0.9995334148406982
```

Generally, we consider the model conversion successful when the similarity is greater than 0.99, and it is usable in real deployment scenarios.

#### Generating Input Data

⚠️ **Note**: When running inference with the ONNX model and the KModel, **you must carefully handle the preprocessing steps for the input data**. If the KModel has already encapsulated certain preprocessing operations, you do not need to manually perform these preprocessing steps on its input data before inference. However, when running inference with the ONNX model, all necessary preprocessing steps must be explicitly performed outside the model.

The preprocessing operations supported and encodable by KModel include:

- Channel order conversion (e.g., RGB ↔ BGR), corresponding to the `SwapRB` parameter;
- Layout conversion (NCHW ↔ NHWC), corresponding to the `input_shape` and `input_layout` parameters;
- Data standardization processing, depending on the `mean` and `std` parameters;
- Input dequantization processing, depending on the `input_type` and `input_range` parameters;

Refer to the following flowchart for the differences between the ONNX and KModel inference processes:

![inference_diff_onnx_kmodel](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/682d145bc0d1.png)

When running inference with the ONNX model, since it contains no preprocessing logic internally, the user must complete all required preprocessing steps before input.
For the KModel, if the `preprocess` option was enabled during model compilation, the related preprocessing operations will be automatically encapsulated inside the model, and the user no longer needs to perform them manually at inference time.
If `preprocess` was not enabled, its usage is the same as the ONNX model: all preprocessing still needs to be completed outside the model.

Based on the above flow, developers can construct inference data that conforms to the input specifications according to the model's requirements for use during inference.
**Please note: the data generation process must strictly comply with the model's requirements, and input processing flows may vary significantly between different models; they cannot be mixed.**

The following is example code for data preprocessing:

```python
def get_onnx_input(img_path,mean,std,model_input_size):
    # 读取图片，图片数据一般是RGB三通道，颜色范围为[0, 255.0]
    image_fp32=cv2.imread(img_path)
    # 如果模型输入要求是RGB的，则转换为RGB格式，如果要求是BGR的，则不需要转换
    image_fp32=cv2.cvtColor(image_fp32, cv2.COLOR_BGR2RGB)
    # 缩放成模型输入大小
    image_fp32 = cv2.resize(image_fp32, (model_input_size[0], model_input_size[1]))
    # 数据类型为float32,
    image_fp32 = np.asarray(image_fp32, dtype=np.float32)
    # 数据标准化,先归一化到[0,1]范围内，然后减均值除方差
    image_fp32/=255.0
    for i in range(3):
        image_fp32[:, :, i] -= mean[i]
        image_fp32[:, :, i] /= std[i]
    # 按照模型输入要求处理成NCHW排布或者NHWC排布
    image_fp32 = np.transpose(image_fp32, (2, 0, 1))
    return image_fp32.copy()

def get_kmodel_input(img_path,mean,std,model_input_size):
    # 读取图片，图片数据一般是RGB三通道，颜色范围为[0, 255.0]
    image_uint8=cv2.imread(img_path)
    # 如果模型输入要求是RGB的，则转换为RGB格式，如果要求是BGR的，则不需要转换
    image_uint8=cv2.cvtColor(image_uint8, cv2.COLOR_BGR2RGB)
    # 缩放成模型输入大小
    image_uint8 = cv2.resize(image_uint8, (model_input_size[0], model_input_size[1]))
    # 数据类型为uint8,因为转换kmodel的时候开启了预处理，并且设定了标准化参数，因此这里的输入就不需要实现标准化了
    image_uint8 = np.asarray(image_uint8, dtype=np.uint8)
    # 按照模型输入要求处理成NCHW排布或者NHWC排布
    image_uint8 = np.transpose(image_uint8, (2, 0, 1))
    return image_uint8.copy()
```

When running inference with the ONNX model and the KModel, there are several key differences in input data preprocessing, mainly reflected in the following aspects:

- **Standardization processing**: The ONNX model itself does not contain any preprocessing logic, so its input data must be standardized externally (e.g., subtract the mean and divide by the standard deviation). For the KModel, if normalization parameters (such as `mean` and `std`) were configured during model conversion, this standardization operation will be encapsulated inside the model, and **no repetition is needed before inference**.

- **Data type differences**: The ONNX model's input is typically of type `float32`, while the KModel's input type depends on the `input_type` (e.g., `uint8`) and `input_range` specified during model conversion. The KModel performs dequantization internally during inference, converting the integer type back to an approximate floating-point representation.

- **Channel order processing**: If `SwapRB` was not enabled during model conversion (i.e., the parameter is `False`), the input image's channel order needs to be converted from BGR to RGB during external preprocessing. If `SwapRB=True`, this channel conversion operation will be handled automatically inside the KModel, and **does not need to be performed externally**.

In summary, the external preprocessing required by the ONNX model equals the KModel's external preprocessing **plus** its internal preprocessing. The relationship between the two can be expressed as follows:

```shell
ONNX 模型外部预处理 = KModel 外部预处理 + KModel 内部预处理
```

#### Loading the ONNX Model and Running Inference

First, use the ONNX model to complete inference and obtain the ONNX model's inference results. Example code is as follows:

```python
def onnx_inference(onnx_path,onnx_input_data):
    # 创建 ONNX 推理会话（加载模型）
    ort_session = ort.InferenceSession(onnx_path)
    # 获取模型输出名称列表，用于后续调用推理
    output_names = []
    model_outputs = ort_session.get_outputs()
    for i in range(len(model_outputs)):
        output_names.append(model_outputs[i].name)

    # 获取模型的输入信息
    model_input = ort_session.get_inputs()[0]             # 第一个输入（通常只有一个）
    model_input_name = model_input.name                   # 输入的名称（键）
    model_input_type = np.float32                         # 输入数据类型，这里假设是 float32
    model_input_shape = model_input.shape                 # 输入张量的形状（维度）

    # 处理输入数据,需确保和模型输入形状一致
    model_input_data = onnx_input_data.astype(model_input_type).reshape(model_input_shape)

    # 执行推理，传入输入名称和数据，返回所有输出结果
    onnx_results = ort_session.run(output_names, { model_input_name : model_input_data })
    return onnx_results
```

#### Loading the Kmodel and Running Inference

Then, use the successfully converted Kmodel for inference to obtain the Kmodel's inference results. Example code is as follows:

```python
def kmodel_inference(kmodel_path,kmodel_input_data,model_input_size):
    # 初始化nncase 模拟器
    sim = nncase.Simulator()
    # 读取kmodel
    with open(kmodel_path, 'rb') as f:
        kmodel = f.read()
    # 加载kmodel
    sim.load_model(kmodel)
    # 读取输入数据
    input_shape = [1, 3, model_input_size[1], model_input_size[0]]
    dtype = sim.get_input_desc(0).dtype
    # 处理输入数据,需确保和模型输入形状一致
    kmodel_input = kmodel_input_data.astype(dtype).reshape(input_shape)
    # 设置模拟器输入tensor,此处为单输入
    sim.set_input_tensor(0, nncase.RuntimeTensor.from_numpy(kmodel_input))
    # 模拟器推理kmodel模型
    sim.run()
    # 获取推理输出
    kmodel_results = []
    for i in range(sim.outputs_size):
        kmodel_result = sim.get_output_tensor(i).to_numpy()  # 转换为numpy数组
        kmodel_results.append(kmodel_result)  # 保存到列表中
    return kmodel_results
```

#### Computing the Cosine Similarity of the Outputs

After obtaining the inference results from both the ONNX model and the Kmodel, compute the cosine similarity for each output one by one. Generally, when the similarity is above 0.99, the model conversion can be considered successful and the model is deployable. Example code is as follows:

```python
def cosine_similarity(onnx_results,kmodel_results):
    output_size=len(kmodel_results)
    # 将每个输出展成一维，然后计算余弦相似度
    for i in range(output_size):
        onnx_i=np.reshape(onnx_results[i], (-1))
        kmodel_i=np.reshape(kmodel_results[i], (-1))
        cos = (onnx_i @ kmodel_i) / (np.linalg.norm(onnx_i, 2) * np.linalg.norm(kmodel_i, 2))
        print('output {0} cosine similarity : {1}'.format(i, cos))
    return
```

## Model Deployment

```{note}
👉 Earlier we converted and validated the kmodel. The next step is of course — **let's get it running on the board!** In this chapter, we'll discuss how to load the model and perform inference using the nncase runtime API in the K230 MicroPython environment.

So here's the question: we have the model, but how do we prepare the input data? We need to process the input image according to the model's "taste", such as size, format, normalization, etc., to make sure it can "eat" correctly. Then we feed the processed data in and let the model start inference. After inference, the model gives us a bunch of "output results" — what do they mean? We need to parse them, for example to extract the class, coordinates, and other useful information.

Finally, of course, we won't keep it to ourselves! We'll display the recognized content on the screen, such as drawing boxes and labeling numbers, so that the entire process — from image acquisition, model inference, to result display — **flows smoothly as a complete pipeline!**

This chapter will walk you through this complete process and make the model really come "alive"～
```

For a practical AI program, it includes not only model inference, but also image input, pre- and post-processing programs, result display, and other different modules. The figure below shows a complete block diagram of a typical AI application:

![deploy_pipeline](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/dd5383ab43ed.png)

🚀 Deployment Process Explanation: Deployment can be understood as the process of "making the model truly work". Below we introduce it step by step following the process.

**1️⃣ Acquire Image Data (Input Data Source)**
We first need to get an image, usually captured in real-time from a camera, or we can load a test image locally. After getting the image, we will get an Image object. On the K230 development board, you usually get the image through sensor.snapshot().

**2️⃣ Construct Input Tensor (Prepare Data to Feed the Model)**
With the image, we're going to pack it into a format that models can handle. nncase_runtime. runtime_tensor. This step is to feed the model to a standard structure.

**3️⃣ Preprocessing (ai2d Module)**
The model has specific requirements for the input image, such as size, format, channel order, etc. In this step, we use the ai2d module to process the image tensor into the "look" the model requires.

**4️⃣ Model Inference (Using the KPU Inference Module)**
After the image is processed, it is fed into the KPU (K230's neural network acceleration module) for inference. The KPU returns a result tensor, which contains the model's output, such as detection boxes, classification probabilities, etc.

**5️⃣ Postprocessing (Extract Useful Information)**
The KPU output is a bunch of numbers, and we need to parse out the "good stuff". For example, what number was recognized? Where is the box on the image? These all need to be handled by postprocessing algorithms. For YOLO models, postprocessing includes confidence filtering, NMS (non-maximum suppression), etc.

**6️⃣ Display Recognition Results (Visualization)**
The last step is to "draw" out the recognized content! We can draw detection boxes, numeric labels, etc. on the screen to make the results clear at a glance. Generally, two layers are used for display: one is the original image, and the other is the recognition result (such as boxes and numbers). Overlaying them ensures a clearer and more flexible display.

Summary: The core process of deployment is: get image → process into input → feed to model → get result → interpret result → display it! Once this process runs through, your model is truly "online and working"! 🎉

💡 **Introduction to Fireware**: Please download the latest in `github` according to your development board type [PreRelease first](https://github.com/kendryte/canmv_k230/releases/tag/PreRelease) Make sure.**Latest Feature** Supported! Or self-compiled with the latest code, see:[Firmware Compilation](./userguide/how_to_build.md)。

### Get Input and Create Tensor

As we mentioned earlier, once the model is up and running, it needs input data to start inference, right? So where does this image data come from? In this section, we'll talk about — **how the image comes about, and how it is step by step transformed into a format the model can "eat"!**

There are actually three ways to get an image: you can use a local image pre-placed on the board (such as a test image you copied in advance), you can use the on-board MIPI camera to capture real-time images, or you can connect a UVC camera to get images. No matter which method you choose, in the end we all need to get an **Image object** — this is like the "raw material".

After getting the image, we can't feed it directly to the model. It needs to be "processed" in between! We'll use `ulab.numpy.ndarray` to convert the image into an array format, through which we can view information such as the channel order of the data.

Finally, we use the API provided by the `nncase_runtime` module to convert this array into a **tensor**. At this point the data is "packaged" and can be safely sent into the model for inference!

So what is a tensor? You can think of it as the "language" the model can understand — it's like a box that holds data. What the model takes in is a tensor, and what it spits out after inference is also a tensor. In the `nncase_runtime` module, this is encapsulated as `runtime_tensor`. As long as you construct it as required, you can use it directly — very convenient.

![image2tensor](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/159f6662a39b.png)

The figure above illustrates the process of acquiring the input image and creating a tensor. The model inference input is of type `nncase_runtime runtime_tensor`, which can be created from `ulab.numpy.ndarray` data. The `ulab.numpy.ndarray` data can come from an `Image` instance, and an `Image` instance can come from the following three sources:

- Image file
- MIPI camera
- UVC camera

This section provides a detailed introduction to these three input data sources.

#### Image File Input

Read an image from the development board, create an `Image` instance, and convert the `Image` instance to the `nncase_runtime tensor` type. The example code is as follows:

```python
import os,sys
import nncase_runtime as nn
import ulab.numpy as np
import time,image,random,gc

# Please copy the test image to the data directory on the development board yourself
img_path="/data/test.jpg"

# Use the image to create an Image instance of the jpeg type
img_data = image.Image(img_path)
print(img_data)
# Convert the image data into an Image instance in rgb888 format, where the data is in the RGB three-channel format with a color range of [0,255]
img_rgb888=img_data.to_rgb888()
print(img_rgb888)
# Convert the Image instance into a ulab.numpy.ndarray type, where the data is in HWC format
img_hwc=img_rgb888.to_numpy_ref()
print(img_hwc.shape)
# Obtain the shape in HWC layout, and use the transpose method of ulab.numpy to convert HWC to CHW layout
shape=img_hwc.shape
img_tmp = img_hwc.reshape((shape[0] * shape[1], shape[2]))
img_trans = img_tmp.transpose()
img_tmp=img_trans.copy()
img_chw=img_tmp.reshape((shape[2],shape[0],shape[1]))
print(img_chw.shape)
# Use CHW data to create an nncase_runtime runtime_tensor, which can be used for kmodel model inference
input_tensor=nn.from_numpy(img_chw)
print(type(input_tensor))
```

The IDE print information of the above code is as follows:

```shell
{"w":1024, "h":1024, "type":"jpeg", "size":200610}
{"w":1024, "h":1024, "type":"rgb888", "size":3145728}
(1024, 1024, 3)
(3, 1024, 1024)
<class 'runtime_tensor'>
```

#### MIPI Video Stream Input

The k230 Sensor module is responsible for image acquisition and data processing, and supports MIPI interface cameras. The MIPI camera can collect image data through the Sensor module. The Sensor module supports multi-channel image capture, and can convert the collected image data into `nncase_runtime runtime_tensor` type for kmodel inference. For the configuration and use of the Sensor module, please refer to the [Sensor API Documentation](./api/mpp/k230_canmv_sensor_module_api_manual.md).

🏷️ **Single-Channel Image Capture**

Each MIPI camera can output up to 3 image channels (each channel can have different resolutions or different formats).
Here we use one channel output as an example, and the data processing flow chart is shown in the figure below:

![1_chn_process](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/928b6059eea3.png)

The input data in the model inference process can also come from the video stream of the MIPI camera. In order to ensure that the output data is in CHW layout, we generally specify the camera output data format as `Sensor.RGBP888`. The code is as follows:

```python
import os,sys
from media.sensor import *
from media.media import *
import nncase_runtime as nn
import ulab.numpy as np
import time,image,random,gc

#-----------------------------Sensor initialization-------------------------------
# Define AI inference frame resolution
AI_RGB888P_WIDTH = ALIGN_UP(1280, 16)
AI_RGB888P_HEIGHT = 720

sensor = Sensor()
sensor.reset()
# Set horizontal mirroring and vertical flipping; the orientation differs by development board; configure these two parameters to orient the image correctly
#sensor.set_hmirror(False)
#sensor.set_vflip(False)

# Configure multi-channel image output for the sensor; each channel can have a different output image format and resolution; up to three channels can be output; refer to the Sensor API documentation
# Channel 1 is provided to the AI for algorithm processing, in RGB888P format
sensor.set_framesize(width = AI_RGB888P_WIDTH , height = AI_RGB888P_HEIGHT, chn=CAM_CHN_ID_1)
# Set the output image format for channel 1
sensor.set_pixformat(Sensor.RGBP888, chn=CAM_CHN_ID_1)

# MediaManager initialization
MediaManager.init()
# Start the sensor
sensor.run()
while True:
    #------------------------Dump a frame of image from the camera and process it----------------------------------
    print("-----------------------------------")
    # Dump one RGB888P-format Image frame from camera channel 1
    img=sensor.snapshot(chn=CAM_CHN_ID_1)
    print(img)
    # Convert to ulab.numpy.ndarray format data, CHW
    img_np=img.to_numpy_ref()
    print(img_np.shape)
    # Create nncase_runtime.runtime_tensor for subsequent preprocessing
    runtime_tensor=nn.from_numpy(img_np)
    print(type(runtime_tensor))
    print("-----------------------------------")

sensor.stop()
time.sleep_ms(50)
MediaManager.deinit()
nn.shrink_memory_pool()
```

The serial output of CanMV IDE is:

```shell
-----------------------------------
{"w":1280, "h":720, "type":"rgbp888", "size":2764800}
(3, 720, 1280)
<class 'runtime_tensor'>
-----------------------------------
-----------------------------------
{"w":1280, "h":720, "type":"rgbp888", "size":2764800}
(3, 720, 1280)
<class 'runtime_tensor'>
-----------------------------------
```

🏷️ **Dual-Channel Image Capture**

When performing AI model inference on edge devices, the **inference process usually takes a relatively long time** due to the large amount of model computation, ranging from a few milliseconds to hundreds of milliseconds. If a single-channel processing flow is used:

```text
图像采集 → 格式转换 → 数据预处理 → 模型推理 → 结果后处理 → 原图绘制 → 图像显示
```

This serial execution method will cause high image display latency. Especially when the model is large or system resources are limited, the frame update becomes noticeably slower, affecting the user experience.

To solve this problem, **it is recommended to use a dual-channel processing architecture**, that is, an asynchronous processing strategy of "**one channel for real-time display, the other channel for model inference**". This architecture processes image acquisition and model inference in parallel, effectively reducing display latency and improving picture smoothness. The dual-channel processing mechanism is as follows:

- **Display Channel**: Directly captures images and pushes them to the screen for low-latency real-time image display.
- **Inference Channel**: Independently captures images and executes the complete AI inference process (including format conversion, preprocessing, model inference, and postprocessing).
- **OSD Layer Composition**: The model inference results (such as detection boxes, key points, etc.) are drawn as an OSD layer, and then composited with the original image through hardware overlay before being output for display.

Although there will be a certain visual delay in the inference results (i.e., the detection box of the previous frame is displayed on the current frame image), the overall picture continuity is better and the user experience is smoother.

![2_chn_process](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/9a6786d388a1.png)

The code is as follows:

```python
import os,sys
from media.sensor import *
from media.display import *
from media.media import *
import nncase_runtime as nn
import ulab.numpy as np
import time,image,random,gc

#-----------------------------Sensor/Display initialization-------------------------------

# Define screen display resolution
DISPLAY_WIDTH = ALIGN_UP(800, 16)
DISPLAY_HEIGHT = 480

# Define AI inference frame resolution
AI_RGB888P_WIDTH = ALIGN_UP(1280, 16)
AI_RGB888P_HEIGHT = 720

sensor = Sensor()
sensor.reset()
# Set horizontal mirroring and vertical flipping; the orientation differs by board; configure these two parameters to orient the image correctly
#sensor.set_hmirror(False)
#sensor.set_vflip(False)

# Configure multi-channel image output for the sensor; each channel can have a different output image format and resolution; up to three channels can be output; refer to the Sensor API documentation
# Channel 0 is provided directly to display VO, in YUV420 format
sensor.set_framesize(width = DISPLAY_WIDTH, height = DISPLAY_HEIGHT,chn=CAM_CHN_ID_0)
sensor.set_pixformat(Sensor.YUV420SP,chn=CAM_CHN_ID_0)
# Channel 1 is provided to the AI for algorithm processing, in RGB888P format
sensor.set_framesize(width = AI_RGB888P_WIDTH , height = AI_RGB888P_HEIGHT, chn=CAM_CHN_ID_1)
# Set the output image format for channel 1
sensor.set_pixformat(Sensor.RGBP888, chn=CAM_CHN_ID_1)

# Bind the camera image from channel 0 to the screen to prevent the AI inference process on the other channel from being too slow and affecting the display process, resulting in stuttering
sensor_bind_info = sensor.bind_info(x = 0, y = 0, chn = CAM_CHN_ID_0)
Display.bind_layer(**sensor_bind_info, layer = Display.LAYER_VIDEO1)

# Initialize the OSD image and create a transparent image with the same resolution as the screen for drawing AI inference results
osd_img = image.Image(DISPLAY_WIDTH, DISPLAY_HEIGHT, image.ARGB8888)

# Set the display to LT9611; the default is 1920x1080
#Display.init(Display.LT9611,width=DISPLAY_WIDTH,height=DISPLAY_HEIGHT,osd_num=1, to_ide = True)
## If using an ST7701 LCD screen, the default is 800*480; 640*480 and others are also supported; refer to the Display module API documentation for details
Display.init(Display.ST7701, width=DISPLAY_WIDTH,height=DISPLAY_HEIGHT,osd_num=1, to_ide=True)

# Limit the frame rate of the bound channel to prevent the producer from running too fast
sensor._set_chn_fps(chn = CAM_CHN_ID_0, fps = Display.fps())

# media initialization
MediaManager.init()
# Start the sensor
sensor.run()
while True:
    #------------------------Dump a frame of image from the camera and process it----------------------------------
    print("---------------------------------")
    # Dump one RGB888P-format Image frame from camera channel 1
    img=sensor.snapshot(chn=CAM_CHN_ID_1)
    print(img)
    # Convert to ulab.numpy.ndarray format data, CHW
    img_np=img.to_numpy_ref()
    print(img_np.shape)
    # Create nncase_runtime.runtime_tensor for subsequent preprocessing
    runtime_tensor=nn.from_numpy(img_np)
    print(type(runtime_tensor))
    osd_img.clear()
    osd_img.draw_string_advanced( 20 , 20, 32, "Simulate drawing result here", color=(0,255,0))
    print("---------------------------------")
    #------------------------Display the detection box results on the screen----------------------------------------
    Display.show_image(osd_img)
    gc.collect()

sensor.stop()
Display.deinit()
time.sleep_ms(50)
MediaManager.deinit()
nn.shrink_memory_pool()
```

The serial output of CanMV IDE is:

```shell
---------------------------------
{"w":1280, "h":720, "type":"rgbp888", "size":2764800}
(3, 720, 1280)
<class 'runtime_tensor'>
---------------------------------
---------------------------------
{"w":1280, "h":720, "type":"rgbp888", "size":2764800}
(3, 720, 1280)
<class 'runtime_tensor'>
---------------------------------
```

#### UVC Video Stream Input

k230 MicroPython supports the USB camera after version 1.3. The UVC module provides camera detection, configuration and image collection functions to support the single camera operation. The captured video stream image can also be reasoned as an input to the KModel model. The UVC reasoning process is as follows:

![uvc_process](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/99bf4c229c83.png)

Here is the code to create `runtime_tensor`, and other steps are introduced in the following sections. The example code is as follows:

```python
from libs.Utils import *
import os,sys,ujson,gc,math, urandom
from media.display import *
from media.media import *
from media.uvc import *
import nncase_runtime as nn
import ulab.numpy as np
import image
from nonai2d import CSC

# Display screen resolution
DISPLAY_WIDTH = ALIGN_UP(800, 16)
DISPLAY_HEIGHT = 480

# Define the AI inference frame resolution; only resolutions supported by USB cameras are supported
AI_RGB888P_WIDTH = 640
AI_RGB888P_HEIGHT = 480

# The CSC module performs format conversion
csc = CSC(0, CSC.PIXEL_FORMAT_RGB_888)

# Display on the ST7701 LCD screen. The default is 800*480; 640*480 and others are also supported. For details, refer to the Display module API documentation
Display.init(Display.ST7701, width=DISPLAY_WIDTH, height=DISPLAY_HEIGHT, to_ide=True)

# MediaManager initialization
MediaManager.init()

# Wait for the USB camera to be detected
while True:
    plugin, dev = UVC.probe()
    if plugin:
        print(f"detect USB Camera {dev}")
        break
    time.sleep_ms(100)

# Set UVC output: 640x480 @ 30 FPS, MJPEG format
mode = UVC.video_mode(640, 480, UVC.FORMAT_MJPEG, 30)
succ, mode = UVC.select_video_mode(mode)
print(f"select mode success: {succ}, mode: {mode}")

# Start UVC
UVC.start(cvt=True)

while True:
    print("-------------------------------------------")
    # Get one frame from UVC
    img = UVC.snapshot()
    print(type(img))
    if img is not None:
        # CSC converts the image to RGB888
        img = csc.convert(img)
        print(img)
        # Convert to Ulab.Numpy.ndarray
        img_np_hwc = img.to_numpy_ref()
        print(img_np_hwc.shape)
        # HWC->CHW, use the hwc2chw method in libs.Utils
        img_np_chw = hwc2chw(img_np_hwc)
        print(img_np_chw.shape)
        # Create nncase_runtime.runtime_tensor
        runtime_tensor=nn.from_numpy(img_np_chw)
        print(type(runtime_tensor))
        ############################################
        # Model preprocessing -> inference -> postprocessing -> result rendering can be implemented here
        ############################################
        # Display the image on the screen
        Display.show_image(img)
        # Release the img cache
        img.__del__()
        gc.collect()
    print("-------------------------------------------")
Display.deinit()
csc.destroy()
UVC.stop()
time.sleep_ms(100)
MediaManager.deinit()
```

The serial output of CanMV IDE is:

```shell
-------------------------------------------
<class 'py_video_frame_info'>
{"w":640, "h":480, "type":"rgb888", "size":921600}
(480, 640, 3)
(3, 480, 640)
<class 'runtime_tensor'>
-------------------------------------------
-------------------------------------------
<class 'py_video_frame_info'>
{"w":640, "h":480, "type":"rgb888", "size":921600}
(480, 640, 3)
(3, 480, 640)
<class 'runtime_tensor'>
-------------------------------------------
```

### Image Tensor Preprocessing

We have previously successfully converted image data into a tensor, but here's the issue—this tensor may not match the model's "appetite." For example, the size might be wrong, or the color channels might be incorrect. At this point, it's our turn to process the tensor and transform it into a format acceptable by the model. This entire processing procedure is called "preprocessing," and the one that does this work is today's protagonist — the **ai2d module**!

**🛠️ Why Do We Need Preprocessing?**
Models are "picky eaters" — they only accept data of specific sizes and formats, for example: the input must be 320x320 in size; it must be in RGB order, not BGR; and whether channels come first (CHW) or last (HWC) must also match. If these don't match, recognition will fail, or the model may simply refuse to work and throw an error.

**⚡ ai2d Module: Hardware-Accelerated, Lightning-Fast Processing!**
ai2d is a module on the K230 platform specifically designed for image tensor preprocessing. It runs on hardware, is extremely fast, and is well-suited for embedded real-time tasks. It can help you complete operations such as: scaling, cropping, padding, affine transformations, etc., so that image data is processed into tensor data that meets the model's input requirements.

The figure below shows the input/output flow and format of preprocessing via the ai2d module on the K230 platform:

![preprocess](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/a57682171f6d.png)

#### Introduction to the Preprocessing Process

When deploying a model, the `runtime_tensor` of the input image does not necessarily conform to the model's input specifications. For example, the image captured by the camera might be `1280×720`, while the model's input requires `320×320`. In this case, the image needs to be **preprocessed**.

Preprocessing operations include but are not limited to the following common methods:

- **Resize**: Adjust the original image to the size required by the model's input;
- **Crop**: Retain the key region of the image and remove redundant parts;
- **Normalization**: Map pixel values to a specified interval (such as `[0, 1]` or `[-1, 1]`);
- **Padding**: Perform edge padding to maintain the image's aspect ratio and avoid stretching distortion.

The specific preprocessing methods to be used should be set according to the **ONNX model's training preprocessing flow**. At the same time, during the process of converting the ONNX model to KModel, some preprocessing steps (such as normalization, color channel conversion, etc.) can be encapsulated into the model through compiler parameters. These operations **do not need to be re-implemented** during deployment and are automatically completed by KModel.

> ⚠️ **Note**:
> A clear understanding of the preprocessing flow is required, especially when performing image **Aspect Ratio Padding**, where users can choose different strategies:
>
> - **Two-sided padding**: Pad both the top/bottom and left/right sides of the image to center the image;
> - **One-sided padding**: Pad only on one side of the image (e.g., top/left or bottom/right) to maintain alignment on one edge.
>
> Different padding methods will affect the coordinate restoration logic of the model inference output. Therefore, in the post-processing stage, it is necessary to **match the corresponding coordinate transformation rules** to ensure that the results are correctly mapped back to the original image.

#### Introduction to the ai2d Module

In the MicroPython solution, common image preprocessing operations are typically hardware-accelerated through the `nncase_runtime.ai2d` module. This module supports five main preprocessing methods, including:

- **Resize**
- **Crop**
- **Pad**
- **Affine**
- **Shift**

Use the `ai2d` module to effectively reduce the CPU operating burden and improve the efficiency of pre-processing and apply to image fit-out operations before model reasoning. The relevant API method is described in official documents:[ai2d API document](./api/nncase/k230_canmv_nncase_runtime_api_manual.md#nncase_runtimeai2d)。

```{attention}
(1) **Affine and Resize are mutually exclusive**: They cannot be enabled simultaneously; only one geometric transformation can be selected.  
(2) **Shift only supports Raw16 input format**, used for high-bit shift operations of specific formats.  
(3) **Pad Value is configured per channel**: A list consistent with the number of input image channels should be provided. For example, an RGB image requires padding values for three channels.  
(4) **The execution order is Crop → Shift → Resize/Affine → Pad**: This order must be followed when configuring multiple preprocessing steps. If the preprocessing flow does not match this order, it is recommended to initialize multiple `ai2d` instances and complete the required processing step by step.
```

By properly configuring the `ai2d` module, efficient and flexible image preprocessing can be achieved to meet the input data requirements of different models.

Here, taking the aspect-ratio scaled padding preprocessing process used in the **printed digit recognition** task as an example, the usage of the `ai2d` module is introduced. The **core code** (this code is for illustration only and cannot be run directly) is as follows:

```python
import os,sys
import nncase_runtime as nn
import ulab.numpy as np
import time,image,random,gc

# Calculate the padding scaling ratio and the padding sizes in the four directions: top, bottom, left, and right. This is one-sided padding, with the top and left padding sizes both set to 0, and padding applied at the bottom and right.
def letterbox_pad_param(input_size,output_size):
    ratio_w = output_size[0] / input_size[0]  # Width scaling ratio
    ratio_h = output_size[1] / input_size[1]   # Height scaling ratio
    ratio = min(ratio_w, ratio_h)  # Take the smaller scaling ratio
    new_w = int(ratio * input_size[0])  # New width
    new_h = int(ratio * input_size[1])  # New height
    dw = (output_size[0] - new_w) / 2  # Width difference
    dh = (output_size[1] - new_h) / 2  # Height difference
    top = int(round(0))
    bottom = int(round(dh * 2 + 0.1))
    left = int(round(0))
    right = int(round(dw * 2 - 0.1))
    return top, bottom, left, right,ratio


# Define the AI inference frame resolution
AI_RGB888P_WIDTH = ALIGN_UP(1280, 16)
AI_RGB888P_HEIGHT = 720

# Model input resolution
model_input_size=[320,320]

# Assume that there is an image tensor of size [AI_RGB888P_WIDTH,AI_RGB888P_HEIGHT], which can be obtained from the data source in the previous section
ai2d_input_tensor
# Initialize an empty tensor for ai2d output
input_init_data = np.ones((1,3,model_input_size[1],model_input_size[0]),dtype=np.uint8)
ai2d_output_tensor = nn.from_numpy(input_init_data)

#------------------------Configure the ai2d preprocessing method----------------------------------------
# Initialize ai2d preprocessing and configure ai2d pad+resize preprocessing. The input resolution of the preprocessing process is the image resolution, and the output resolution is the required model input resolution, implementing tensor->ai2d preprocess->tensor->kmodel
ai2d=nn.ai2d()
# Configure the input and output data types and formats of the ai2d module
ai2d.set_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)
# Calculate the padding sizes required in the four directions according to the long-side ratio
top,bottom,left,right,ratio=letterbox_pad_param([AI_RGB888P_WIDTH,AI_RGB888P_HEIGHT],model_input_size)
# Set the pad parameters, including the padding sizes in the top, bottom, left, and right directions and the specific pixel values for padding the three channels
ai2d.set_pad_param(True,[0,0,0,0,top,bottom,left,right], 0, [128,128,128])
# Set the resize parameters and configure the interpolation method
ai2d.set_resize_param(True,nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)
# Set the input and output dimensions of the ai2d module and build the builder instance
ai2d_builder = ai2d.build([1,3,AI_RGB888P_HEIGHT,AI_RGB888P_WIDTH], [1,3,model_input_size[1],model_input_size[0]])

#------------------------Execute the ai2d preprocessing steps----------------------------------------
# Execute the preprocessing process
ai2d_builder.run(ai2d_input_tensor, ai2d_output_tensor)
# Convert the preprocessed runtime_tensor into the ulab.numpy.ndarray format
ai2d_output_np=ai2d_output_tensor.to_numpy()
print("ai2d output shape:",ai2d_output_np.shape)

# Exit the loop and release resources
del ai2d
nn.shrink_memory_pool()
```

The shape of the preprocessed data is as follows:

```shell
ai2d output shape: (1, 3, 320, 320)
```

#### Ai2d Module in AIDemo

Based on the interfaces provided by the `nncase_runtime` module, the application layer performs **secondary encapsulation** of `nncase_runtime.ai2d`. Its underlying implementation is the same as using `nncase_runtime.ai2d` directly.

The encapsulation module is located at `/sdcard/libs/AI2D.py` after flashing the firmware. For the provided interfaces, see: [ai2d_module_api_manual](./api/aidemo/ai2d_module_api_manual.md).

To help users better implement the preprocessing process, the Ai2d documentation provides examples for the five preprocessing methods and visualizes the processing results. For example documentation, see the link: [Ai2d Example Documentation](./example/ai/ai2d_examples.md).

### KPU Inference

We have already preprocessed the image and the input tensor is ready—now it's finally time for the **main character to appear**, that is, our "Neural Network Acceleration Unit"—**KPU**!

KPU is the hardware accelerator on the K230 specifically designed to run neural network models. Its job is: **Give me the model, and I'll handle the inference!**
However, before we start, we need to tell it: Hey, which model am I using! So you need to put the `.kmodel` file into the K230 board in advance, and then load this model into KPU in the code.

Next, we need to set up the input—the tensor we previously processed using the ai2d module comes into play, serving as the model input passed to KPU. Then, we can let KPU start running the model at lightning speed!

Once the model finishes running, KPU will return the result to us. This result is an **output tensor**, which contains the raw data inferred by the model. However, this format is not human-readable or easy to use, so we need to do another step of "translation": convert the output tensor into an array format like `ulab.numpy.ndarray` to facilitate subsequent analysis, such as determining which number is recognized and its position, etc.

The following figure shows the process of using KPU to perform model inference. The model inference process includes loading the model, setting the model input, executing the model inference, and obtaining the model output:

![kpu_run](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/262abdc53cda.png)

KPU is an acceleration engine specifically designed for deep learning, accelerating the computation process of neural network models. In MicroPython, the `nncase_runtime.kpu` module provides interfaces for invoking the KPU inference model. The API documentation for this module can be found at the link: [nncase_runtime API documentation](./api/nncase/k230_canmv_nncase_runtime_api_manual.md).

Here is the core code for using the `nncase_runtime.kpu` module for KPU inference (this code is for illustration only and cannot be run directly):

```python
import os,sys
import nncase_runtime as nn
import ulab.numpy as np
import time,image,random,gc
from libs.Utils import *

# 假设这里有一个ai2d模块处理完成后的tensor
ai2d_output_tensor

#-----------------------------AI模型初始化+推理部分-------------------------------
# Kmodel模型路径
kmodel_path="/sdcard/best.kmodel"

# 创建kpu实例
kpu=nn.kpu()
# 加载kmodel模型
kpu.load_kmodel(kmodel_path)

# 设置kpu的第0个输入为ai2d预处理后的tensor，如果有多个，可以依次设置
kpu.set_input_tensor(0,ai2d_output_tensor)
# 在kpu上执行模型推理
kpu.run()
#------------------------获取模型推理结束的输出----------------------------------------
# 获取模型推理的输出tensor，并将其转换成ulab.numpy.ndarray数据进行后处理
results=[]
for i in range(kpu.outputs_size()):
    output_i_tensor = kpu.get_output_tensor(i)
    result_i = output_i_tensor.to_numpy()
    print(f"output {i}:",result_i.shape)
    results.append(result_i)
    del output_i_tensor
del ai2d
del kpu
time.sleep_ms(50)
nn.shrink_memory_pool()
```

For the **four-class printed digit recognition task**, the kpu model inference has only one output, with output shape [1,8,2100]. The output data shape is shown below:

![output_shape](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/5276f4bf5f71.png)

### Post-processing

The model inference is done! KPU gave us a long string of "numeric arrays" as results, but don't get too excited—these numbers look meaningless at first glance. So, the next task is to **translate these data into content that humans can understand**, such as: which numbers appear in the image? Where are they? How reliable is the recognition result?

For example, the output shape of our "four-class printed digit recognition" model is `[1, 8, 2100]`, meaning there are a total of 2100 candidate boxes, each described by 8 numbers. What are they specifically? The first 4 are the box positions (X, Y coordinates of the center point, plus width and height), and the last 4 are the "scores" for the four digits (0, 1, 2, 3), which represent the model's confidence in judging each class.

The first step we need to do is to pick the highest score from these 4 scores, get its class index and the corresponding score, which represents which digit this box is most likely to be, and how confident the model is that it's this digit.

Then, we need to process the positions. The model outputs the box as "center point + width and height", but we are usually more accustomed to using the "top-left coordinate + bottom-right coordinate" format, which is more convenient for subsequent NMS operations.

So what is NMS (Non-Maximum Suppression)? You can think of it as "deduplication". Sometimes the model is too "enthusiastic" and outputs multiple boxes for the same digit, and we don't need that many—we only keep the one with the highest score, and delete all the other overlapping ones, leaving it clean! This step is called NMS, and almost all object detection model post-processing includes this step, which is very critical!

Finally, there's another detail: the model performs inference on the input size, for example, we input a 320×320 image, but the original image may be of a different size, so we also need to "restore" these coordinates proportionally to the original image to correctly draw boxes.

After these operations, we have transformed a pile of "mystery numbers" from the model output into clear recognition results: **which digits appear in the image, where they are, how reliable the recognition is, and the boxes are drawn!** This step is the legendary "post-processing" stage, and the entire process is truly complete!

The following figure illustrates the main work of the post-processing process:

![postprocess](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/97e39e174ae7.png)

After the model inference is complete, the model output `tensor` is converted into `ulab.numpy.ndarray` format and stored in `results`. Users can implement post-processing according to the needs of the application scenario. For example, post-processing the output of the YOLOv8 model to obtain the coordinates and class information of the detection boxes. First, you need to understand the meaning of the output. For the output of [1,8,2100], 8 indicates that 4 of the data are coordinate information and 4 are the scores of the classes. The post-processing process needs to find the class index and class score with the highest score, and restore the coordinate information to the original image size using the ratio calculated during preprocessing, converting it from the **center point + width and height format** to the **top-left and bottom-right coordinate format**. Then, use the confidence threshold to filter out some boxes, and use the NMS (Non-Maximum Suppression) method to filter out redundant overlapping boxes. The final result is the detection box information based on the original image. For the **four-class printed digit recognition**, we provide the MicroPython **core code** for the post-processing of this task (this code is for illustration only and cannot be run directly) as follows:

```python
import os,sys
import nncase_runtime as nn
import ulab.numpy as np
import time,image,random,gc
from libs.Utils import *

# Implementation of non-maximum suppression for multi-object detection
def nms(boxes,scores,thresh):
    """Pure Python NMS baseline."""
    x1,y1,x2,y2 = boxes[:, 0],boxes[:, 1],boxes[:, 2],boxes[:, 3]
    areas = (x2 - x1 + 1) * (y2 - y1 + 1)
    order = np.argsort(scores,axis = 0)[::-1]
    keep = []
    while order.size > 0:
        i = order[0]
        keep.append(i)
        new_x1,new_y1,new_x2,new_y2,new_areas = [],[],[],[],[]
        for order_i in order:
            new_x1.append(x1[order_i])
            new_x2.append(x2[order_i])
            new_y1.append(y1[order_i])
            new_y2.append(y2[order_i])
            new_areas.append(areas[order_i])
        new_x1 = np.array(new_x1)
        new_x2 = np.array(new_x2)
        new_y1 = np.array(new_y1)
        new_y2 = np.array(new_y2)
        xx1 = np.maximum(x1[i], new_x1)
        yy1 = np.maximum(y1[i], new_y1)
        xx2 = np.minimum(x2[i], new_x2)
        yy2 = np.minimum(y2[i], new_y2)
        w = np.maximum(0.0, xx2 - xx1 + 1)
        h = np.maximum(0.0, yy2 - yy1 + 1)
        inter = w * h
        new_areas = np.array(new_areas)
        ovr = inter / (areas[i] + new_areas - inter)
        new_order = []
        for ovr_i,ind in enumerate(ovr):
            if ind < thresh:
                new_order.append(order[ovr_i])
        # Store box indices here; use uint16 to prevent overflow when the number of boxes exceeds 255 (ulab supports uint8/int8/uint16/int16/float)
        order = np.array(new_order,dtype=np.uint16)
    return keep

# Assume results contains the model inference output data
results=[]

#------------------------Post-processing steps for inference output----------------------------------------
# The model output contains only one item, i.e., the shape of results[0] is [1, 8，2100], converted to [2100,8] to conveniently process each box sequentially
output_data=results[0][0].transpose()
# The first four values of each box are the center point coordinates and width and height
boxes_ori = output_data[:,0:4]
# The remaining values are the scores for each class; use argmax to find the class index and score with the highest score
class_ori = output_data[:,4:]
class_res=np.argmax(class_ori,axis=-1)
scores_ = np.max(class_ori,axis=-1)
# Filter boxes by confidence threshold (discard those below the threshold), and process the coordinates as x1,y1,x2,y2, which are the top-left and bottom-right coordinates of the box; note the scale transformation, converting the input-resolution coordinates (model_input_size) to the original-image coordinates (AI_RGB888P_WIDTH,AI_RGB888P_HEIGHT)
boxes,inds,scores=[],[],[]
for i in range(len(boxes_ori)):
    if scores_[i]>confidence_threshold:
        x,y,w,h=boxes_ori[i][0],boxes_ori[i][1],boxes_ori[i][2],boxes_ori[i][3]
        x1 = int((x - 0.5 * w)/ratio)
        y1 = int((y - 0.5 * h)/ratio)
        x2 = int((x + 0.5 * w)/ratio)
        y2 = int((y + 0.5 * h)/ratio)
        boxes.append([x1,y1,x2,y2])
        inds.append(class_res[i])
        scores.append(scores_[i])
# If boxes remain after the first filtering pass, continue processing the next frame
if len(boxes)!=0:
    # Convert the list to ulab.numpy.ndarray for convenient processing
    boxes = np.array(boxes)
    scores = np.array(scores)
    inds = np.array(inds)
    # NMS process, removing redundant overlapping boxes; keep is the list of indices of the remaining boxes after NMS
    keep = nms(boxes,scores,nms_threshold)
    dets = np.concatenate((boxes, scores.reshape((len(boxes),1)), inds.reshape((len(boxes),1))), axis=1)
    # Get the final detection box results
    det_res = []
    for keep_i in keep:
        det_res.append(dets[keep_i])
    det_res = np.array(det_res)
    print("boxes number:",det_res.shape[0])
```

The above code provides the post-processing steps for the YOLOv8 four-class printed digit recognition model. The post-processing here is entirely implemented using MicroPython modules, and the efficiency is not high.

In response to this characteristic, we use C++ to encapsulate the YOLO-related post-processing. YOLO-related models can use this method, refer to: [yolo_battle](./example/ai/yolo_battle.md).

### Result Drawing

Now we have the recognition results! We know the "identity" and "position" of each digit, and the next step is to make these results **"visible"**—that is, draw detection boxes on the image, label the digits, and tell everyone: "Look! There's a 1 here!" "That's a 3 over there!"

However, things are not that simple—your model recognizes on a 320×320 image, but the screen may be 800×480, 1920×1080, or even other sizes. If you draw the model's boxes directly on the screen, the positions may all be skewed! So we need to do a very important thing: **map the image coordinates to screen coordinates**, that is, convert the box positions proportionally so that they fit just right on the screen.

When drawing these recognition information, we generally don't modify the original image directly, but create a **transparent layer called OSD (On-Screen Display) that is the same size as the screen**, like sticking a glass film on a photo, and we draw boxes and label classes on this layer without affecting the picture underneath.

The last step is to overlay this OSD layer with the original image and display them together on the screen! This way you can clearly see: each digit has been recognized, and the boxes are drawn properly!

The following figure shows the process of drawing results:

![draw_result](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/388cdce4fc79.png)

By **Print numeric recognition in four categories**, the coordinates of the detection frames that we calculate are based on input resolution, and if we want to display them on the screen, we need to convert the scales, for example, to the coordinates below the resolution of the screen, and then draw the effects into an initial transparent image. `osd_img` Go on, then call. `Display` Modules `show_image` method to achieve the display. The core code is given here (this code is only illustrative and cannot be run directly) as follows:

```python
import os,sys
from media.display import *
import ulab.numpy as np
import time,image,random,gc
from libs.Utils import *

#-----------------------------Display initialization section-------------------------------

# Define the screen display resolution
DISPLAY_WIDTH = ALIGN_UP(800, 16)
DISPLAY_HEIGHT = 480

# Define the AI inference frame resolution
AI_RGB888P_WIDTH = ALIGN_UP(1280, 16)
AI_RGB888P_HEIGHT = 720
labels=["0","1","2","3"]
max_boxes_num = 30
# Get the color values
colors=get_colors(len(labels))

# OSD image initialization, create a transparent image of the same size as the screen resolution for drawing AI inference results
osd_img = image.Image(DISPLAY_WIDTH, DISPLAY_HEIGHT, image.ARGB8888)

# Set to st7701, default 800*480
Display.init(Display.ST7701,width=DISPLAY_WIDTH,height=DISPLAY_HEIGHT,osd_num=1, to_ide = True)

# Here, take the first max_boxes_num boxes to prevent the number of boxes from being too large
det_res = det_res[:max_boxes_num, :]
#------------------------Drawing detection box results----------------------------------------
osd_img.clear()
# Process each box separately, converting the original image coordinates (AI_RGB888P_WIDTH,AI_RGB888P_HEIGHT) into display screen coordinates (DISPLAY_WIDTH,DISPLAY_HEIGHT)
for det in det_res:
    x_1, y_1, x_2, y_2 = map(lambda pos: int(round(pos, 0)), det[:4])
    draw_x= int(x_1 * DISPLAY_WIDTH // AI_RGB888P_WIDTH)
    draw_y= int(y_1 * DISPLAY_HEIGHT // AI_RGB888P_HEIGHT)
    draw_w = int((x_2 - x_1) * DISPLAY_WIDTH // AI_RGB888P_WIDTH)
    draw_h = int((y_2 - y_1) * DISPLAY_HEIGHT // AI_RGB888P_HEIGHT)
    osd_img.draw_rectangle(draw_x,draw_y, draw_w, draw_h, color=colors[int(det[5])],thickness=4)
    osd_img.draw_string_advanced( draw_x , max(0,draw_y-50), 24, labels[int(det[5])] + " {0:.3f}".format(det[4]), color=colors[int(det[5])])
#------------------------Displaying detection box results on the screen----------------------------------------
Display.show_image(osd_img)
```

Through the above steps, we have basically completed the complete steps of developing an application using MicroPython. Users need to have a good understanding of the entire process of model inference starting from model conversion.

### Display Device Introduction

For display output, K230 provides three display devices that you can choose to use `HDMI/LCD Screen/IDE` one of the three ways. The API document for the corresponding module is linked to:[Display Module API Document](./api/mpp/k230_canmv_display_module_api_manual.md). The three approaches are described below:

🏷️ **HDMI**: The device type is `LT9611`, and you can refer to the API documentation to check the supported resolution, frame rate, number of osd, and whether to display synchronously with the IDE during initialization. In dual-channel AI inference, an OSD transparent image of the same size as the screen display resolution is generally created for drawing inference results. When calling the `Display.show_image` interface, you need to pay attention to the layer number of the OSD display. OSD only supports display in the four layers `LAYER_OSD0`/`LAYER_OSD1`/`LAYER_OSD2`/`LAYER_OSD3`. The example code is as follows:

```python
import os,sys
from media.display import *
from media.media import *

# 定义屏幕显示分辨率
DISPLAY_WIDTH = ALIGN_UP(800, 16)
DISPLAY_HEIGHT = 480

# OSD图像初始化,创建一帧和屏幕分辨率同样大的透明图像，用于绘制AI推理结果
osd_img = image.Image(DISPLAY_WIDTH, DISPLAY_HEIGHT, image.ARGB8888)

# 设置为LT9611显示，默认1920x1080
Display.init(Display.LT9611,width=DISPLAY_WIDTH,height=DISPLAY_HEIGHT,osd_num=1, to_ide = True)

MediaManager.init()
```

🏷️ **LCD**: The device type is `ST7701` or `HX8399`, and you can refer to the API documentation to check the supported resolution, frame rate, number of osd, and whether to display synchronously with the IDE during initialization. In dual-channel AI inference, an OSD transparent image of the same size as the screen display resolution is generally created for drawing inference results. When calling the `Display.show_image` interface, you need to pay attention to the layer number of the OSD display. OSD only supports display in the four layers `LAYER_OSD0`/`LAYER_OSD1`/`LAYER_OSD2`/`LAYER_OSD3`. The example code is as follows:

```python
import os,sys
from media.display import *
from media.media import *

# 定义屏幕显示分辨率
DISPLAY_WIDTH = ALIGN_UP(800, 16)
DISPLAY_HEIGHT = 480

# OSD图像初始化,创建一帧和屏幕分辨率同样大的透明图像，用于绘制AI推理结果
osd_img = image.Image(DISPLAY_WIDTH, DISPLAY_HEIGHT, image.ARGB8888)

## 如果使用ST7701的LCD屏幕显示，默认800*480,还支持640*480等，具体参考Display模块API文档
Display.init(Display.ST7701, width=DISPLAY_WIDTH,height=DISPLAY_HEIGHT,osd_num=1, to_ide=True)

MediaManager.init()
```

🏷️ **CanMV IDE preview window**: The device type `VIRT` allows you to view the resolution, frame rate, number of osd supported at initialization by reference to the API document. This mode only allows you to view image effects in the IDE top right preview window and not display content on the external screen. Users can be configured between [64,64] and [4096,4096] and frame rate 1 to 200. The following is an example code:

```python
import os,sys
from media.display import *
from media.media import *

# 定义屏幕显示分辨率
DISPLAY_WIDTH = ALIGN_UP(800, 16)
DISPLAY_HEIGHT = 480

# OSD图像初始化,创建一帧和屏幕分辨率同样大的透明图像，用于绘制AI推理结果
osd_img = image.Image(DISPLAY_WIDTH, DISPLAY_HEIGHT, image.ARGB8888)

## 如果使用VIRT在CanMV IDE上显示
Display.init(Display.VIRT, width=DISPLAY_WIDTH,height=DISPLAY_HEIGHT,osd_num=1)

MediaManager.init()
```

🏷️ **CanMV IDE Preview Image**: The device type is `VIRT`, and you can refer to the API documentation to check the supported resolution, frame rate, and number of osd during initialization. In this mode, the image effect is only viewed in the preview window in the upper right corner of the IDE, and is not displayed on an external screen. Users use the `image` instance to call `compress_for_ide()` to display a static image in the CanMV IDE preview window. The example code is as follows:

```python
import os,sys
import image

#-----------------------------读取图片部分-------------------------------
# 请自行将测试图片拷贝到开发板data目录下
img_path="/data/test.jpg"

# 使用图片创建Image实例，类型为jpeg
img_data = image.Image(img_path)
# 将图片数据转换成rgb888格式的Image实例，该类型数据是RGB三通道，颜色范围为[0,255]
img_rgb888=img_data.to_rgb888()

img_rgb888.compress_for_ide()
```

### Class Printed Digit Recognition Deployment Code

We have prepared a complete "0", "1", "2", "3" four-class printed digit recognition example code for you, which **not only supports single image inference**, but also **supports continuous recognition of real-time video streams**! Whether you want to test the model effect on static images, or perform real-time detection after connecting the camera, you can get started quickly. You only need to use the `kmodel` exported in the previous steps, and with the example scripts we provide, you can easily deploy and run on the K230 development board!

If you want to verify the recognition accuracy and positioning effect of the model on images, you can directly run our **image recognition code**; if you want to experience the "video effect" during the recognition process in real time, try the **dual-channel video recognition code** to see if the boxes can accurately track the digits when they appear on the screen!

Next, you can boldly try the deployment process, feel the running effect of K230 edge AI, and AI can read the digital world you photographed!

#### Image Recognition Code

Here is the complete **4-class printed digit recognition** image inference code. You can use the kmodel obtained from the above steps for testing:

```python
import os,sys
from media.sensor import *
from media.display import *
from media.media import *
import nncase_runtime as nn
import ulab.numpy as np
import time,image,random,gc
from libs.Utils import *

#-----------------------------Other necessary methods---------------------------------------------
# Multi-object detection: implementation of the non-maximum suppression method
def nms(boxes,scores,thresh):
    """Pure Python NMS baseline."""
    x1,y1,x2,y2 = boxes[:, 0],boxes[:, 1],boxes[:, 2],boxes[:, 3]
    areas = (x2 - x1 + 1) * (y2 - y1 + 1)
    order = np.argsort(scores,axis = 0)[::-1]
    keep = []
    while order.size > 0:
        i = order[0]
        keep.append(i)
        new_x1,new_y1,new_x2,new_y2,new_areas = [],[],[],[],[]
        for order_i in order:
            new_x1.append(x1[order_i])
            new_x2.append(x2[order_i])
            new_y1.append(y1[order_i])
            new_y2.append(y2[order_i])
            new_areas.append(areas[order_i])
        new_x1 = np.array(new_x1)
        new_x2 = np.array(new_x2)
        new_y1 = np.array(new_y1)
        new_y2 = np.array(new_y2)
        xx1 = np.maximum(x1[i], new_x1)
        yy1 = np.maximum(y1[i], new_y1)
        xx2 = np.minimum(x2[i], new_x2)
        yy2 = np.minimum(y2[i], new_y2)
        w = np.maximum(0.0, xx2 - xx1 + 1)
        h = np.maximum(0.0, yy2 - yy1 + 1)
        inter = w * h
        new_areas = np.array(new_areas)
        ovr = inter / (areas[i] + new_areas - inter)
        new_order = []
        for ovr_i,ind in enumerate(ovr):
            if ind < thresh:
                new_order.append(order[ovr_i])
        # Store the box indices here; use uint16 to avoid overflow when the number of boxes exceeds 255 (ulab supports uint8/int8/uint16/int16/float)
        order = np.array(new_order,dtype=np.uint16)
    return keep

# Calculate the padding scaling ratio and the top, bottom, left, and right padding sizes
def letterbox_pad_param(input_size,output_size):
    ratio_w = output_size[0] / input_size[0]  # Width scaling ratio
    ratio_h = output_size[1] / input_size[1]   # Height scaling ratio
    ratio = min(ratio_w, ratio_h)  # Use the smaller scaling ratio
    new_w = int(ratio * input_size[0])  # New width
    new_h = int(ratio * input_size[1])  # New height
    dw = (output_size[0] - new_w) / 2  # Width difference
    dh = (output_size[1] - new_h) / 2  # Height difference
    top = int(round(0))
    bottom = int(round(dh * 2 + 0.1))
    left = int(round(0))
    right = int(round(dw * 2 - 0.1))
    return top, bottom, left, right,ratio


if __name__=="__main__":
    # Please copy the test image to the development board's sdcard directory yourself
    img_path="/sdcard/test.jpg"

    # Create an Image instance from the image; the type is jpeg
    img_data = image.Image(img_path)
    img_width=img_data.width()
    img_height=img_data.height()
    # Convert the image data into an rgb888 Image instance; this data type has three RGB channels, with the color range at [0,255]
    img_rgb888=img_data.to_rgb888()
    # Convert the Image instance into the ulab.numpy.ndarray type; this data is in HWC layout
    img_hwc=img_rgb888.to_numpy_ref()
    # Obtain the shape in HWC layout and use ulab.numpy's transpose method to convert HWC to CHW layout
    shape=img_hwc.shape
    img_tmp = img_hwc.reshape((shape[0] * shape[1], shape[2]))
    img_trans = img_tmp.transpose()
    img_tmp=img_trans.copy()
    img_chw=img_tmp.reshape((shape[2],shape[0],shape[1]))
    # Use CHW data to create an nncase_runtime runtime_tensor for kmodel inference
    ai2d_input_tensor=nn.from_numpy(img_chw)


    #-----------------------------AI model initialization-------------------------------
    # Kmodel path
    kmodel_path="/sdcard/best.kmodel"
    # Class labels
    labels = ["0","1","2","3"]
    # Model input resolution
    model_input_size=[320,320]
    # Other parameter settings, including the threshold and maximum number of detection boxes
    confidence_threshold = 0.5
    nms_threshold = 0.4
    max_boxes_num = 30
    # Colors for boxes of different classes
    colors=get_colors(len(labels))

    # Initialize ai2d preprocessing and configure ai2d padding+resize preprocessing; the preprocessing input resolution is the image resolution, and the output resolution is the resolution required by the model input, implementing the image->preprocess->model process
    ai2d=nn.ai2d()
    # Configure the input and output data types and formats of the ai2d module
    ai2d.set_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)
    # Set the padding parameters: the top, bottom, left, and right padding sizes and the specific padding values for the three channels
    top,bottom,left,right,ratio=letterbox_pad_param([img_width,img_height],model_input_size)
    ai2d.set_pad_param(True,[0,0,0,0,top,bottom,left,right], 0, [128,128,128])
    # Set the resize parameters and configure the interpolation method
    ai2d.set_resize_param(True,nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)
    # Set the input and output dimensions of the ai2d module and build the builder instance
    ai2d_builder = ai2d.build([1,3,img_height,img_width], [1,3,model_input_size[1],model_input_size[0]])
    # Initialize an empty tensor for the ai2d output
    input_init_data = np.ones((1,3,model_input_size[1],model_input_size[0]),dtype=np.uint8)
    kpu_input_tensor = nn.from_numpy(input_init_data)

    # Create a kpu instance
    kpu=nn.kpu()
    # Load the kmodel
    kpu.load_kmodel(kmodel_path)

    #------------------------Preprocessing before inference----------------------------------------
    # Execute the preprocessing process
    ai2d_builder.run(ai2d_input_tensor, kpu_input_tensor)
    #------------------------Use kpu to complete model inference--------------------------------------
    # Set the 0th input of kpu to the tensor after ai2d preprocessing; if there are multiple inputs, they can be set sequentially
    kpu.set_input_tensor(0,kpu_input_tensor)
    # Perform model inference on the kpu
    kpu.run()
    #------------------------Get the output after model inference----------------------------------------
    # Get the output tensor of the model inference and convert it into ulab.numpy.ndarray data for post-processing
    results=[]
    for i in range(kpu.outputs_size()):
        output_i_tensor = kpu.get_output_tensor(i)
        result_i = output_i_tensor.to_numpy()
        results.append(result_i)
        del output_i_tensor
    #------------------------Post-processing of the inference output----------------------------------------
    # The model has only one output, that is, the shape of results[0] is [1, 8，2100]; convert it to [2100,8] to conveniently process each box in sequence
    output_data=results[0][0].transpose()
    # The first four data items of each box are the center-point coordinates and width and height
    boxes_ori = output_data[:,0:4]
    # The remaining data are the scores for each class; use argmax to find the class number and score with the highest score
    class_ori = output_data[:,4:]
    class_res=np.argmax(class_ori,axis=-1)
    scores_ = np.max(class_ori,axis=-1)
    # Filter boxes using the confidence threshold (discard those below the confidence threshold), and process the coordinates as x1,y1,x2,y2, representing the upper-left and lower-right coordinates of the box; note the proportional transformation from the input resolution coordinates (model_input_size) to the original image coordinates (img_width,img_height)
    boxes,inds,scores=[],[],[]
    for i in range(len(boxes_ori)):
        if scores_[i]>confidence_threshold:
            x,y,w,h=boxes_ori[i][0],boxes_ori[i][1],boxes_ori[i][2],boxes_ori[i][3]
            x1 = int((x - 0.5 * w)/ratio)
            y1 = int((y - 0.5 * h)/ratio)
            x2 = int((x + 0.5 * w)/ratio)
            y2 = int((y + 0.5 * h)/ratio)
            boxes.append([x1,y1,x2,y2])
            inds.append(class_res[i])
            scores.append(scores_[i])
    #If there are boxes after the first filtering round, continue processing the next frame
    if len(boxes)!=0:
        # Convert the list to ulab.numpy.ndarray for convenient processing
        boxes = np.array(boxes)
        scores = np.array(scores)
        inds = np.array(inds)
        # NMS process; remove redundant overlapping boxes, and keep is the index list after NMS removes overlapping boxes
        keep = nms(boxes,scores,nms_threshold)
        dets = np.concatenate((boxes, scores.reshape((len(boxes),1)), inds.reshape((len(boxes),1))), axis=1)
        # Obtain the final detection box results
        det_res = []
        for keep_i in keep:
            det_res.append(dets[keep_i])
        det_res = np.array(det_res)
        # Keep the first max_box_num entries to prevent too many detection boxes
        det_res = det_res[:max_boxes_num, :]
        #------------------------Draw the detection box results----------------------------------------
        # Process and draw each box separately
        for det in det_res:
            x_1, y_1, x_2, y_2 = map(lambda pos: int(round(pos, 0)), det[:4])
            draw_x= int(x_1)
            draw_y= int(y_1)
            draw_w = int((x_2 - x_1))
            draw_h = int((y_2 - y_1))
            img_rgb888.draw_rectangle(draw_x,draw_y, draw_w, draw_h, color=colors[int(det[5])],thickness=4)
            img_rgb888.draw_string_advanced( draw_x , max(0,draw_y-50), 24, "Class:"+labels[int(det[5])] + "  Score:{0:.3f}".format(det[4]), color=colors[int(det[5])])
        #------------------------Display the detection box results on the screen----------------------------------------
        img_rgb888.compress_for_ide()
    #Release resources
    del ai2d
    del kpu
    del ai2d_input_tensor
    del kpu_input_tensor
    nn.shrink_memory_pool()
    gc.collect()
```

#### Dual-Channel Video Recognition Code

Here is the complete **4-class printed digit recognition** video inference code. You can use the kmodel obtained from the above steps for testing:

```python
import os,sys
from media.sensor import *
from media.display import *
from media.media import *
import nncase_runtime as nn
import ulab.numpy as np
import time,image,random,gc
from libs.Utils import *

#-----------------------------其他必要方法---------------------------------------------
# 多目标检测 非最大值抑制方法实现
def nms(boxes,scores,thresh):
    """Pure Python NMS baseline."""
    x1,y1,x2,y2 = boxes[:, 0],boxes[:, 1],boxes[:, 2],boxes[:, 3]
    areas = (x2 - x1 + 1) * (y2 - y1 + 1)
    order = np.argsort(scores,axis = 0)[::-1]
    keep = []
    while order.size > 0:
        i = order[0]
        keep.append(i)
        new_x1,new_y1,new_x2,new_y2,new_areas = [],[],[],[],[]
        for order_i in order:
            new_x1.append(x1[order_i])
            new_x2.append(x2[order_i])
            new_y1.append(y1[order_i])
            new_y2.append(y2[order_i])
            new_areas.append(areas[order_i])
        new_x1 = np.array(new_x1)
        new_x2 = np.array(new_x2)
        new_y1 = np.array(new_y1)
        new_y2 = np.array(new_y2)
        xx1 = np.maximum(x1[i], new_x1)
        yy1 = np.maximum(y1[i], new_y1)
        xx2 = np.minimum(x2[i], new_x2)
        yy2 = np.minimum(y2[i], new_y2)
        w = np.maximum(0.0, xx2 - xx1 + 1)
        h = np.maximum(0.0, yy2 - yy1 + 1)
        inter = w * h
        new_areas = np.array(new_areas)
        ovr = inter / (areas[i] + new_areas - inter)
        new_order = []
        for ovr_i,ind in enumerate(ovr):
            if ind < thresh:
                new_order.append(order[ovr_i])
        # 这里存的是框索引，用uint16避免框数超过255时溢出（ulab支持uint8/int8/uint16/int16/float）
        order = np.array(new_order,dtype=np.uint16)
    return keep

# 计算padding缩放比例和上下左右padding大小
def letterbox_pad_param(input_size,output_size):
    ratio_w = output_size[0] / input_size[0]  # 宽度缩放比例
    ratio_h = output_size[1] / input_size[1]   # 高度缩放比例
    ratio = min(ratio_w, ratio_h)  # 取较小的缩放比例
    new_w = int(ratio * input_size[0])  # 新宽度
    new_h = int(ratio * input_size[1])  # 新高度
    dw = (output_size[0] - new_w) / 2  # 宽度差
    dh = (output_size[1] - new_h) / 2  # 高度差
    top = int(round(0))
    bottom = int(round(dh * 2 + 0.1))
    left = int(round(0))
    right = int(round(dw * 2 - 0.1))
    return top, bottom, left, right,ratio


#-----------------------------Sensor/Display初始化部分-------------------------------

# 定义屏幕显示分辨率
DISPLAY_WIDTH = ALIGN_UP(800, 16)
DISPLAY_HEIGHT = 480

# 定义AI推理帧分辨率
AI_RGB888P_WIDTH = ALIGN_UP(1280, 16)
AI_RGB888P_HEIGHT = 720

sensor = Sensor()
sensor.reset()
# 设置水平镜像和垂直翻转，不同板子的方向不同，通过配置这两个参数使画面转正
#sensor.set_hmirror(False)
#sensor.set_vflip(False)

# 配置sensor的多通道出图，每个通道的出图格式和分辨率可以不同，最多可以出三路图，参考sensor API文档
# 通道0直接给到显示VO，格式为YUV420
sensor.set_framesize(width = DISPLAY_WIDTH, height = DISPLAY_HEIGHT,chn=CAM_CHN_ID_0)
sensor.set_pixformat(Sensor.YUV420SP,chn=CAM_CHN_ID_0)
# 通道1给到AI做算法处理，格式为RGB888P
sensor.set_framesize(width = AI_RGB888P_WIDTH , height = AI_RGB888P_HEIGHT, chn=CAM_CHN_ID_1)
sensor.set_pixformat(Sensor.RGBP888, chn=CAM_CHN_ID_1)

# 绑定通道0的摄像头图像到屏幕，防止另一个通道的AI推理过程太慢影响显示过程，导致出现卡顿效果
sensor_bind_info = sensor.bind_info(x = 0, y = 0, chn = CAM_CHN_ID_0)
Display.bind_layer(**sensor_bind_info, layer = Display.LAYER_VIDEO1)

# OSD图像初始化,创建一帧和屏幕分辨率同样大的透明图像，用于绘制AI推理结果
osd_img = image.Image(DISPLAY_WIDTH, DISPLAY_HEIGHT, image.ARGB8888)

## 设置为LT9611显示，默认1920x1080
#Display.init(Display.LT9611,width=DISPLAY_WIDTH,height=DISPLAY_HEIGHT,osd_num=1, to_ide = True)
# 如果使用ST7701的LCD屏幕显示，默认800*480,还支持640*480等，具体参考Display模块API文档
Display.init(Display.ST7701, width=DISPLAY_WIDTH,height=DISPLAY_HEIGHT,osd_num=1, to_ide=True)

# 限制bind通道的帧率，防止生产者太快
sensor._set_chn_fps(chn = CAM_CHN_ID_0, fps = Display.fps())


#-----------------------------AI模型初始化部分-------------------------------
# Kmodel模型路径
kmodel_path="/sdcard/best.kmodel"
# 类别标签
labels = ["0","1","2","3"]
# 模型输入分辨率
model_input_size=[320,320]
# 其它参数设置，包括阈值、最大检测框数量等
confidence_threshold = 0.3
nms_threshold = 0.4
max_boxes_num = 50
# 不同类别框的颜色
colors=get_colors(len(labels))

# 初始化ai2d预处理，并配置ai2d padding+resize预处理，预处理过程输入分辨率为图片分辨率，输出分辨率模型输入的需求分辨率，实现image->preprocess->model的过程
ai2d=nn.ai2d()
# 配置ai2d模块的输入输出数据类型和格式
ai2d.set_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)
# 设置padding的参数，上下左右padding的大小和三个通道padding的具体值
top,bottom,left,right,ratio=letterbox_pad_param([AI_RGB888P_WIDTH,AI_RGB888P_HEIGHT],model_input_size)
ai2d.set_pad_param(True,[0,0,0,0,top,bottom,left,right], 0, [128,128,128])
# 设置resize参数，配置插值方法
ai2d.set_resize_param(True,nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)
# 设置ai2d模块的输入输出维度，并构建builder实例
ai2d_builder = ai2d.build([1,3,AI_RGB888P_HEIGHT,AI_RGB888P_WIDTH], [1,3,model_input_size[1],model_input_size[0]])
# 初始化一个空的tensor，用于ai2d输出和kpu输入，因为一般ai2d的输出会直接送给kpu，因此这里使用一个变量共用
input_init_data = np.ones((1,3,model_input_size[1],model_input_size[0]),dtype=np.uint8)
kpu_input_tensor = nn.from_numpy(input_init_data)


# 创建kpu实例
kpu=nn.kpu()
# 加载kmodel模型
kpu.load_kmodel(kmodel_path)

# media初始化
MediaManager.init()
# 启动sensor
sensor.run()
# 测试帧率
fps = time.clock()
while True:
    fps.tick()
    #------------------------从摄像头dump一帧图像并处理----------------------------------
    # 从摄像头1通道dump一帧RGB888P格式的Image图像
    img=sensor.snapshot(chn=CAM_CHN_ID_1)
    # 转换成ulab.numpy.ndarray格式的数据，CHW
    img_np=img.to_numpy_ref()
    # 创建nncase_runtime.tensor用于给到ai2d进行预处理
    ai2d_input_tensor=nn.from_numpy(img_np)
    #------------------------推理前的预处理步骤----------------------------------------
    # 执行预处理过程
    ai2d_builder.run(ai2d_input_tensor, kpu_input_tensor)
    #------------------------使用kpu完成模型推理--------------------------------------
    # 设置kpu的第0个输入为ai2d预处理后的tensor，如果有多个，可以依次设置
    kpu.set_input_tensor(0,kpu_input_tensor)
    # 在kpu上执行模型推理
    kpu.run()
    #------------------------获取模型推理结束的输出----------------------------------------
    # 获取模型推理的输出tensor，并将其转换成ulab.numpy.ndarray数据进行后处理
    results=[]
    for i in range(kpu.outputs_size()):
        output_i_tensor = kpu.get_output_tensor(i)
        result_i = output_i_tensor.to_numpy()
        results.append(result_i)
        del output_i_tensor
    #------------------------推理输出的后处理步骤----------------------------------------
    # YOLOv8检测模型输出只有1个，也就是results[0]的shape为[1,box_dim，box_num]，results[0][0]表示[box_dim,box_num]，转换成[box_num,box_dim]方便依次处理每个框
    output_data=results[0][0].transpose()
    # 每个框前四个数据为中心点坐标和宽高
    boxes_ori = output_data[:,0:4]
    # 剩余数据为每个类别的分数，通过argmax找到分数最大的类别编号和分数值
    class_ori = output_data[:,4:]
    class_res=np.argmax(class_ori,axis=-1)
    scores_ = np.max(class_ori,axis=-1)
    # 通过置信度阈值筛选框（小于置信度阈值的丢弃），同时处理坐标为x1,y1,x2,y2，为框的左上和右下的坐标,注意比例变换，将输入分辨率坐标(model_input_size)转换成原图坐标(AI_RGB888P_WIDTH,AI_RGB888P_HEIGHT)
    boxes,inds,scores=[],[],[]
    for i in range(len(boxes_ori)):
        if scores_[i]>confidence_threshold:
            x,y,w,h=boxes_ori[i][0],boxes_ori[i][1],boxes_ori[i][2],boxes_ori[i][3]
            x1 = int((x - 0.5 * w)/ratio)
            y1 = int((y - 0.5 * h)/ratio)
            x2 = int((x + 0.5 * w)/ratio)
            y2 = int((y + 0.5 * h)/ratio)
            boxes.append([x1,y1,x2,y2])
            inds.append(class_res[i])
            scores.append(scores_[i])
    osd_img.clear()
    #如果第一轮筛选后有框，继续下一帧处理
    if len(boxes)!=0:
        # 将list转换成ulab.numpy.ndarray方便处理
        boxes = np.array(boxes)
        scores = np.array(scores)
        inds = np.array(inds)
        # NMS过程,去除重叠的冗余框，keep为NMS去除重叠框后的索引列表
        keep = nms(boxes,scores,nms_threshold)
        dets = np.concatenate((boxes, scores.reshape((len(boxes),1)), inds.reshape((len(boxes),1))), axis=1)
        # 得到最后的检测框的结果
        det_res = []
        for keep_i in keep:
            det_res.append(dets[keep_i])
        det_res = np.array(det_res)
        # 去前max_box_num个，防止检测框过多
        det_res = det_res[:max_boxes_num, :]
        #------------------------绘制检测框结果----------------------------------------
        osd_img.clear()
        # 分别处理每一个框，将原图坐标(AI_RGB888P_WIDTH,AI_RGB888P_HEIGHT)转换成显示屏幕坐标(DISPLAY_WIDTH,DISPLAY_HEIGHT)
        for det in det_res:
            x_1, y_1, x_2, y_2 = map(lambda pos: int(round(pos, 0)), det[:4])
            draw_x= int(x_1 * DISPLAY_WIDTH // AI_RGB888P_WIDTH)
            draw_y= int(y_1 * DISPLAY_HEIGHT // AI_RGB888P_HEIGHT)
            draw_w = int((x_2 - x_1) * DISPLAY_WIDTH // AI_RGB888P_WIDTH)
            draw_h = int((y_2 - y_1) * DISPLAY_HEIGHT // AI_RGB888P_HEIGHT)
            osd_img.draw_rectangle(draw_x,draw_y, draw_w, draw_h, color=colors[int(det[5])],thickness=4)
            osd_img.draw_string_advanced( draw_x , max(0,draw_y-50), 24, "类别:"+labels[int(det[5])] + " 分数:{0:.3f}".format(det[4]), color=colors[int(det[5])])
    #------------------------在屏幕显示检测框结果----------------------------------------
    Display.show_image(osd_img)
    print("det fps:",fps.fps())
    gc.collect()

#退出循环，释放资源
del ai2d
del kpu
sensor.stop()
Display.deinit()
time.sleep_ms(50)
MediaManager.deinit()
nn.shrink_memory_pool()
```

## YOLO Deployment Library

YOLO is a commonly used model in vision tasks, supporting classification, detection, segmentation, rotated object detection, keypoint detection, and other tasks. We selected the classic YOLOv5, YOLOv8, YOLO11, and YOLO26 from the YOLO series models as the foundation, and encapsulated the corresponding MicroPython deployment library (`libs/YOLO.py`) to facilitate users in quickly deploying YOLO models. For details, see the link: [yolo_battle](./example/ai/yolo_battle.md), and see the API documentation: [YOLO Module API Manual](./api/aidemo/yolo_module_api_manual.md).

### YOLOv5 Cat-Dog Classification

Deploy a cat-dog classification model based on YOLOv5 on K230.

#### YOLOv5 Source Code and Training Environment Setup

For setting up the `YOLOv5` training environment, please refer to [ultralytics/yolov5: YOLOv5 🚀 in PyTorch > ONNX > CoreML > TFLite (github.com)](https://github.com/ultralytics/yolov5)

```shell
git clone https://github.com/ultralytics/yolov5.git
cd yolov5
pip install -r requirements.txt
```

If you have already set up the environment, please ignore this step.

#### Training Data Preparation

Please download the provided sample dataset. The sample dataset uses cat-dog classification as the scenario and is trained using YOLOv5.

```shell
cd yolov5
wget https://download.kendryte.com/developer/k230/yolo_dataset/cat_dog.zip
unzip cat_dog.zip
```

⚠️ **For Windows systems, please directly copy the link to the browser to download and extract it to the corresponding directory**.

If you have already downloaded the data, please ignore this step.

#### Using YOLOv5 to Train the Cat-Dog Classification Model

Execute the command in the `yolov5` directory to train the cat-dog classification model using `yolov5`:

```shell
python classify/train.py --model yolov5n-cls.pt --data cat_dog --epochs 100 --batch-size 8 --imgsz 224 --device '0'
```

#### Convert Cat-Dog Classification kmodel

Model conversion requires installing the following libraries in the training environment:

```shell
# Linux platform: nncase and nncase-kpu can be installed online; nncase-2.x requires installing dotnet-7
sudo apt-get install -y dotnet-sdk-7.0
pip install --upgrade pip
pip install nncase==2.11.0
pip install nncase-kpu==2.11.0

# Windows platform: Please install dotnet-7 and add environment variables yourself. Installing nncase online with pip is supported, but the nncase-kpu library requires offline installation. Download nncase_kpu-2.*-py2.py3-none-win_amd64.whl from https://github.com/kendryte/nncase/releases
# Enter the corresponding python environment and use pip to install it in the download directory of nncase_kpu-2.*-py2.py3-none-win_amd64.whl
pip install nncase_kpu-2.*-py2.py3-none-win_amd64.whl

# Other libraries used by the script besides nncase and nncase-kpu include:
pip install onnx==1.15.0
pip install onnxruntime==1.19.0
pip install onnxsim==0.4.36
```

Download the script tool and extract the model conversion script tool `test_yolov5.zip` to the `yolov5` directory;

```shell
wget https://download.kendryte.com/developer/k230/yolo_files/test_yolov5.zip
unzip test_yolov5.zip
```

As ordered, yes. `runs/train-cls/exp/weights` Down `pt` Model Export First As `onnx` Model, convert to `kmodel` Models:

```shell
# Export onnx; please choose the pt model path yourself
python export.py --weight runs/train-cls/exp/weights/best.pt --imgsz 224 --batch 1 --include onnx
cd test_yolov5/classify
# Replace the images in the test directory with part of your own training data. Please choose the kmodel and onnx model paths yourself. The generated kmodel is in the same directory as the onnx model
python to_kmodel.py --target k230 --model ../../runs/train-cls/exp/weights/best.onnx --dataset ../test --input_width 224 --input_height 224 --ptq_option 0
cd ../../
```

💡 **Model Conversion Script (to_kmodel.py) Parameter Description**:

| Parameter Name | Description | Notes | Type |
| --- | --- | --- | --- |
| target | Target Platform | Options are k230/cpu, corresponding to k230 kpu and cpu; | str |
| model | Model Path | The path of the ONNX model to be converted; | str |
| dataset | Calibration Image Set | Image data used for model conversion, used in the quantization stage, can be taken from a portion of the training data | str |
| input_width | Input Width | Width of the model input | int |
| input_height | Input Height | Height of the model input | int |
| ptq_option | Quantization Method | Quantization strategies are `Kld` and `NoClip`, combining data and weights quantization precision, 0 is `NoClip`+[uint8,uint8], 1 is `NoClip`+[uint8,int16], 2 is `NoClip`+[int16,uint8], 3 is `Kld`+[uint8,uint8], 4 is `Kld`+[uint8,int16], 5 is `Kld`+[int16,uint8] | 0/1/2/3/4/5 |

#### Deploying Models on k230 Using MicroPython

##### Flash Image and Install CanMV IDE

💡 **Firmware Introduction**: Please download the latest [Daily Build Firmware](https://download.kendryte.com/developer/releases/canmv_k230_micropython/daily_build/) according to your development board type to ensure **the latest features** are supported! Or use the latest code to compile firmware yourself, see tutorial: [Firmware Compilation](./userguide/how_to_build.md).

Download and install CanMV IDE (download link: [CanMV IDE download](https://www.kendryte.com/zh/resource/ide,k230)), write and run code in the IDE.

##### Model File Copy

Connect the IDE and copy the converted model and test images to the path `CanMV/data`. This path can be customized; you only need to modify the corresponding path when writing code.

##### YOLOv5 Module

The `YOLOv5` class integrates three tasks of `YOLOv5`, including classification (classify), detection (detect), and segmentation (segment); it supports two inference modes, including image and video stream (video); this class encapsulates the kmodel inference process of `YOLOv5`.

- **Import Method**

```python
from libs.YOLO import YOLOv5
```

- **Parameter Description**

| Parameter Name | Description | Notes | Type |
| --- | --- | --- | --- |
| task_type | Task Type | Supports three types of tasks, options are 'classify'/'detect'/'segment'; | str |
| mode | Inference Mode | Supports two inference modes, options are 'image'/'video', 'image' means inference image, 'video' means inference on real-time video stream captured by camera; | str |
| kmodel_path | kmodel Path | Path of the kmodel copied to the development board; | str |
| labels | Category Label List | Label names for different categories; | list[str] |
| rgb888p_size | Inference Frame Resolution | Resolution of the current frame for inference, such as [1920,1080], [1280,720], [640,640]; | list[int] |
| model_input_size | Model Input Resolution | Input resolution when training the YOLOv5 model, such as [224,224], [320,320], [640,640]; | list[int] |
| display_size | Display Resolution | Set when the inference mode is 'video', supports hdmi([1920,1080]) and lcd([800,480]); | list[int] |
| conf_thresh | Confidence Threshold | Category confidence threshold for classification tasks, object confidence threshold for detection and segmentation tasks, such as 0.5; | float【0~1】 |
| nms_thresh | nms Threshold | Non-maximum suppression threshold, required for detection and segmentation tasks; | float【0~1】 |
| mask_thresh | mask Threshold | Binarization threshold for segmenting objects in detection boxes in segmentation tasks; | float【0~1】 |
| max_boxes_num | Maximum Number of Detection Boxes | Maximum number of detection boxes allowed to be returned in one frame; | int |
| debug_mode | Debug Mode | Whether the timing function takes effect, options 0/1, 0 means no timing, 1 means timing; | int【0/1】 |

##### Deploy Model for Image Inference

For image inference, please refer to the following code, **modify the defined parameter variables in `__main__` according to the actual situation**;

```python
from libs.YOLO import YOLOv5
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # 这里仅为示例，自定义场景请修改为您自己的测试图片、模型路径、标签名称、模型输入大小
    img_path="/data/test.jpg"
    kmodel_path="/data/best.kmodel"
    labels = ["cat","dog"]
    model_input_size=[224,224]

    confidence_threshold = 0.5
    img,img_ori=read_image(img_path)
    rgb888p_size=[img.shape[2],img.shape[1]]
    # 初始化YOLOv5实例
    yolo=YOLOv5(task_type="classify",mode="image",kmodel_path=kmodel_path,labels=labels,rgb888p_size=rgb888p_size,model_input_size=model_input_size,conf_thresh=confidence_threshold,debug_mode=0)
    yolo.config_preprocess()
    res=yolo.run(img)
    yolo.draw_result(res,img_ori)
    yolo.deinit()
    gc.collect()
```

##### Deploy Model for Video Inference

For video inference, please refer to the following code, **modify the defined variables in `__main__` according to the actual situation**;

```python
from libs.PipeLine import PipeLine
from libs.YOLO import YOLOv5
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # 这里仅为示例，自定义场景请修改为您自己的模型路径、标签名称、模型输入大小
    kmodel_path="/data/best.kmodel"
    labels = ["cat","dog"]
    model_input_size=[224,224]

    # 显示模式，"auto"按开发板型号自动选择屏驱动；也可显式指定hdmi/lcd/st7701等，取值见PipeLine手册
    display_mode="auto"
    # None表示使用屏驱动的默认分辨率；需要指定时填[宽, 高]
    display_size=None
    rgb888p_size=[640,360]
    confidence_threshold = 0.5
    pl=PipeLine(rgb888p_size=rgb888p_size,display_mode=display_mode,display_size=display_size)
    pl.create()
    # create之后再取实际显示分辨率
    display_size=pl.get_display_size()
    # 初始化YOLOv5实例
    yolo=YOLOv5(task_type="classify",mode="video",kmodel_path=kmodel_path,labels=labels,rgb888p_size=rgb888p_size,model_input_size=model_input_size,display_size=display_size,conf_thresh=confidence_threshold,debug_mode=0)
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

##### Deployment Effect

Select two cat-dog images and use kmodel for classification. The effect is as shown below:

![cat_dog_cls_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/8545917e935e.png)

<a id="yolov8-fall-detection"></a>

### YOLOv8 Fall Detection

Implement a fall detection model based on YOLOv8 and deploy it on K230.

#### YOLOv8 Source Code and Training Environment Setup

For setting up the `YOLOv8` training environment, please refer to [ultralytics/ultralytics: Ultralytics YOLO 🚀 (github.com)](https://github.com/ultralytics/ultralytics)

```shell
# Pip install the ultralytics package including all requirements in a Python>=3.8 environment with PyTorch>=1.8.
pip install ultralytics
```

If you have already set up the environment, please ignore this step.

#### Training Data Preparation

Download the provided fall detection dataset and unzip it.

```shell
cd yolov8
wget https://download.kendryte.com/developer/k230/yolo_dataset/fall_det.zip
unzip fall_det.zip
```

⚠️ **For Windows system, please copy the link to the browser to download directly, and unzip it to the corresponding directory**.

If you have already downloaded the data, please ignore this step.

#### Training the Fall Detection Model with YOLOv8

Execute the command in the `yolov8` directory to train the fall detection model using `yolov8`:

```shell
yolo detect train data=fall_det.yaml model=yolov8n.pt epochs=300 imgsz=320
```

#### Converting Fall Detection kmodel

Model conversion requires installing the following libraries in the training environment:

```shell
# On Linux, nncase and nncase-kpu can be installed online, while nncase-2.x requires dotnet-7
sudo apt-get install -y dotnet-sdk-7.0
pip install --upgrade pip
pip install nncase==2.11.0
pip install nncase-kpu==2.11.0

# On Windows, install dotnet-7 yourself and add the environment variable. pip can be used to install nncase online, but the nncase-kpu library must be installed offline. Download nncase_kpu-2.*-py2.py3-none-win_amd64.whl from https://github.com/kendryte/nncase/releases
# Enter the corresponding python environment and use pip to install it in the download directory of nncase_kpu-2.*-py2.py3-none-win_amd64.whl
pip install nncase_kpu-2.*-py2.py3-none-win_amd64.whl

# Besides nncase and nncase-kpu, other libraries used by the script include:
pip install onnx==1.15.0
pip install onnxruntime==1.19.0
pip install onnxsim==0.4.36
```

Download the script tool and unzip the model conversion script tool `test_yolov8.zip` to the `yolov8` directory;

```shell
wget https://download.kendryte.com/developer/k230/yolo_files/test_yolov8.zip
unzip test_yolov8.zip
```

As ordered, yes. `runs/detect/train/weights` Down `pt` Model Export First As `onnx` Model, convert to `kmodel` Models:

```shell
# Export onnx; choose the pt model path yourself
yolo export model=runs/detect/train/weights/best.pt format=onnx imgsz=320
cd test_yolov8/detect
# Replace the images in the test directory with some of your own training data, convert to kmodel, choose the onnx model path yourself, and the generated kmodel will be in the same directory as the onnx model
python to_kmodel.py --target k230 --model ../../runs/detect/train/weights/best.onnx --dataset ../test --input_width 320 --input_height 320 --ptq_option 1
cd ../../
```

💡 **Description of Model Conversion Script (to_kmodel.py) Parameters**:

| Parameter Name | Description | Details | Type |
| --- | --- | --- | --- |
| target | Target platform | Options are k230/cpu, corresponding to k230 kpu and cpu; | str |
| model | Model path | Path to the ONNX model to be converted; | str |
| dataset | Calibration image set | Image data used during model conversion, used in the quantization stage, you can take some images from the training set to replace | str |
| input_width | Input width | Width of the model input | int |
| input_height | Input height | Height of the model input | int |
| ptq_option | Quantization method | Quantization strategies are `Kld` and `NoClip`, combined with the quantization precision of data and weights, 0 is `NoClip`+[uint8,uint8], 1 is `NoClip`+[uint8,int16], 2 is `NoClip`+[int16,uint8], 3 is `Kld`+[uint8,uint8], 4 is `Kld`+[uint8,int16], 5 is `Kld`+[int16,uint8] | 0/1/2/3/4/5 |

#### Deploying the Model on k230 Using MicroPython

##### Flashing the Image and Installing CanMV IDE

💡 **Firmware Introduction**: Please download the latest [Dalily Build firmware](https://download.kendryte.com/developer/releases/canmv_k230_micropython/daily_build/) according to your development board type to ensure that **the latest features** are supported! Or use the latest code to compile the firmware yourself, see the tutorial: [Firmware Compilation](./userguide/how_to_build.md).

Download and install CanMV IDE (download link: [CanMV IDE download](https://www.kendryte.com/zh/resource/ide,k230)), write and run code in the IDE.

##### Copying Model Files

Connect the IDE, copy the converted model and test images to the path `CanMV/data` directory. This path can be customized, just modify the corresponding path when writing the code.

##### YOLOv8 Module

The `YOLOv8` class integrates five tasks of `YOLOv8`, including classification (classify), detection (detect), segmentation (segment), rotated object detection (obb), and keypoint detection (pose); it supports two inference modes, including image and video stream; this class encapsulates the kmodel inference process of `YOLOv8`.

- **Import Method**

```python
from libs.YOLO import YOLOv8
```

- **Parameter Description**

| Parameter Name | Description | Details | Type |
| --- | --- | --- | --- |
| task_type | Task type | Supports four tasks, options are 'classify'/'detect'/'segment'/'obb'; | str |
| mode | Inference mode | Supports two inference modes, options are 'image'/'video', 'image' means inferring image, 'video' means inferring real-time video stream captured by camera; | str |
| kmodel_path | kmodel path | Path to kmodel copied to the development board; | str |
| labels | Category label list | Label names for different categories; | list[str] |
| rgb888p_size | Inference frame resolution | Resolution of the current inference frame, such as [1920,1080], [1280,720], [640,640]; | list[int] |
| model_input_size | Model input resolution | Input resolution when training the YOLOv8 model, such as [224,224], [320,320], [640,640]; | list[int] |
| display_size | Display resolution | Set when inference mode is 'video', supports hdmi([1920,1080]) and lcd([800,480]); | list[int] |
| conf_thresh | Confidence threshold | Category confidence threshold for classification tasks, object confidence threshold for detection and segmentation tasks, such as 0.5; | float【0~1】 |
| nms_thresh | nms threshold | Non-maximum suppression threshold, required for detection and segmentation tasks; | float【0~1】 |
| mask_thresh | mask threshold | Binarization threshold for segmenting objects in the detection box in segmentation tasks; | float【0~1】 |
| max_boxes_num | Maximum number of detection boxes | Maximum number of detection boxes allowed to be returned in one frame of image; | int |
| kp_num | Number of keypoints | Number of keypoints in the keypoint detection task; | int |
| kp_dim | Keypoint dimension | Dimension of keypoints in the keypoint detection task, only 2 and 3 are supported, determined by the training model; | int【2/3】 |
| debug_mode | Debug mode | Whether the timing function takes effect, options are 0/1, 0 is no timing, 1 is timing; | int【0/1】 |

##### Deploying Model for Image Inference

For image inference, please refer to the following code, **modify the defined parameter variables in `__main__` according to the actual situation**;

```python
from libs.YOLO import YOLOv8
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # 这里仅为示例，自定义场景请修改为您自己的测试图片、模型路径、标签名称、模型输入大小
    img_path="/data/test.jpg"
    kmodel_path="/data/best.kmodel"
    labels = ["fall"]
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

##### Deploying Model for Video Inference

For video inference, please refer to the following code, **modify the defined variables in `__main__` according to the actual situation**;

```python
from libs.PipeLine import PipeLine
from libs.YOLO import YOLOv8
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # 这里仅为示例，自定义场景请修改为您自己的模型路径、标签名称、模型输入大小
    kmodel_path="/data/best.kmodel"
    labels = ["fall"]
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

##### Deployment Effect

Select a fall image and use kmodel for fall detection. The comparison between the original image and the inference result is shown below:

![fall_det_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/fb96a4b49819.png)

### YOLO11 Fruit Segmentation

#### YOLO11 Source Code and Training Environment Setup

For setting up the `YOLO11` training environment, please refer to [ultralytics/ultralytics: Ultralytics YOLO 🚀 (github.com)](https://github.com/ultralytics/ultralytics)

```shell
# Pip install the ultralytics package including all requirements in a Python>=3.8 environment with PyTorch>=1.8.
pip install ultralytics
```

If you have already set up the environment, please ignore this step.

#### Training Data Preparation

Download the provided fruit segmentation dataset and extract it.

```shell
cd yolo11
wget https://download.kendryte.com/developer/k230/yolo_dataset/fruit_seg.zip
unzip fruit_seg.zip
```

⚠️ **For Windows systems, please copy the link directly to your browser to download, and extract it to the corresponding directory**.

If you have already downloaded the data, please ignore this step.

#### Using YOLO11 to Train the Fruit Segmentation Model

Run the command in the `yolo11` directory to train a three-class fruit segmentation model using `yolo11`:

```shell
yolo segment train data=fruits_seg.yaml model=yolo11n-seg.pt epochs=100 imgsz=320
```

#### Converting the Fruit Segmentation kmodel

Model conversion requires installing the following libraries in the training environment:

```shell
# On Linux, nncase and nncase-kpu can be installed online; nncase-2.x requires installing dotnet-7
sudo apt-get install -y dotnet-sdk-7.0
pip install --upgrade pip
pip install nncase==2.11.0
pip install nncase-kpu==2.11.0

# On Windows, please install dotnet-7 and add the environment variables. pip can be used to install nncase online, but the nncase-kpu library must be installed offline. Download nncase_kpu-2.*-py2.py3-none-win_amd64.whl from https://github.com/kendryte/nncase/releases
# Enter the corresponding Python environment and use pip to install it in the download directory of nncase_kpu-2.*-py2.py3-none-win_amd64.whl
pip install nncase_kpu-2.*-py2.py3-none-win_amd64.whl

# In addition to nncase and nncase-kpu, the script also uses the following libraries:
pip install onnx==1.15.0
pip install onnxruntime==1.19.0
pip install onnxsim==0.4.36
```

Download the script tool and extract the model conversion script tool `test_yolo11.zip` to the `yolo11` directory;

```shell
wget https://download.kendryte.com/developer/k230/yolo_files/test_yolo11.zip
unzip test_yolo11.zip
```

As ordered, yes. `runs/segment/train/weights` Down `pt` Model Export First As `onnx` Model, convert to `kmodel` Models:

```shell
# Export onnx; please select the pt model path
yolo export model=runs/segment/train/weights/best.pt format=onnx imgsz=320
cd test_yolo11/segment
# Images in test can be replaced with a subset selected from the training set. Please select the kmodel and onnx model paths. The generated kmodel is placed in the same directory as the onnx model.
python to_kmodel.py --target k230 --model ../../runs/segment/train/weights/best.onnx --dataset ../test --input_width 320 --input_height 320 --ptq_option 1
cd ../../
```

💡 **Model conversion script (to_kmodel.py) parameter description**:

| Parameter Name | Description | Instructions | Type |
| --- | --- | --- | --- |
| target | Target platform | Options are k230/cpu, corresponding to k230 kpu and cpu; | str |
| model | Model path | The path of the ONNX model to be converted; | str |
| dataset | Calibration image set | The image data used during model conversion, used in the quantization stage, can be taken from a part of the training set to replace | str |
| input_width | Input width | The width of the model input | int |
| input_height | Input height | The height of the model input | int |
| ptq_option | Quantization method | The quantization strategy is `Kld` and `NoClip`, combining the quantization precision of data and weights. 0 is `NoClip`+[uint8,uint8], 1 is `NoClip`+[uint8,int16], 2 is `NoClip`+[int16,uint8], 3 is `Kld`+[uint8,uint8], 4 is `Kld`+[uint8,int16], 5 is `Kld`+[int16,uint8] | 0/1/2/3/4/5 |

#### Deploying the Model on k230 Using MicroPython

##### Flashing the Image and Installing CanMV IDE

💡 **Firmware Introduction**: Please download the latest [Daily Build firmware](https://download.kendryte.com/developer/releases/canmv_k230_micropython/daily_build/) according to your development board type to ensure that **the latest features** are supported! Or use the latest code to compile the firmware yourself, see the tutorial: [Firmware Compilation](./userguide/how_to_build.md).

Download and install CanMV IDE (download link: [CanMV IDE download](https://www.kendryte.com/zh/resource/ide,k230)), write and run code in the IDE.

##### Model File Copying

Connect the IDE, and copy the converted model and test images to the path `CanMV/data`. This path can be customized, just modify the corresponding path when writing the code.

##### YOLO11 Module

The `YOLO11` class integrates the five tasks of `YOLO11`, including classification (classify), detection (detect), segmentation (segment), rotated object detection (obb), and keypoint detection (pose); it supports two inference modes, including image and video stream; this class encapsulates the kmodel inference process of `YOLO11`.

- **Import Method**

```python
from libs.YOLO import YOLO11
```

- **Parameter Description**

| Parameter Name | Description | Instructions | Type |
| --- | --- | --- | --- |
| task_type | Task type | Supports four types of tasks, options are 'classify'/'detect'/'segment'/'obb'; | str |
| mode | Inference mode | Supports two inference modes, options are 'image'/'video', 'image' means inferring images, 'video' means inferring real-time video stream captured by the camera; | str |
| kmodel_path | kmodel path | The path of the kmodel copied to the development board; | str |
| labels | Class label list | Label names for different categories; | list[str] |
| rgb888p_size | Inference frame resolution | The resolution of the current inference frame, such as [1920,1080], [1280,720], [640,640]; | list[int] |
| model_input_size | Model input resolution | The input resolution when training the YOLO11 model, such as [224,224], [320,320], [640,640]; | list[int] |
| display_size | Display resolution | Set when the inference mode is 'video', supports hdmi([1920,1080]) and lcd([800,480]); | list[int] |
| conf_thresh | Confidence threshold | The category confidence threshold for classification tasks, the target confidence threshold for detection and segmentation tasks, such as 0.5; | float[0~1] |
| nms_thresh | nms threshold | Non-maximum suppression threshold, required for detection and segmentation tasks; | float[0~1] |
| mask_thresh | mask threshold | The binarization threshold for segmenting the object in the detection box in the segmentation task; | float[0~1] |
| max_boxes_num | Maximum number of detection boxes | The maximum number of detection boxes allowed to be returned in a frame of image; | int |
| kp_num | Number of keypoints | The number of keypoints in the keypoint detection task; | int |
| kp_dim | Keypoint dimension | The dimension of keypoints in the keypoint detection task, only 2 and 3 are supported, determined by the training model; | int[2/3] |
| debug_mode | Debug mode | Whether the timing function is effective, options are 0/1, 0 means no timing, 1 means timing; | int[0/1] |

##### Deploying the Model to Implement Image Inference

For image inference, please refer to the following code, **modify the defined parameter variables in `__main__` according to the actual situation**;

```python
from libs.YOLO import YOLO11
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # 这里仅为示例，自定义场景请修改为您自己的测试图片、模型路径、标签名称、模型输入大小
    img_path="/data/test.jpg"
    kmodel_path="/data/best.kmodel"
    labels = ["apple","banana","orange"]
    model_input_size=[320,320]

    confidence_threshold = 0.5
    nms_threshold=0.45
    mask_threshold=0.5
    img,img_ori=read_image(img_path)
    rgb888p_size=[img.shape[2],img.shape[1]]
    # 初始化YOLO11实例
    yolo=YOLO11(task_type="segment",mode="image",kmodel_path=kmodel_path,labels=labels,rgb888p_size=rgb888p_size,model_input_size=model_input_size,conf_thresh=confidence_threshold,nms_thresh=nms_threshold,mask_thresh=mask_threshold,max_boxes_num=50,debug_mode=0)
    yolo.config_preprocess()
    res=yolo.run(img)
    yolo.draw_result(res,img_ori)
    yolo.deinit()
    gc.collect()
```

##### Deploying the Model to Implement Video Inference

For video inference, please refer to the following code, **modify the defined variables in `__main__` according to the actual situation**;

```python
from libs.PipeLine import PipeLine
from libs.YOLO import YOLO11
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # 这里仅为示例，自定义场景请修改为您自己的模型路径、标签名称、模型输入大小
    kmodel_path="/data/best.kmodel"
    labels = ["apple","banana","orange"]
    model_input_size=[320,320]

    # 显示模式，"auto"按开发板型号自动选择屏驱动；也可显式指定hdmi/lcd/st7701等，取值见PipeLine手册
    display_mode="auto"
    # None表示使用屏驱动的默认分辨率；需要指定时填[宽, 高]
    display_size=None
    rgb888p_size=[320,320]
    confidence_threshold = 0.5
    nms_threshold=0.45
    mask_threshold=0.5
    # 初始化PipeLine
    pl=PipeLine(rgb888p_size=rgb888p_size,display_mode=display_mode,display_size=display_size)
    pl.create()
    # create之后再取实际显示分辨率
    display_size=pl.get_display_size()
    # 初始化YOLO11实例
    yolo=YOLO11(task_type="segment",mode="video",kmodel_path=kmodel_path,labels=labels,rgb888p_size=rgb888p_size,model_input_size=model_input_size,display_size=display_size,conf_thresh=confidence_threshold,nms_thresh=nms_threshold,mask_thresh=mask_threshold,max_boxes_num=50,debug_mode=0)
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

##### Deployment Effect

Select a fruit image and use the kmodel for fruit segmentation. The comparison between the original image and the inference result is shown in the figure below:

![fruit_seg_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/6620fa927b45.png)

### YOLO11 Rotated Object Detection

#### YOLO11 Source Code and Training Environment Setup

For setting up the `YOLO11` training environment, please refer to [ultralytics/ultralytics: Ultralytics YOLO 🚀 (github.com)](https://github.com/ultralytics/ultralytics)

```shell
# Pip install the ultralytics package including all requirements in a Python>=3.8 environment with PyTorch>=1.8.
pip install ultralytics
```

If you have already set up the environment, please ignore this step.

#### Training Data Preparation

Download the desktop pen rotated object detection dataset and extract it.

```shell
cd yolo11
wget https://download.kendryte.com/developer/k230/yolo_dataset/pen_obb.zip
unzip pen_obb.zip
```

⚠️ **For Windows systems, please directly copy the link to your browser to download and extract it to the corresponding directory**.

If you have already downloaded the data, please ignore this step.

#### Using the YOLO11 Rotated Object Detection Model

Execute the following command in the `yolo11` directory to train a single-class rotated object detection model using `yolo11`:

```shell
yolo obb train data=pen_obb.yaml model=yolo11n-obb.pt epochs=100 imgsz=320
```

#### Converting Rotated Object Detection to kmodel

Model conversion requires installing the following libraries in the training environment:

```shell
# Linux platform: nncase and nncase-kpu can be installed online; nncase-2.x requires dotnet-7
sudo apt-get install -y dotnet-sdk-7.0
pip install --upgrade pip
pip install nncase==2.11.0
pip install nncase-kpu==2.11.0

# Windows platform: Please install dotnet-7 yourself and add environment variables. pip can be used to install nncase online, but the nncase-kpu library must be installed offline. Download nncase_kpu-2.*-py2.py3-none-win_amd64.whl from https://github.com/kendryte/nncase/releases
# Enter the corresponding python environment, and use pip to install it in the directory where nncase_kpu-2.*-py2.py3-none-win_amd64.whl was downloaded
pip install nncase_kpu-2.*-py2.py3-none-win_amd64.whl

# In addition to nncase and nncase-kpu, the other libraries used by the script include:
pip install onnx==1.15.0
pip install onnxruntime==1.19.0
pip install onnxsim==0.4.36
```

Download the script tool and extract the model conversion script tool `test_yolo11.zip` to the `yolo11` directory;

```shell
wget https://download.kendryte.com/developer/k230/yolo_files/test_yolo11.zip
unzip test_yolo11.zip
```

As ordered, yes. `runs/obb/train/weights` Down `pt` Model Export First As `onnx` Model, convert to `kmodel` Models:

```shell
# Export onnx; please choose the pt model path yourself
yolo export model=runs/obb/train/weights/best.pt format=onnx imgsz=320
cd test_yolo11/obb
# You can select some images from the training set to replace the images under test. Please choose the kmodel and onnx model paths yourself. The generated kmodel will be in the same directory as the onnx model
python to_kmodel.py --target k230 --model ../../runs/obb/train/weights/best.onnx --dataset ../test_obb --input_width 320 --input_height 320 --ptq_option 0
cd ../../
```

💡 **Model conversion script (to_kmodel.py) parameter description**:

| Parameter Name | Description | Explanation | Type |
| --- | --- | --- | --- |
| target | Target platform | Options are k230/cpu, corresponding to k230 kpu and cpu; | str |
| model | Model path | Path of the ONNX model to be converted; | str |
| dataset | Calibration image set | Image data used during model conversion, used in the quantization stage, can be taken from part of the training set to replace | str |
| input_width | Input width | The width of model input | int |
| input_height | Input height | The height of model input | int |
| ptq_option | Quantization method | The quantization strategy is `Kld` and `NoClip`, combined with data and weights quantization precision. 0 is `NoClip`+[uint8,uint8], 1 is `NoClip`+[uint8,int16], 2 is `NoClip`+[int16,uint8], 3 is `Kld`+[uint8,uint8], 4 is `Kld`+[uint8,int16], 5 is `Kld`+[int16,uint8] | 0/1/2/3/4/5 |

#### Deploying the Model on k230 Using MicroPython

##### Flashing the Image and Installing CanMV IDE

💡 **Firmware Introduction**: Please download the latest [Dalily Build firmware](https://download.kendryte.com/developer/releases/canmv_k230_micropython/daily_build/) according to your development board type to ensure that the **latest features** are supported! Or use the latest code to compile the firmware yourself. See the tutorial: [Firmware Compilation](./userguide/how_to_build.md).

Download and install CanMV IDE (download link: [CanMV IDE download](https://www.kendryte.com/zh/resource/ide,k230)), write and run code in the IDE.

##### Copying Model Files

Connect the IDE and copy the converted model and test images to the path `CanMV/data` directory. This path can be customized, just modify the corresponding path when writing code.

##### YOLO11 Module

The `YOLO11` class integrates four tasks of `YOLO11`, including classification (classify), detection (detect), segmentation (segment), and rotated object detection (obb); it supports two inference modes, including image and video stream; this class encapsulates the kmodel inference process of `YOLO11`.

- **Import Method**

```python
from libs.YOLO import YOLO11
```

- **Parameter Description**

| Parameter Name | Description | Explanation | Type |
| --- | --- | --- | --- |
| task_type | Task type | Supports four types of tasks, options are 'classify'/'detect'/'segment'/'obb'; | str |
| mode | Inference mode | Supports two inference modes, options are 'image'/'video'. 'image' means inferring an image, 'video' means inferring the real-time video stream captured by the camera; | str |
| kmodel_path | kmodel path | Path of the kmodel copied to the development board; | str |
| labels | Class label list | Label names of different classes; | list[str] |
| rgb888p_size | Inference frame resolution | Current frame resolution for inference, such as [1920,1080], [1280,720], [640,640]; | list[int] |
| model_input_size | Model input resolution | Input resolution when training the YOLO11 model, such as [224,224], [320,320], [640,640]; | list[int] |
| display_size | Display resolution | Set when the inference mode is 'video', supports hdmi([1920,1080]) and lcd([800,480]); | list[int] |
| conf_thresh | Confidence threshold | Class confidence threshold for classification tasks, object confidence threshold for detection and segmentation tasks, such as 0.5; | float【0~1】 |
| nms_thresh | nms threshold | Non-maximum suppression threshold, required for detection and segmentation tasks; | float【0~1】 |
| mask_thresh | mask threshold | Binarization threshold for segmenting objects in the detection box in segmentation tasks; | float【0~1】 |
| max_boxes_num | Maximum number of detection boxes | The maximum number of detection boxes allowed to be returned in one frame of image; | int |
| kp_num | Number of keypoints | The number of keypoints in the keypoint detection task; | int |
| kp_dim | Keypoint dimension | The dimension of keypoints in the keypoint detection task, only 2 and 3 are supported, determined by the training model; | int【2/3】 |
| debug_mode | Debug mode | Whether the timing function is enabled, options are 0/1, 0 means no timing, 1 means timing; | int【0/1】 |

##### Deploying the Model for Image Inference

For image inference, please refer to the following code, **modify the parameter variables defined in `__main__` according to the actual situation**;

```python
from libs.YOLO import YOLO11
from libs.Utils import *
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # 这里仅为示例，自定义场景请修改为您自己的测试图片、模型路径、标签名称、模型输入大小
    img_path="/data/test_obb.jpg"
    kmodel_path="/data/best.kmodel"
    labels = ['pen']
    model_input_size=[320,320]

    confidence_threshold = 0.1
    nms_threshold=0.6
    img,img_ori=read_image(img_path)
    rgb888p_size=[img.shape[2],img.shape[1]]
    # 初始化YOLO11实例
    yolo=YOLO11(task_type="obb",mode="image",kmodel_path=kmodel_path,labels=labels,rgb888p_size=rgb888p_size,model_input_size=model_input_size,conf_thresh=confidence_threshold,nms_thresh=nms_threshold,max_boxes_num=100,debug_mode=0)
    yolo.config_preprocess()
    res=yolo.run(img)
    yolo.draw_result(res,img_ori)
    yolo.deinit()
    gc.collect()
```

##### Deploying the Model for Video Inference

For video inference, please refer to the following code, **modify the variables defined in `__main__` according to the actual situation**;

```python
from libs.PipeLine import PipeLine
from libs.Utils import *
from libs.YOLO import YOLO11
import os,sys,gc
import ulab.numpy as np
import image

if __name__=="__main__":
    # 这里仅为示例，自定义场景请修改为您自己的模型路径、标签名称、模型输入大小
    kmodel_path="/data/best.kmodel"
    labels = ['pen']
    model_input_size=[320,320]

    # 显示模式，"auto"按开发板型号自动选择屏驱动；也可显式指定hdmi/lcd/st7701等，取值见PipeLine手册
    display_mode="auto"
    # None表示使用屏驱动的默认分辨率；需要指定时填[宽, 高]
    display_size=None
    rgb888p_size=[640,360]
    confidence_threshold = 0.1
    nms_threshold=0.6
    # 初始化PipeLine
    pl=PipeLine(rgb888p_size=rgb888p_size,display_mode=display_mode,display_size=display_size)
    pl.create()
    # create之后再取实际显示分辨率
    display_size=pl.get_display_size()
    # 初始化YOLO11实例
    yolo=YOLO11(task_type="obb",mode="video",kmodel_path=kmodel_path,labels=labels,rgb888p_size=rgb888p_size,model_input_size=model_input_size,display_size=display_size,conf_thresh=confidence_threshold,nms_thresh=nms_threshold,max_boxes_num=50,debug_mode=0)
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

##### Deployment Effect

Select a desktop pen image and use kmodel for rotated object detection. The comparison between the original image and the inference result is shown below:

![pen_obb_res](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/224584a9acac.png)

## Auxiliary Tools

### Online Training Platform

#### Introduction to Cloud Training Platform

The Canaan Developer Community model training feature is a training platform opened to simplify the development process and improve development efficiency. This platform enables users to focus on the implementation of visual scenarios, more quickly complete the process from data annotation to obtaining the KModel in the deployment package, and deploy it on K230 and K230D chip development boards equipped with Canaan Technology Kendryte® series AIoT chips. Users only need to upload datasets and simply configure parameters to start training.

![plat](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/04792fdbd787.png)

📌Platform Address: **[Canaan Cloud Training Platform](https://www.kendryte.com/zh/training/start)**

📌Platform Usage Documentation Reference: **[Canaan Cloud Training Platform Documentation Tutorial](https://www.kendryte.com/web/CloudPlatDoc.html)**, please pay attention to the dataset format!

#### Supported Task Introduction

The cloud training platform supports 7 types of visual tasks for K230 series chips, as described in the table below:

💡 **Task Introduction**:

| Task Name | Task Description |
| --- | --- |
| Image Classification | Classify images and obtain the category results and scores of the images. |
| Image Detection | Detect target objects in images, and provide location information, category information, and scores of the objects. |
| Semantic Segmentation | Segment the target regions in images, cut out different label regions in the image, which is a pixel-level task. |
| OCR Detection | Detect text regions in images, and provide the location information of text regions. |
| OCR Recognition | Recognize text content in images. |
| Metric Learning | Train a model that can characterize images. Use this model to create a feature library, and through feature comparison, classify new categories without retraining the model, also known as self-learning. |
| Multi-label Classification | Perform multi-category classification on images. Some images may not belong to a single category, sky and sea can exist simultaneously, obtaining multi-label classification results of images. |

#### Deployment Steps

##### Deployment Package Description

After training, you can download the deployment package for the corresponding training task. After extracting the downloaded deployment zip package, the directory is as follows:

```shell
📦 task_name
├── 📁 **_result
│   ├── test_0.jpg
│   ├── test_1.jpg
│   └──...
├── mp_deployment_source
├── **_image_1_2_2.py
├── **_image_1_3.py
├── **_video_1_2_2.py
├── **_video_1_3.py
└── README.pdf
```

The content is shown in the figure:

![Deployment Package](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/407be353913e.jpg)

Where `mp_deployment_source` is the code package deployed on the K230 MicroPython image, which contains the deployment configuration files and the deployed KModel.

##### File Copy

✅ **Firmware Selection**: Please download the latest in `github` according to your development board type [PreRelease first](https://github.com/kendryte/canmv_k230/releases/tag/PreRelease) Make sure.**Latest Feature** Supported! Or self-compiled with the latest code, see:[Firmware Compilation](./userguide/how_to_build.md)。

✅ **Firmware Burning**: Burn the firmware according to the development board type, firmware burning reference: [Firmware Burning](./userguide/how_to_burn_firmware.md).

✅ **Deployment Script**: After the firmware is successfully burned, power on and boot, you can find the `CanMV/sdcard` directory in the file system root directory, copy `mp_deployment_source` to the `CanMV/sdcard` directory.

##### Script Running

Open CanMV IDE K230, select the upper left corner `& File`->`Open file`->`Select CanMV/sdcard/examples/19-CloudPlatScripts`. The scripts of the different tasks run.

💡 **Script Introduction**:

| Script Name | Script Description |
| --- | --- |
| deploy_cls_image.py | Image classification single image inference script, you need to add test images by yourself and modify the path of reading images in the script. |
| deploy_cls_video.py | Image classification video stream inference script, see the comments in the script for details. |
| deploy_det_image.py | Object detection single image inference script, you need to add test images by yourself and modify the path of reading images in the script. |
| deploy_det_video.py | Object detection video stream inference script, see the comments in the script for details. |
| deploy_seg_image.py | Semantic segmentation single image inference script, you need to add test images by yourself and modify the path of reading images in the script. |
| deploy_seg_video.py | Semantic segmentation video stream inference script, see the comments in the script for details. |
| deploy_ocrdet_image.py | OCR detection single image inference script, you need to add test images by yourself and modify the path of reading images in the script. |
| deploy_ocrdet_video.py | OCR detection video stream inference script, see the comments in the script for details. |
| deploy_ocrrec_image.py | OCR recognition single image inference script, you need to add test images by yourself and modify the path of reading images in the script. Considering that the platform OCR recognition model reads long strip-shaped text data for a single inference, **video stream inference is not supported**. |
| deploy_ocr_image.py | OCR single image inference script, you need to add test images by yourself and modify the path of reading images in the script. Dual model task, need to add both OCR detection and OCR recognition deployment packages, pay attention to modifying the directory path in the script. |
| deploy_ocr_video.py | OCR video stream inference script, see the comments in the script for details. Dual model task, need to add both OCR detection and OCR recognition deployment packages, pay attention to modifying the directory path in the script. |
| deploy_ml_image.py | Metric learning single image inference script, you need to add test images by yourself and modify the path of reading images in the script. The output is features of the corresponding dimension, and subsequent operations are modified according to the application scenario. |
| deploy_ml_video.py | Metric learning video stream inference script, see the comments in the script for details. The output is features of the corresponding dimension, and subsequent operations are modified according to the application scenario. |
| deploy_multl_image.py | Multi-label classification single image inference script, you need to add test images by yourself and modify the path of reading images in the script. |
| deploy_multl_video.py | Multi-label classification video stream inference script, see the comments in the script for details. |

##### Deployment Description

- 📢 When deploying the model, if the effect is not ideal, first adjust the threshold of the corresponding task and the resolution of the inference image, and test whether the results can improve!

- 📢 Learn to locate problems, for example, check the test images in the `**_results` directory in the deployment package. If the images are normal, it may be a problem with the deployment code, model conversion, or threshold!

- 📢 Adjust the parameters of model training, such as `epoch`, `learning_rate`, etc., to prevent insufficient training!

### AICube

#### AICube Introduction

AICube is an offline training tool provided by Canaan for developers. This platform ensures data security and enables visualized local training. The platform supports 8 tasks in total: image classification, object detection, semantic segmentation, OCR detection, OCR recognition, metric learning, multi-label classification, and anomaly detection. Compared with the online training platform, it allows users to use local GPUs for model training, and converts the model into kmodel for deployment on K230.

#### Environment Preparation and Software Installation

Before installing AICube, please check whether the following prerequisites are met:

- A device with an NVIDIA GPU, recommended video memory of 8GB or above;

- The computer has CUDA 11.7 or above installed, and CUDNN installed;

- The computer has dotnet 7.0 installed, and the installation path added to environment variables;

- Recommended computer memory of 8GB or above, with at least 20GB of remaining hard disk space;

If your computer meets the above conditions, you can download AICube and extract it for use. AICube provides installation packages for Ubuntu and Windows. Because the installation package includes the supporting **torch training environment, multiple pre-trained models, and sample datasets**, the package is large. **Please download in a suitable network environment**. The download address is: [AICube Download](https://www.kendryte.com/zh/resource?selected=4-2). For usage steps, please refer to the user guide for the corresponding version.

📢 **Please select the latest version when downloading**.

#### Supported Tasks Introduction

AICube supports 8 types of visual tasks for the K230 series chips, as shown in the table below:

💡 **Task Introduction**:

| Task Name | Task Description |
| --- | --- |
| Image Classification | Classify images to obtain the category result and score of the image. |
| Image Detection | Detect target objects in images, and provide the position information, category information, and score of the objects. |
| Semantic Segmentation | Segment the target regions in images, cut out different label regions in the image, which is a pixel-level task. |
| OCR Detection | Detect text regions in images, and provide the position information of the text regions. |
| OCR Recognition | Recognize text content in images. |
| Metric Learning | Train a model that can characterize images, use the model to create a feature database, and classify new categories without retraining the model through feature comparison, which can also be called self-learning. |
| Multi-label Classification | Perform multi-category classification on images. Some images may not belong to a single category, sky and sea can exist at the same time, and obtain multi-label classification results of images. |
| Anomaly Detection | Used to detect abnormal categories in a certain type of product, commonly used in industrial quality inspection and other fields. |

#### Usage Instructions

##### Function Page Introduction

AI Cube contains 5 function pages. The "Project" page mainly implements project management functions, displaying the current project and recent projects; the "Image" page displays the dataset information of the current project, making it convenient for users to view the images of the dataset; the "Split" page displays split information, counting the split categories and images of different split sets; the "Training" page implements training parameter configuration, training information, and training curve display; the "Evaluation" page implements model evaluation and evaluation information display, and can configure necessary deployment parameters to generate deployment packages.

🗂️ **Project Page** Illustration:

![Project Page](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/3baf7a9989c4.jpg)

🗂️ **Image Page** Illustration:

![Image Page](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/3eacf59a5b00.jpg)

🗂️ **Split Page** Illustration:

![Split Page](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/5511218dd06f.jpg)

🗂️ **Training Page** Illustration:

![Training Page](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/dd2455af26b8.jpg)

🗂️ **Evaluation Page** Illustration:

![Evaluation Page](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/00d6cc5f736e.jpg)

##### Creating Datasets

Organises the data set according to the different data set formats of the task.`Project Page` Click on the new item to view, and we provide examples of data sets for different tasks under the `example_dataset` directory; and use these examples to create examples under the `example_projects` directory.

The corresponding relationships between sample datasets and sample tasks for different tasks are as follows:

| Dataset Name | Sample Task | Description |
| --- | --- | --- |
| vegetable_cls | Image Classification | Vegetable classification scenario |
| insect | Object Detection | Insect detection scenario |
| Ocular_lesions | Semantic Segmentation | Eye lesion region segmentation scenario |
| dataset_td100 | OCR Detection | OCR text detection scenario |
| ProductionDate | OCR Recognition | Production date recognition scenario |
| drink | Metric Learning | Beverage bottle classification scenario |
| multilabel2000 | Multi-label Classification | Natural scenery multi-label classification scenario |
| bottle | Anomaly Detection | Bottle mouth anomaly detection scenario |

You can use the sample data set we're providing, or you can use it yourself.`New Project Interface` The corresponding task format organises your datasets. Most of the problems encountered by AICube are data problems. We have only checked the catalogue structure of the datasets, not the label information inside the data. Please process the data carefully.

##### Creating Projects

Enter `Project Page` And...------- click.`New Item` buttons - - >Select Task Type - >Import Datasets - >Set Items' Storage Path - >Name of Add Items - > Created Item.

The new project interface is shown in the figure below:

![New Project](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/6f47221812b4.jpg)

Once the new project is finished, it will jump to `Image Page`, You can see the details of your dataset.`Split Pages`, You can split the data sets according to a custom scale and see the statistical information about the splits.

##### Starting Training

Enter `Training Page`, Configure on Left **Models, data enhancements and training parameters**。

Common parameter analysis:

| Platform Parameter Name | Common Parameter Definition | Parameter Meaning Analysis |
| --- | --- | --- |
| Model | model | Network models with different structures, used to implement different tasks; |
| Backbone | model backbone | The feature extraction part of the network structure in the model, such as models for detection and segmentation tasks; |
| Whether to Pre-train | pretrain | Whether to load the pre-trained model provided by AICube; |
| Pre-trained Model Language | pretrain language | Task-specific parameter for **OCR Recognition**, select the sample language for training the pre-trained model; ignored for other tasks; |
| Model Size | model size | n, s, m, l, x, variants of the same model, the difference is the model size, used to balance accuracy and speed; |
| Model Width | model width | The larger the width, the larger the number of parameters; |
| Image Size | model input size | Model input resolution, a single value indicates the input is [x,x], double values indicate the input is [x,y]; |
| ASPP Dilation Rate | ASPP dilation rate | Task-specific parameter for **Semantic Segmentation**, the scale of different atrous convolutions and pooling operations, performing atrous convolution with different dilation rates can expand the receptive field and obtain broader contextual information; |
| Embedding Length | embedding length | Task-specific parameter for **Metric Learning**, the vector length of the vectorized samples; |
| Automatic Data Augmentation | TrivialAugment | Parameter-free single-image random automatic data augmentation; |
| Other Data Augmentation Methods | — | Brightness, contrast, saturation, hue, sharpness enhancement, flip, rotation, random scaling, random cropping, perspective transformation, Gaussian blur, histogram equalization, gray world algorithm, CutOut, Random Erasing, Mask; |
| Learning Rate | learning rate | Parameters of the optimization algorithm, the adjustment step size for each iteration; |
| Epoch | epoch | One epoch is the process of the neural network training once using all training samples; |
| Training Batch Size | batchsize | The number of samples used for each forward and backward propagation; |
| Optimizer | optimizer | The optimization function used when optimizing the network, such as SGD, Adam, etc.; |
| AutoAnchor | autoanchor | Anchor box adaptation in object detection tasks; |
| NMS Option | nms option | Non-maximum suppression option in object detection tasks to distinguish intra-class and inter-class; |
| Confidence Threshold | confidience threshold | Used to filter predicted boxes of categories, predicted boxes below this threshold will be deleted; |
| IoU Threshold | IOU threshold | Perform maximum value screening on multiple overlapping boxes, calculate the scores of all detection boxes, compare them with the highest-scored detection box in turn, and detection boxes greater than this threshold will be deleted; the Box threshold in OCR detection is similar; |
| Automatic Mixed Precision | AMP | Adopt different data precision for different layers to save video memory and improve calculation speed; |
| Exponential Moving Average | EMA | Smoothing method to prevent the influence of outliers, with weights decreasing exponentially over time; |
| Early Stopping | Early Stopping | A method to increase model generalization and prevent overfitting; |
| Warmup Strategy | WarmUp | Operate the learning rate in the initial stage of training to make the model converge faster; |
| Multi-Scale Training | MST | Train input images of different scales to improve the detection generalization of the detection model for objects of different sizes; |
| Loss Function | loss function | Used to evaluate the degree of difference between the predicted value of the model and the true value. The smaller the loss, the better the model performance; |
| Learning Rate Scheduler | learning rate scheduler | Learning rate adjustment strategy, dynamically adjust the learning rate during the training process to adapt to the gradient descent process, including StepLR, CosineAnnealingLR, LinearLR, MultiStepLR, etc.; |
| Loss Refresh Step | loss refresh step | Interface Loss curve drawing frequency, in units of batch; |
| GPU Index | gpu index | Graphics card index; |

When the parameters are configured according to different tasks, you can click `Increase Sample Buttons` View selected sample examples with enhanced data; click `Learning Rate Curve` You can see changes in learning rates as a result of different learning rate strategies; click `Start training button`, The information on the training will be shown on the top right side of the board, and the loss curves and the indicator curves will be drawn at the middle position; the predictions for the sample will show the changes for each epoch at the bottom right. The interface will be as follows:

![Training Process](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/dd2455af26b8.jpg)

##### Model Testing

Enter `Evaluation Page`, Select the trained model and then the test method. The test method is as follows:

| Test Method | Description |
| --- | --- |
| Test Set Test | Test and evaluate the test set obtained by splitting, and output test indicator data; |
| Extra Data Test | Use labeled data in the same format as the training dataset for testing, and output test indicator data; |
| Image Directory Test | Only select and use the trained model and parameters to infer all unlabeled samples in the image directory, without test indicators; |

Click the "Start Test" button to perform the test. After the test is finished, check your model performance according to the evaluation indicators; double-click the items in the test data list to view the large image of the inference result.

##### Model Deployment

If the model's performance meets your needs, you can configure the deployment parameters in the chip fit panel, mainly the model's input resolution and some basic parameters, click `Deployment Button` Generates deployment packages.

![Deployment Package Generation](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/b9afb50048f9.jpg)

After the deployment product is generated, you can find the following files in the root directory of the current project. We mainly use `kmodel` and the configuration file `deploy_config.json`:

```shell
📦 task_name
├── 📁 cpp_deployment_source
├── 📁 mp_deployment_source
└── README.md
```

![Project Files](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/d454806222db.jpg)

Among them, the `mp_deployment_source` directory is the resource deployed on the K230 MicroPython solution, including the Kmodel file and deployment configuration file!

#### Deployment Steps

##### Deployment Package Description

After training ends, you can obtain the deployment artifacts for the corresponding training task.

##### File Copying

✅ **Firmware Selection**: Please download the latest in `github` according to your development board type [PreRelease first](https://github.com/kendryte/canmv_k230/releases/tag/PreRelease) Make sure.**Latest Feature** Supported! Or self-compiled with the latest code, see:[Firmware Compilation](./userguide/how_to_build.md)。

✅ **Firmware Flashing**: Flash the firmware according to the development board type. For firmware flashing, refer to: [Firmware Flashing](./userguide/how_to_burn_firmware.md).

✅ **Deployment Script**: After the firmware is successfully flashed, power on. You can find the `CanMV/sdcard` directory in the root of the file system. Copy `mp_deployment_source` to the `CanMV/sdcard` directory.

##### Script Execution

The AICube training output deployment kit shares the same set of deployment scripts with the online training platform. Open CanMV IDE K230, select the upper left corner `文件(F)`->`打开文件`->`选择CanMV/sdcard/examples/19-CloudPlatScripts`, and run the script for the corresponding task. Or choose to run the deployment script in the deployment resource directory.

In addition, a set of standalone examples that **directly call the `aicube` native post-processing module** is provided under the `CanMV/sdcard/examples/16-AI-Cube` directory. These examples do not rely on the `libs/PlatTasks.py` wrapper and help you reference how to integrate the AICube model yourself:

| Script Name | Script Description |
| --- | --- |
| ClassificationApp.py | Image classification task example. |
| DetectionApp.py | Object detection task example. Supports three detection heads: `AnchorBaseDet`/`AnchorFreeDet`/`GFLDet`, and automatically selects the corresponding `aicube` post-processing interface according to `model_type` in the deployment configuration file. |
| SegmentationApp.py | Semantic segmentation task example. |
| MultiLabelApp.py | Multi-label classification task example. |
| OCR_Det.py | OCR detection task example. |
| SelfLearningApp.py | Self-learning (metric learning) task example. New category recognition without retraining is achieved through feature library comparison. |
| DataCollectionCamera.py | Data collection script. Press the key button on the development board to take photos, and the images are saved to `/sdcard/examples/data/`. Rename it to `main.py` and place it under `/sdcard` to run automatically at startup. |

💡 **Online Training Platform Deployment Script Introduction**:

| Script Name | Script Description |
| --- | --- |
| deploy_cls_image.py | Image classification single-image inference script. You need to add test images yourself and modify the path for reading the image in the script. |
| deploy_cls_video.py | Image classification video stream inference script. See the comments inside the script for details. |
| deploy_det_image.py | Object detection single-image inference script. You need to add test images yourself and modify the path for reading the image in the script. |
| deploy_det_video.py | Object detection video stream inference script. See the comments inside the script for details. |
| deploy_seg_image.py | Semantic segmentation single-image inference script. You need to add test images yourself and modify the path for reading the image in the script. |
| deploy_seg_video.py | Semantic segmentation video stream inference script. See the comments inside the script for details. |
| deploy_ocrdet_image.py | OCR detection single-image inference script. You need to add test images yourself and modify the path for reading the image in the script. |
| deploy_ocrdet_video.py | OCR detection video stream inference script. See the comments inside the script for details. |
| deploy_ocrrec_image.py | OCR recognition single-image inference script. You need to add test images yourself and modify the path for reading the image in the script. Considering that the data read in a single inference of the platform OCR recognition model is long strip-shaped text, **video stream inference is not supported**. |
| deploy_ocr_image.py | OCR single-image inference script. You need to add test images yourself and modify the path for reading the image in the script. Dual-model task, requires adding the deployment packages for OCR detection and OCR recognition at the same time. Note to modify the directory path in the script. |
| deploy_ocr_video.py | OCR video stream inference script. See the comments inside the script for details. Dual-model task, requires adding the deployment packages for OCR detection and OCR recognition at the same time. Note to modify the directory path in the script. |
| deploy_ml_image.py | Metric learning single-image inference script. You need to add test images yourself and modify the path for reading the image in the script. The output is the features of the corresponding dimension. Subsequent operations are modified according to the application scenario. |
| deploy_ml_video.py | Metric learning video stream inference script. See the comments inside the script for details. The output is the features of the corresponding dimension. Subsequent operations are modified according to the application scenario. |
| deploy_multl_image.py | Multi-label classification single-image inference script. You need to add test images yourself and modify the path for reading the image in the script. |
| deploy_multl_video.py | Multi-label classification video stream inference script. See the comments inside the script for details. |

##### Deployment Instructions

- 📢 If the effect is not ideal when deploying the model, first adjust the threshold of the corresponding task and the resolution of the inference image to test whether the results can be improved!

- 📢 Learn to locate problems, such as checking the AICube model evaluation results. If the image is normal, it may be a problem with the deployment code, model conversion, or threshold. You can choose to adjust the quantization method or adjust the deployment parameters for optimization!

- 📢 AICube has a large number of training parameters. Users who understand deep learning can adjust the training parameters according to the possible optimization directions, and adjust the parameters of the model training to achieve retraining and conversion!

<a id="ai-resource-management"></a>

## AI Resource Management and Memory Optimization

AI inference on K230 uses three kinds of memory: the MicroPython heap, the nncase runtime memory pool, and the physical memory of the media module. The **nncase memory pool only grows**. After a kmodel has been loaded, releasing the kpu instance still leaves that memory in the pool, and it must be returned explicitly. This is the pitfall long-running AI applications hit most often: a single model runs fine, but the second model fails to load or aborts as soon as the application switches models or apps.

This chapter first compares the two main-loop patterns used in the examples, then describes the correct way to release resources.

<a id="ai-standard-template"></a>

<a id="main-loop-patterns"></a>

### Two Main Loop Patterns

The examples use two main-loop patterns. New code should follow the second one.

**Writing I: Simplified (most routines)**

Most examples under `05-AI-Demo`, all examples under `20-YOLO-Module-Examples`, and `21-AI-With-Others/ai_uart.py` use this form. The examples in this document and in the API manuals match those examples:

```python
    pl = PipeLine(rgb888p_size=rgb888p_size, display_mode=display_mode, display_size=display_size)
    pl.create()
    display_size = pl.get_display_size()        # get actual display resolution after create
    app = MyApp(..., rgb888p_size=rgb888p_size, display_size=display_size)
    app.config_preprocess()
    while True:
        with ScopedTiming("total", 1):
            img = pl.get_frame()
            res = app.run(img)
            app.draw_result(pl, res)
            pl.show_image()
            gc.collect()
    app.deinit()
    pl.destroy()
```

```{admonition} Note
:class: warning
This `while True` has no normal exit, so **`app.deinit()` and `pl.destroy()` at the end never run**. Stopping the script in the IDE interrupts it with an exception, and the resources are not released. The next run can then fail because the nncase pool is out of memory. Power-cycling the board recovers it.

The routine is written to highlight algorithmic logic and reduce interference. Run demo experience is no problem, but **Change to two when you write your own application**。
```

**Writing two: with resource recovery (new routine)**

Newer examples in `05-AI-Demo` — `bytetrack.py`, `ocsort.py`, `deepsort.py`, `botsort.py`, `face_masking_count.py`, `nanotracker.py`, `keyword_spotting.py`, `multi_kws.py`, and `tts_zh.py` — and the two UVC examples under `21-AI-With-Others` release resources on exit. `bytetrack.py` is a typical case:

```python
import os, gc

def main():
    # auto selects the default driver according to the development board; can manually change to hdmi/lcd/st7701/nt35516 modes
    display_mode="auto"
    # None uses the SDK default resolution; manually specify when changing screen specifications, e.g. [640,480]
    display_size=None
    rgb888p_size=[1280,720]
    # ... other parameters omitted

    pl=None
    app=None
    img=None
    res=None
    os.exitpoint(os.EXITPOINT_ENABLE)           # allow the IDE stop button to interrupt the main loop
    try:
        pl=PipeLine(rgb888p_size=rgb888p_size,display_mode=display_mode,display_size=display_size)
        pl.create()
        display_size=pl.get_display_size()      # get actual display resolution after create
        app=MyApp(...)
        app.config_preprocess()

        while True:
            os.exitpoint()                      # respond to stop request
            with ScopedTiming("total",1):
                img=pl.get_frame()
                res=app.run(img)
                app.draw_result(pl,res)
                pl.show_image()
                gc.collect()
    except KeyboardInterrupt:
        print("stopped")
    except Exception as error:
        if "IDE interrupt" in str(error):       # IDE stop raises an exception, which is not an error
            print("stopped")
        else:
            raise
    finally:
        os.exitpoint(os.EXITPOINT_ENABLE_SLEEP)
        img=None
        res=None
        # Release order: model first, then PipeLine; wrap each in try to prevent one failure from affecting subsequent ones
        try:
            if app is not None:
                app.deinit()
        except BaseException as error:
            print("cleanup app failed:", error)
        app=None
        try:
            if pl is not None:
                pl.destroy()
        except BaseException as error:
            print("cleanup pipeline failed:", error)
        pl=None
        gc.collect()
```

Key points:

| Point | Description |
| --- | --- |
| `display_mode="auto"` + `display_size=None` | The same script can be run by `libs/DisplayConfig.py` on a `os.uname()` checklist, and the same script can be run in a different development board. [PipeLine Handbook](./api/aidemo/pipeline_module_api_manual.md#pipeline-constructor) |
| Read `get_display_size()` after `create()` | The panel driver may reject the requested resolution and use its own default. The `display_size` passed to the constructor is then replaced by the actual size. |
| `os.exitpoint()` | Without it, the IDE stop button cannot interrupt the main loop in time. |
| `try ... finally` | Every exit path releases resources. Release the model (`deinit()`) first, then the PipeLine (`destroy()`). |
| A separate `try` for each release | If one resource fails to release, the remaining resources are still released. |

### Release Order

AI application resources depend on each other. The release order cannot be reversed:

```text
AI 模型实例 (deinit)  →  PipeLine (destroy)
      ↓
  kpu.release()                 解释器持有输入/输出 tensor 的引用，
      ↓                          必须先释放解释器再释放 tensor
  tensor / results 清空
      ↓
  ai2d.deinit()
      ↓
  gc.collect() + nn.shrink_memory_pool()
```

The good news is this process. [`AIBase.deinit()`](./api/aidemo/aibase_module_api_manual.md#deinit) It's sealed.**Including the last. `gc.collect()` and `shrink_memory_pool()`**. Inherit `AIBase` applications by pressing [Two Main Loop Patterns](#main-loop-patterns)Yes. `finally` Literally call `app.deinit()` and `pl.destroy()` Well, you don't have to touch it yourself. `kpu.release()` This level.

```{admonition} Note
:class: warning
Wrap the main loop in `try ... finally`. Clicking stop in the IDE raises an exception in the script. Without `finally`, the model resources are not released, and the next run can fail for lack of memory. Also call `os.exitpoint(os.EXITPOINT_ENABLE)` at the start and `os.exitpoint()` inside the loop, so an IDE stop request takes effect promptly.
```

<a id="multi-model-switching"></a>

### Multi-model Switching

When one script loads several kmodels in sequence, **the previous model must be fully released before the next one is loaded**:

```python
# Error: directly overwriting the variable leaves the old model's memory in the nncase memory pool
app = ModelA(...)
app = ModelB(...)          # Most likely fails here due to insufficient memory

# Correct
app = ModelA(...)
...
app.deinit()               # Internally already includes gc.collect() + shrink_memory_pool()
app = None
app = ModelB(...)
```

`28-APP_CENTER/model_cleanup.py` on the board provides two helpers that can be reused directly:

| Function | Purpose |
| --- | --- |
| `deinit_model(model, pipelines=(), tensor_lists=())` | In addition to `AIBase.deinit()`, releases tensor lists and `Ai2d` instances created by the subclass. Suitable for multi-stage preprocessing and multi-input models. |
| `deinit_with_retry(model)` | On a failed release, calls `gc.collect()` and retries once. `deinit()` is idempotent, so a retry is safe. |

### Memory Accounting for Models That Stay Loaded Together

When several models stay resident at the same time, the cost is the sum of their weights and their output tensors. Take the body-segmentation model `body_seg.kmodel`: the weights are about 25 MB, and the output tensor is `512*512*15*4 B ≈ 15.7 MB`. Running it alone is already close to the memory limit, so loading a second model beside it will fail.

A multi-model application therefore has two choices:

- **Serial:** release one model before loading the next. See the previous section. This fits a dependent flow such as detection followed by recognition, but each switch pays the load time.
- **Parallel:** keep them resident together after confirming that the total memory is enough. This fits frame-rate-sensitive cases where every model is small (for example `21-AI-With-Others/ai_multi_thread.py`). The **KPU is a mutually exclusive resource**, so multi-threaded inference must serialize access to the KPU.

### Ownership of Ai2d and Tensors

- The tensor returned by `Ai2d.run()` is reused by the instance. The next `run()` overwrites its contents. Do not `release()` it yourself, and do not keep a reference across frames.
- The mask buffer for a segmentation task is allocated by the caller and reused (the last argument of `aidemo.*_seg_postprocess`). Do not allocate a new one every frame.
- An `image.Image(..., alloc=image.ALLOC_REF, data=...)` is only a reference. The lifetime of the underlying data belongs to its owner. Do not use that Image after the underlying data is gone.

### Troubleshooting Memory Problems

| Symptom | Likely cause |
| --- | --- |
| The script fails on the second run and works again after a reboot | The previous exit did not call `deinit()`, so the memory was not returned. Check `try/finally`. |
| Loading the second model reports insufficient memory | `deinit()` was not called before the switch, or the models are too large to coexist. |
| The application gets slower over a long run and eventually crashes | The main loop is missing `gc.collect()`, or it creates new objects every frame (for example `image.Image(...)` every frame, or `build()` on ai2d every frame). |
| `deinit()` raises an exception | A native resource failed to release. The resource is kept so it can be retried. Follow `deinit_with_retry`: call `gc.collect()` and then call it again. |

`nncase_runtime.version()` can also be used to confirm that the runtime version on the board matches the major version of the nncase compiler that converted the kmodel on the PC. A version mismatch also makes kmodel loading fail.

## Advanced Development

Here are some complex examples for different scenarios, based on AI + other modules, to achieve advanced development.

### AI Multithreaded Inference

Use multithreading to enable multiple AI models to perform inference simultaneously. Note that KPU access is mutually exclusive. Taking YOLOv8 detection and face detection as examples, this shows how to use multithreading for simultaneous inference. The example code is as follows:

```python
from libs.PipeLine import PipeLine
from libs.AIBase import AIBase
from libs.AI2D import Ai2d
from libs.Utils import *
import nncase_runtime as nn
import ulab.numpy as np
import aidemo
from media.display import *
from media.media import *
from media.sensor import *
import time, os, sys, gc
import lvgl as lv
from machine import TOUCH
from machine import RTC
import _thread

DISPLAY_WIDTH = ALIGN_UP(800, 16)
DISPLAY_HEIGHT = 480

sensor = None
rgb888p_size=[1280,720]
display_size = [800, 480]
face_det_stop=False
yolo_det_stop=False
face_osd_img=None
yolo_osd_img=None
lock = _thread.allocate_lock()

# 自定义YOLOv8检测类
class ObjectDetectionApp(AIBase):
    def __init__(self,kmodel_path,labels,model_input_size,max_boxes_num,confidence_threshold=0.5,nms_threshold=0.2,rgb888p_size=[224,224],display_size=[1920,1080],debug_mode=0):
        super().__init__(kmodel_path,model_input_size,rgb888p_size,debug_mode)
        self.kmodel_path=kmodel_path
        self.labels=labels
        self.model_input_size=model_input_size
        self.confidence_threshold=confidence_threshold
        self.nms_threshold=nms_threshold
        self.max_boxes_num=max_boxes_num
        self.rgb888p_size=[ALIGN_UP(rgb888p_size[0],16),rgb888p_size[1]]
        self.display_size=[ALIGN_UP(display_size[0],16),display_size[1]]
        self.debug_mode=debug_mode
        self.color_four=get_colors(len(self.labels))
        self.x_factor = float(self.rgb888p_size[0])/self.model_input_size[0]
        self.y_factor = float(self.rgb888p_size[1])/self.model_input_size[1]
        self.ai2d=Ai2d(debug_mode)
        self.ai2d.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT,nn.ai2d_format.NCHW_FMT,np.uint8, np.uint8)

    # 配置预处理操作，这里使用了resize，Ai2d支持crop/shift/pad/resize/affine，具体代码请打开/sdcard/libs/AI2D.py查看
    def config_preprocess(self,input_image_size=None):
        with ScopedTiming("set preprocess config",self.debug_mode > 0):
            ai2d_input_size=input_image_size if input_image_size else self.rgb888p_size
            top,bottom,left,right,self.scale=letterbox_pad_param(self.rgb888p_size,self.model_input_size)
            self.ai2d.pad([0,0,0,0,top,bottom,left,right], 0, [128,128,128])
            self.ai2d.resize(nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)
            self.ai2d.build([1,3,ai2d_input_size[1],ai2d_input_size[0]],[1,3,self.model_input_size[1],self.model_input_size[0]])

    def postprocess(self,results):
        with ScopedTiming("postprocess",self.debug_mode > 0):
            new_result=results[0][0].transpose()
            det_res = aidemo.yolov8_det_postprocess(new_result.copy(),[self.rgb888p_size[1],self.rgb888p_size[0]],[self.model_input_size[1],self.model_input_size[0]],[self.display_size[1],self.display_size[0]],len(self.labels),self.confidence_threshold,self.nms_threshold,self.max_boxes_num)
            return det_res

    def draw_result(self,osd_img,dets):
        with ScopedTiming("display_draw",self.debug_mode >0):
            osd_img.clear()
            if dets:
                for i in range(len(dets[0])):
                    x, y, w, h = map(lambda x: int(round(x, 0)), dets[0][i])
                    osd_img.draw_rectangle(x,y, w, h, color=self.color_four[dets[1][i]],thickness=4)
                    osd_img.draw_string_advanced(x, y-50,32," " + self.labels[dets[1][i]] + " " + str(round(dets[2][i],2)) , color=self.color_four[dets[1][i]])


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
            top, bottom, left, right,_ = letterbox_pad_param(self.rgb888p_size,self.model_input_size)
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
    def draw_result(self, osd_img, dets):
        with ScopedTiming("display_draw", self.debug_mode > 0):
            osd_img.clear()
            if dets:
                for det in dets:
                    # 将检测框的坐标转换为显示分辨率下的坐标
                    x, y, w, h = map(lambda x: int(round(x, 0)), det[:4])
                    x = x * self.display_size[0] // self.rgb888p_size[0]
                    y = y * self.display_size[1] // self.rgb888p_size[1]
                    w = w * self.display_size[0] // self.rgb888p_size[0]
                    h = h * self.display_size[1] // self.rgb888p_size[1]
                    osd_img.draw_rectangle(x, y, w, h, color=(255, 255, 0, 255), thickness=2)


def face_det_thread():
    global sensor,osd_img,rgb888p_size,display_size,face_osd_img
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
    face_det = FaceDetectionApp(kmodel_path, model_input_size=[320, 320], anchors=anchors, confidence_threshold=confidence_threshold, nms_threshold=nms_threshold, rgb888p_size=rgb888p_size, display_size=display_size, debug_mode=0)
    face_det.config_preprocess()  # 配置预处理
    while True:
        if face_det_stop:
            break
        img_2 = sensor.snapshot(chn = CAM_CHN_ID_2)
        img_np =img_2.to_numpy_ref()
        with lock:
            res = face_det.run(img_np)         # 推理当前帧
        face_det.draw_result(face_osd_img, res)   # 绘制结果
        Display.show_image(face_osd_img, 0, 0, Display.LAYER_OSD2)
        gc.collect()
    face_det.deinit()


def yolov8_det_thread():
    global sensor,osd_img,rgb888p_size,display_size,yolo_osd_img
    kmodel_path="/sdcard/examples/kmodel/yolov8n_224.kmodel"
    labels = ["person", "bicycle", "car", "motorcycle", "airplane", "bus", "train", "truck", "boat", "traffic light", "fire hydrant", "stop sign", "parking meter", "bench", "bird", "cat", "dog", "horse", "sheep", "cow", "elephant", "bear", "zebra", "giraffe", "backpack", "umbrella", "handbag", "tie", "suitcase", "frisbee", "skis", "snowboard", "sports ball", "kite", "baseball bat", "baseball glove", "skateboard", "surfboard", "tennis racket", "bottle", "wine glass", "cup", "fork", "knife", "spoon", "bowl", "banana", "apple", "sandwich", "orange", "broccoli", "carrot", "hot dog", "pizza", "donut", "cake", "chair", "couch", "potted plant", "bed", "dining table", "toilet", "tv", "laptop", "mouse", "remote", "keyboard", "cell phone", "microwave", "oven", "toaster", "sink", "refrigerator", "book", "clock", "vase", "scissors", "teddy bear", "hair drier", "toothbrush"]
    confidence_threshold = 0.3
    nms_threshold = 0.4
    ob_det=ObjectDetectionApp(kmodel_path,labels=labels,model_input_size=[224,224],max_boxes_num=50,confidence_threshold=confidence_threshold,nms_threshold=nms_threshold,rgb888p_size=rgb888p_size,display_size=display_size,debug_mode=0)
    ob_det.config_preprocess()
    while True:
        if yolo_det_stop:
            break
        img_2 = sensor.snapshot(chn = CAM_CHN_ID_2)
        img_np =img_2.to_numpy_ref()
        with lock:
            det_res = ob_det.run(img_np)
        ob_det.draw_result(yolo_osd_img, det_res)
        Display.show_image(yolo_osd_img, 0, 0, Display.LAYER_OSD1)
        gc.collect()
    ob_det.deinit()


def media_init():
    global sensor,osd_img,rgb888p_size,display_size,face_osd_img,yolo_osd_img
    Display.init(Display.ST7701, width = DISPLAY_WIDTH, height = DISPLAY_HEIGHT, to_ide = True, osd_num=3)
    sensor = Sensor(fps=30)
    sensor.reset()
    sensor.set_framesize(w = 800, h = 480,chn=CAM_CHN_ID_0)
    sensor.set_pixformat(Sensor.YUV420SP)
    sensor.set_framesize(w = rgb888p_size[0], h = rgb888p_size[1], chn=CAM_CHN_ID_2)
    sensor.set_pixformat(Sensor.RGBP888, chn=CAM_CHN_ID_2)

    sensor_bind_info = sensor.bind_info(x = 0, y = 0, chn = CAM_CHN_ID_0)
    Display.bind_layer(**sensor_bind_info, layer = Display.LAYER_VIDEO1)
    face_osd_img = image.Image(display_size[0], display_size[1], image.ARGB8888)
    yolo_osd_img = image.Image(display_size[0], display_size[1], image.ARGB8888)
    MediaManager.init()
    sensor.run()

def media_deinit():
    global sensor
    os.exitpoint(os.EXITPOINT_ENABLE_SLEEP)
    sensor.stop()
    Display.deinit()
    time.sleep_ms(50)
    MediaManager.deinit()

if __name__ == "__main__":
    media_init()
    _thread.start_new_thread(yolov8_det_thread,())
    _thread.start_new_thread(face_det_thread,())
    try:
        while True:
            time.sleep_ms(50)
    except BaseException as e:
        import sys
        sys.print_exception(e)
        yolo_det_stop=True
        face_det_stop=True
    media_deinit()
    gc.collect()
```

### AI+UART Communication

After AI inference is complete, how to send the recognized content to the host computer via serial port. Here, taking YOLOv8 detection as the AI part as an example, it shows how to use UART communication to implement AI+UART communication. The example code is as follows:

```{warning}
This example requires connecting physical UART pins. Before wiring, you must confirm whether the development board uses 1.8 V or 3.3 V I/O levels. Using 5 V signals and the low-quality CH340G module shown in the documentation images is prohibited. For complete requirements, see [Serial Port Levels and Adapter Module Safety](./example/peripheral/uart.md).
```

```python
from libs.PipeLine import PipeLine
from libs.AIBase import AIBase
from libs.AI2D import Ai2d
from libs.Utils import *
import os, sys, ujson, gc, math
from media.media import *
import nncase_runtime as nn
import ulab.numpy as np
import image
import aidemo
from machine import UART
from machine import FPIOA
import time

# Custom YOLOv8 object detection class
class ObjectDetectionApp(AIBase):
    def __init__(self, kmodel_path, labels, model_input_size, max_boxes_num, confidence_threshold=0.5, nms_threshold=0.2, rgb888p_size=[224,224], display_size=[1920,1080], debug_mode=0):
        """
        Initialize object detection system.

        Parameters:
        - kmodel_path: Path to YOLOv8 KModel.
        - labels: List of class labels.
        - model_input_size: Model input resolution.
        - max_boxes_num: Max detection results to keep.
        - confidence_threshold: Detection score threshold.
        - nms_threshold: Non-max suppression threshold.
        - rgb888p_size: Camera input size (aligned to 16-width).
        - display_size: Output display size.
        - debug_mode: Enable debug timing logs.
        """
        super().__init__(kmodel_path, model_input_size, rgb888p_size, debug_mode)
        self.kmodel_path = kmodel_path
        self.labels = labels
        self.model_input_size = model_input_size
        self.confidence_threshold = confidence_threshold
        self.nms_threshold = nms_threshold
        self.max_boxes_num = max_boxes_num

        # Align width to multiple of 16 for hardware compatibility
        self.rgb888p_size = [ALIGN_UP(rgb888p_size[0], 16), rgb888p_size[1]]
        self.display_size = [ALIGN_UP(display_size[0], 16), display_size[1]]
        self.debug_mode = debug_mode

        # Predefined colors for each class
        self.color_four = get_colors(len(self.labels))

        # Input scaling factors
        self.x_factor = float(self.rgb888p_size[0]) / self.model_input_size[0]
        self.y_factor = float(self.rgb888p_size[1]) / self.model_input_size[1]

        # Ai2d instance for preprocessing
        self.ai2d = Ai2d(debug_mode)
        self.ai2d.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)

        # Configure UART pins using FPIOA
        self.fpioa = FPIOA()
        self.fpioa.set_function(3, self.fpioa.UART1_TXD, ie=1, oe=1)
        self.fpioa.set_function(4, self.fpioa.UART1_RXD, ie=1, oe=1)

        # Initialize UART1
        self.uart = UART(UART.UART1, baudrate=115200, bits=UART.EIGHTBITS, parity=UART.PARITY_NONE, stop=UART.STOPBITS_ONE)

    def config_preprocess(self, input_image_size=None):
        """
        Configure pre-processing: padding and resizing using Ai2d.
        """
        with ScopedTiming("set preprocess config", self.debug_mode > 0):
            ai2d_input_size = input_image_size if input_image_size else self.rgb888p_size
            top, bottom, left, right, self.scale = letterbox_pad_param(self.rgb888p_size, self.model_input_size)
            self.ai2d.pad([0,0,0,0,top,bottom,left,right], 0, [128,128,128])
            self.ai2d.resize(nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)
            self.ai2d.build(
                [1, 3, ai2d_input_size[1], ai2d_input_size[0]],
                [1, 3, self.model_input_size[1], self.model_input_size[0]]
            )

    def preprocess(self, input_np):
        """
        Prepare numpy image for inference.
        """
        with ScopedTiming("preprocess", self.debug_mode > 0):
            return [nn.from_numpy(input_np)]

    def postprocess(self, results):
        """
        Apply YOLOv8 post-processing including NMS and thresholding.
        """
        with ScopedTiming("postprocess", self.debug_mode > 0):
            new_result = results[0][0].transpose()
            det_res = aidemo.yolov8_det_postprocess(
                new_result.copy(),
                [self.rgb888p_size[1], self.rgb888p_size[0]],
                [self.model_input_size[1], self.model_input_size[0]],
                [self.display_size[1], self.display_size[0]],
                len(self.labels),
                self.confidence_threshold,
                self.nms_threshold,
                self.max_boxes_num
            )
            return det_res

    def draw_result(self, pl, dets):
        """
        Draw detection results and send label info via UART.
        """
        with ScopedTiming("display_draw", self.debug_mode > 0):
            if dets:
                pl.osd_img.clear()
                for i in range(len(dets[0])):
                    x, y, w, h = map(lambda x: int(round(x, 0)), dets[0][i])
                    pl.osd_img.draw_rectangle(x, y, w, h, color=self.color_four[dets[1][i]], thickness=4)
                    pl.osd_img.draw_string_advanced(
                        x, y - 50, 32,
                        " " + self.labels[dets[1][i]] + " " + str(round(dets[2][i], 2)),
                        color=self.color_four[dets[1][i]]
                    )
                    # Send detected label over UART
                    uart_write_res = self.labels[dets[1][i]] + " "
                    self.uart.write(uart_write_res.encode("utf-8"))
            else:
                pl.osd_img.clear()

if __name__ == "__main__":
    # Display mode: "auto" 按开发板型号自动选择屏驱动；也可显式指定 hdmi/lcd/st7701 等
    display_mode = "auto"
    # None 表示使用屏驱动的默认分辨率
    display_size = None
    rgb888p_size = [224, 224]
    kmodel_path = "/sdcard/examples/kmodel/yolov8n_224.kmodel"

    # Class labels for COCO dataset
    labels = ["person", "bicycle", "car", "motorcycle", "airplane", "bus", "train", "truck", "boat",
              "traffic light", "fire hydrant", "stop sign", "parking meter", "bench", "bird", "cat",
              "dog", "horse", "sheep", "cow", "elephant", "bear", "zebra", "giraffe", "backpack",
              "umbrella", "handbag", "tie", "suitcase", "frisbee", "skis", "snowboard", "sports ball",
              "kite", "baseball bat", "baseball glove", "skateboard", "surfboard", "tennis racket",
              "bottle", "wine glass", "cup", "fork", "knife", "spoon", "bowl", "banana", "apple",
              "sandwich", "orange", "broccoli", "carrot", "hot dog", "pizza", "donut", "cake", "chair",
              "couch", "potted plant", "bed", "dining table", "toilet", "tv", "laptop", "mouse", "remote",
              "keyboard", "cell phone", "microwave", "oven", "toaster", "sink", "refrigerator", "book",
              "clock", "vase", "scissors", "teddy bear", "hair drier", "toothbrush"]

    confidence_threshold = 0.3
    nms_threshold = 0.4
    max_boxes_num = 30

    # Initialize the PipeLine. rgb888p_size is the AI input resolution and display_size is the display resolution
    pl = PipeLine(rgb888p_size=rgb888p_size, display_mode=display_mode, display_size=display_size)
    # Create the PipeLine. Pass sensor_id to select a camera when needed, for example pl.create(sensor_id=2)
    pl.create()
    display_size = pl.get_display_size()

    # Initialize detection app
    ob_det = ObjectDetectionApp(
        kmodel_path,
        labels=labels,
        model_input_size=[224, 224],
        max_boxes_num=max_boxes_num,
        confidence_threshold=confidence_threshold,
        nms_threshold=nms_threshold,
        rgb888p_size=rgb888p_size,
        display_size=display_size,
        debug_mode=0
    )
    ob_det.config_preprocess()

    # Real-time processing loop
    while True:
        with ScopedTiming("total", 1):
            img = pl.get_frame()                         # Capture frame
            res = ob_det.run(img)                        # Run inference
            ob_det.draw_result(pl, res)                  # Draw results
            pl.show_image()                              # Display results
            gc.collect()                                 # Free memory

    ob_det.deinit()
    pl.destroy()
```

### Multi-Camera AI Inference

Multi-camera AI inference refers to using multiple cameras simultaneously for AI inference. Here, using two cameras for YOLOv8 detection and face detection as an example, this section demonstrates how to implement AI inference with dual-camera multithreading. The example code is as follows:

```python
import os,sys
from media.sensor import *
from media.display import *
from media.media import *
import nncase_runtime as nn
import ulab.numpy as np
import time,image,random,gc
from libs.AIBase import AIBase
from libs.AI2D import Ai2d
from libs.Utils import *
import aidemo
import _thread

# 一些初始化设置
DISPLAY_WIDTH=ALIGN_UP(1920, 16)
DISPLAY_HEIGHT=1080
display_size=[DISPLAY_WIDTH//2,DISPLAY_HEIGHT//2]
sensor1 = None
sensor2 = None
yolo_rgb888p_size=[224,224]
face_rgb888p_size=[640,360]
face_det_run=True
yolo_det_run=True
face_osd_img=None
yolo_osd_img=None
lock = _thread.allocate_lock()

# 自定义YOLOv8检测类
class ObjectDetectionApp(AIBase):
    def __init__(self,kmodel_path,labels,model_input_size,max_boxes_num,confidence_threshold=0.5,nms_threshold=0.2,rgb888p_size=[224,224],display_size=[1920,1080],debug_mode=0):
        super().__init__(kmodel_path,model_input_size,rgb888p_size,debug_mode)
        self.kmodel_path=kmodel_path
        self.labels=labels
        # 模型输入分辨率
        self.model_input_size=model_input_size
        # 阈值设置
        self.confidence_threshold=confidence_threshold
        self.nms_threshold=nms_threshold
        self.max_boxes_num=max_boxes_num
        # sensor给到AI的图像分辨率
        self.rgb888p_size=[ALIGN_UP(rgb888p_size[0],16),rgb888p_size[1]]
        # 显示分辨率
        self.display_size=[ALIGN_UP(display_size[0],16),display_size[1]]
        self.debug_mode=debug_mode
        # 检测框预置颜色值
        self.color_four=get_colors(len(self.labels))
        # 宽高缩放比例
        self.x_factor = float(self.rgb888p_size[0])/self.model_input_size[0]
        self.y_factor = float(self.rgb888p_size[1])/self.model_input_size[1]
        # Ai2d实例，用于实现模型预处理
        self.ai2d=Ai2d(debug_mode)
        # 设置Ai2d的输入输出格式和类型
        self.ai2d.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT,nn.ai2d_format.NCHW_FMT,np.uint8, np.uint8)

    # 配置预处理操作，这里使用了resize，Ai2d支持crop/shift/pad/resize/affine，具体代码请打开/sdcard/libs/AI2D.py查看
    def config_preprocess(self,input_image_size=None):
        with ScopedTiming("set preprocess config",self.debug_mode > 0):
            # 初始化ai2d预处理配置，默认为sensor给到AI的尺寸，您可以通过设置input_image_size自行修改输入尺寸
            ai2d_input_size=input_image_size if input_image_size else self.rgb888p_size
            top,bottom,left,right,self.scale=letterbox_pad_param(self.rgb888p_size,self.model_input_size)
            # 配置padding预处理
            self.ai2d.pad([0,0,0,0,top,bottom,left,right], 0, [128,128,128])
            self.ai2d.resize(nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)
            self.ai2d.build([1,3,ai2d_input_size[1],ai2d_input_size[0]],[1,3,self.model_input_size[1],self.model_input_size[0]])

    def preprocess(self,input_np):
        with ScopedTiming("preprocess",self.debug_mode > 0):
            return [nn.from_numpy(input_np)]

    # 自定义当前任务的后处理
    def postprocess(self,results):
        with ScopedTiming("postprocess",self.debug_mode > 0):
            new_result=results[0][0].transpose()
            det_res = aidemo.yolov8_det_postprocess(new_result.copy(),[self.rgb888p_size[1],self.rgb888p_size[0]],[self.model_input_size[1],self.model_input_size[0]],[self.display_size[1],self.display_size[0]],len(self.labels),self.confidence_threshold,self.nms_threshold,self.max_boxes_num)
            return det_res
    # 资源释放
    def deinit(self):
         del self.kpu
         del self.ai2d
         self.tensors.clear()
         del self.tensors
         gc.collect()
         time.sleep_ms(50)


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
             top, bottom, left, right,_ = letterbox_pad_param(self.rgb888p_size,self.model_input_size)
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

    # 资源释放
    def deinit(self):
         del self.kpu
         del self.ai2d
         self.tensors.clear()
         del self.tensors
         gc.collect()
         time.sleep_ms(50)

#人脸检测线程
def face_det_thread():
     global display_size,sensor1,osd_img,face_rgb888p_size,face_osd_img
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
     face_det = FaceDetectionApp(kmodel_path, model_input_size=[320, 320], anchors=anchors, confidence_threshold=confidence_threshold, nms_threshold=nms_threshold, rgb888p_size=face_rgb888p_size, display_size=display_size, debug_mode=0)
     face_det.config_preprocess()  # 配置预处理
     while face_det_run:
         img = sensor1.snapshot(chn = CAM_CHN_ID_1)
         img_np =img.to_numpy_ref()
         with lock:
             res = face_det.run(img_np)         # 推理当前帧
         face_osd_img.clear()
         if res:
             for det in res:
                 # 将检测框的坐标转换为显示分辨率下的坐标
                 x, y, w, h = map(lambda x: int(round(x, 0)), det[:4])
                 x = x * display_size[0] // face_rgb888p_size[0]
                 y = y * display_size[1] // face_rgb888p_size[1]
                 w = w * display_size[0] // face_rgb888p_size[0]
                 h = h * display_size[1] // face_rgb888p_size[1]
                 face_osd_img.draw_rectangle(x, y, w, h, color=(255, 255, 0, 255), thickness=2)
         Display.show_image(face_osd_img, 0, 0, Display.LAYER_OSD1)
         del img
         del img_np
         gc.collect()
     del face_osd_img
     face_det.deinit()

# YOLOv8检测线程
def yolov8_det_thread():
     global display_size,sensor2,osd_img,yolo_rgb888p_size,yolo_osd_img
     kmodel_path="/sdcard/examples/kmodel/yolov8n_224.kmodel"
     labels = ["person", "bicycle", "car", "motorcycle", "airplane", "bus", "train", "truck", "boat", "traffic light", "fire hydrant", "stop sign", "parking meter", "bench", "bird", "cat", "dog", "horse", "sheep", "cow", "elephant", "bear", "zebra", "giraffe", "backpack", "umbrella", "handbag", "tie", "suitcase", "frisbee", "skis", "snowboard", "sports ball", "kite", "baseball bat", "baseball glove", "skateboard", "surfboard", "tennis racket", "bottle", "wine glass", "cup", "fork", "knife", "spoon", "bowl", "banana", "apple", "sandwich", "orange", "broccoli", "carrot", "hot dog", "pizza", "donut", "cake", "chair", "couch", "potted plant", "bed", "dining table", "toilet", "tv", "laptop", "mouse", "remote", "keyboard", "cell phone", "microwave", "oven", "toaster", "sink", "refrigerator", "book", "clock", "vase", "scissors", "teddy bear", "hair drier", "toothbrush"]
     confidence_threshold = 0.3
     nms_threshold = 0.4
     color_four=get_colors(len(labels))
     ob_det=ObjectDetectionApp(kmodel_path,labels=labels,model_input_size=[224,224],max_boxes_num=50,confidence_threshold=confidence_threshold,nms_threshold=nms_threshold,rgb888p_size=yolo_rgb888p_size,display_size=display_size,debug_mode=0)
     ob_det.config_preprocess()
     while yolo_det_run:
         img = sensor2.snapshot(chn = CAM_CHN_ID_1)
         img_np =img.to_numpy_ref()
         with lock:
             res = ob_det.run(img_np)

         yolo_osd_img.clear()
         for i in range(len(res[0])):
             x, y, w, h = map(lambda x: int(round(x, 0)), res[0][i])
             x=x+display_size[0]
             y=y+display_size[1]
             yolo_osd_img.draw_rectangle(x,y, w, h, color=color_four[res[1][i]],thickness=4)
             yolo_osd_img.draw_string_advanced( x , y-50,32," " + labels[res[1][i]] + " " + str(round(res[2][i],2)) , color=color_four[res[1][i]])

         Display.show_image(yolo_osd_img, 0, 0, Display.LAYER_OSD2)
         del img
         del img_np
         gc.collect()
     del yolo_osd_img
     ob_det.deinit()

def media_init():
    global display_size,sensor1,sensor2,yolo_rgb888p_size,face_rgb888p_size,face_osd_img,yolo_osd_img
    #-----------------------------Sensor1初始化部分-------------------------------
    sensor1 = Sensor(id=1)
    sensor1.reset()
    # 设置水平镜像和垂直翻转，不同板子的方向不同，通过配置这两个参数使画面转正
    #sensor1.set_hmirror(False)
    #sensor1.set_vflip(False)
    # 配置sensor1的多通道出图，每个通道的出图格式和分辨率可以不同，最多可以出三路图，参考sensor API文档
    # 通道0直接给到显示VO，格式为YUV420
    sensor1.set_framesize(width = display_size[0], height = display_size[1],chn=CAM_CHN_ID_0)
    sensor1.set_pixformat(Sensor.YUV420SP,chn=CAM_CHN_ID_0)
    # 通道1给到AI做算法处理，格式为RGB888P
    sensor1.set_framesize(width = face_rgb888p_size[0] , height = face_rgb888p_size[1], chn=CAM_CHN_ID_1)
    # set chn1 output format
    sensor1.set_pixformat(Sensor.RGBP888, chn=CAM_CHN_ID_1)

    # 绑定通道0的摄像头图像到屏幕，防止另一个通道的AI推理过程太慢影响显示过程，导致出现卡顿效果
    sensor_bind_info1 = sensor1.bind_info(x = 0, y = 0, chn = CAM_CHN_ID_0)
    Display.bind_layer(**sensor_bind_info1, layer = Display.LAYER_VIDEO1)

    #-----------------------------Sensor2初始化部分-------------------------------
    sensor2 = Sensor(id=2)
    sensor2.reset()
    # 设置水平镜像和垂直翻转，不同板子的方向不同，通过配置这两个参数使画面转正
    #sensor2.set_hmirror(False)
    #sensor2.set_vflip(False)

    # 配置sensor2的多通道出图，每个通道的出图格式和分辨率可以不同，最多可以出三路图，参考sensor API文档
    # 通道0直接给到显示VO，格式为YUV420
    sensor2.set_framesize(width = display_size[0], height = display_size[1],chn=CAM_CHN_ID_0)
    sensor2.set_pixformat(Sensor.YUV420SP,chn=CAM_CHN_ID_0)
    # 通道1给到AI做算法处理，格式为RGB888P
    sensor2.set_framesize(width = yolo_rgb888p_size[0] , height = yolo_rgb888p_size[1], chn=CAM_CHN_ID_1)
    # set chn1 output format
    sensor2.set_pixformat(Sensor.RGBP888, chn=CAM_CHN_ID_1)

    # 绑定通道0的摄像头图像到屏幕，防止另一个通道的AI推理过程太慢影响显示过程，导致出现卡顿效果
    sensor_bind_info2 = sensor2.bind_info(x = display_size[0], y = display_size[1], chn = CAM_CHN_ID_0)
    Display.bind_layer(**sensor_bind_info2, layer = Display.LAYER_VIDEO2)


    # OSD图像初始化,创建一帧和屏幕分辨率同样大的透明图像，用于绘制AI推理结果
    face_osd_img = image.Image(DISPLAY_WIDTH, DISPLAY_HEIGHT, image.ARGB8888)
    yolo_osd_img = image.Image(DISPLAY_WIDTH, DISPLAY_HEIGHT, image.ARGB8888)

    # 设置为LT9611显示
    Display.init(Display.LT9611,osd_num=2, to_ide=True)

    # media初始化
    MediaManager.init()
    sensor1.run()

def media_deinit():
    global sensor1,sensor2,face_osd_img,yolo_osd_img
    sensor1.stop()
    sensor2.stop()
    Display.deinit()
    time.sleep_ms(50)
    MediaManager.deinit()
    nn.shrink_memory_pool()


if __name__=="__main__":
    media_init()
    _thread.start_new_thread(yolov8_det_thread,())
    _thread.start_new_thread(face_det_thread,())

    try:
        while True:
            time.sleep_ms(50)
    except BaseException as e:
        import sys
        sys.print_exception(e)
        yolo_det_run=False
        face_det_run=False
    time.sleep_ms(500)
    media_deinit()
    gc.collect()

```

### AI+UVC Hardware Decoding Inference

Use a UVC camera to acquire images, and use hardware CSC to convert the images to RGB888 format, create tensors, input the tensors into the AI model, get the output results of the AI model, and finally draw the output results on the screen. The AI inference scenario here is YOLOv8 detection. The complete code corresponds to **This PC->CanMV->sdcard->examples->21-AI-With-Others->ai_uvc_hard_decode.py** on the development board. The example code is as follows:

```python
from libs.PipeLine import PipeLine
from libs.AIBase import AIBase
from libs.AI2D import Ai2d
from libs.Utils import *
import os,sys,ujson,gc,math, urandom
from media.display import *
from libs.DisplayConfig import init_display, DisplayImage
from media.media import *
from media.uvc import *
import nncase_runtime as nn
import ulab.numpy as np
import image
import aidemo
from nonai2d import CSC

# Custom YOLOv8 object detection class
class ObjectDetectionApp(AIBase):
    def __init__(self, kmodel_path, labels, model_input_size, max_boxes_num, confidence_threshold=0.5, nms_threshold=0.2, rgb888p_size=[224,224], display_size=[1920,1080], debug_mode=0):
        """
        Initialize object detection system.

        Parameters:
        - kmodel_path: Path to YOLOv8 KModel.
        - labels: List of class labels.
        - model_input_size: Model input size.
        - max_boxes_num: Max detection results to keep.
        - confidence_threshold: Detection score threshold.
        - nms_threshold: Non-max suppression threshold.
        - rgb888p_size: Camera input size (aligned to 16-width).
        - display_size: Output display size.
        - debug_mode: Enable debug timing logs.
        """
        super().__init__(kmodel_path, model_input_size, rgb888p_size, debug_mode)
        self.kmodel_path = kmodel_path
        self.labels = labels
        self.model_input_size = model_input_size
        self.confidence_threshold = confidence_threshold
        self.nms_threshold = nms_threshold
        self.max_boxes_num = max_boxes_num

        # Align width to multiple of 16 for hardware compatibility
        self.rgb888p_size = [ALIGN_UP(rgb888p_size[0], 16), rgb888p_size[1]]
        self.display_size = [ALIGN_UP(display_size[0], 16), display_size[1]]
        self.debug_mode = debug_mode

        # Predefined colors for each class
        self.color_four = get_colors(len(self.labels))

        # Input scaling factors
        self.x_factor = float(self.rgb888p_size[0]) / self.model_input_size[0]
        self.y_factor = float(self.rgb888p_size[1]) / self.model_input_size[1]

        # Ai2d instance for preprocessing
        self.ai2d = Ai2d(debug_mode)
        self.ai2d.set_ai2d_dtype(nn.ai2d_format.RGB_packed, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)

    def config_preprocess(self, input_image_size=None):
        """
        Configure pre-processing: padding and resizing using Ai2d.
        """
        with ScopedTiming("set preprocess config", self.debug_mode > 0):
            ai2d_input_size = input_image_size if input_image_size else self.rgb888p_size
            top, bottom, left, right, self.scale = letterbox_pad_param(self.rgb888p_size, self.model_input_size)
            self.ai2d.pad([0,0,0,0,top,bottom,left,right], 0, [128,128,128])
            self.ai2d.resize(nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)
            self.ai2d.build(
                [1, ai2d_input_size[1], ai2d_input_size[0], 3],
                [1, 3, self.model_input_size[1], self.model_input_size[0]]
            )

    def postprocess(self, results):
        """
        Apply YOLOv8 post-processing including NMS and thresholding.
        """
        with ScopedTiming("postprocess", self.debug_mode > 0):
            new_result = results[0][0].transpose()
            det_res = aidemo.yolov8_det_postprocess(
                new_result.copy(),
                [self.rgb888p_size[1], self.rgb888p_size[0]],
                [self.model_input_size[1], self.model_input_size[0]],
                [self.display_size[1], self.display_size[0]],
                len(self.labels),
                self.confidence_threshold,
                self.nms_threshold,
                self.max_boxes_num
            )
            return det_res

    def draw_result(self, img, dets):
        """
        Draw detection results and send label info via UART.
        """
        with ScopedTiming("display_draw",self.debug_mode >0):
            if dets:
                for i in range(len(dets[0])):
                    x, y, w, h = map(lambda x: int(round(x, 0)), dets[0][i])
                    img.draw_rectangle(x,y, w, h, color=self.color_four[dets[1][i]],thickness=4)
                    img.draw_string_advanced( x , y-50,32," " + self.labels[dets[1][i]] + " " + str(round(dets[2][i],2)) , color=self.color_four[dets[1][i]])


if __name__ == "__main__":

    display_mode = "auto"
    requested_display_size = None  # Optional [width, height] override.

    # Create CSC instance for pixel format conversion (e.g., to RGB888)
    csc = CSC(CSC.PIXEL_FORMAT_RGB_888)

    display_size = init_display(display_mode, requested_display_size, to_ide=True)
    # Reuse AI2D configuration; inference and annotations stay in source coordinates.
    display_resize = None

    # Initialize media manager to manage frame buffers and UVC stream


    # Wait for USB camera to be detected
    while True:
        plugin, dev = UVC.probe()
        if plugin:
            print(f"detect USB Camera {dev}")
            break
        time.sleep_ms(100)

    # Select and configure UVC video mode: 640x480 @ 30 FPS, MJPEG format
    mode = UVC.video_mode(640, 480, UVC.FOURCC_MJPEG, 30)
    succ, mode = UVC.select_video_mode(mode)
    print(f"select mode success: {succ}, mode: {mode}")

    # Define input image from USB camera (sensor side)
    rgb888p_size = [640, 480]

    # Path to the YOLOv8n kmodel
    kmodel_path = "/sdcard/examples/kmodel/yolov8n_224.kmodel"

    # COCO class labels used for detection
    labels = ["person", "bicycle", "car", "motorcycle", "airplane", "bus", "train", "truck", "boat",
              "traffic light", "fire hydrant", "stop sign", "parking meter", "bench", "bird", "cat",
              "dog", "horse", "sheep", "cow", "elephant", "bear", "zebra", "giraffe", "backpack",
              "umbrella", "handbag", "tie", "suitcase", "frisbee", "skis", "snowboard", "sports ball",
              "kite", "baseball bat", "baseball glove", "skateboard", "surfboard", "tennis racket",
              "bottle", "wine glass", "cup", "fork", "knife", "spoon", "bowl", "banana", "apple",
              "sandwich", "orange", "broccoli", "carrot", "hot dog", "pizza", "donut", "cake", "chair",
              "couch", "potted plant", "bed", "dining table", "toilet", "tv", "laptop", "mouse", "remote",
              "keyboard", "cell phone", "microwave", "oven", "toaster", "sink", "refrigerator", "book",
              "clock", "vase", "scissors", "teddy bear", "hair drier", "toothbrush"]

    # Detection parameters
    confidence_threshold = 0.3  # Minimum confidence to accept a detection
    nms_threshold = 0.4         # Non-Maximum Suppression threshold
    max_boxes_num = 30          # Max boxes per frame after filtering

    # Initialize object detection application with YOLOv8 model
    ob_det = ObjectDetectionApp(
        kmodel_path,
        labels=labels,
        model_input_size=[224, 224],
        max_boxes_num=max_boxes_num,
        confidence_threshold=confidence_threshold,
        nms_threshold=nms_threshold,
        rgb888p_size=rgb888p_size,
        display_size=rgb888p_size,
        debug_mode=0
    )

    # Configure Ai2d preprocessing (resize + letterbox pad)
    ob_det.config_preprocess()

    # Start UVC video stream with pixel format conversion enabled
    UVC.start(cvt=True)

    clock = time.clock()

    try:
        # Main loop: acquire frame, run inference, draw and display
        while True:
            clock.tick()
            img = UVC.snapshot()
            if img is not None:
                # Convert format (e.g., to RGB888)
                img = csc.convert(img)
                # Convert to Ulab.Numpy.ndarray
                img_np_hwc = img.to_numpy_ref()

                img_np_nhwc=img_np_hwc.reshape((1,img_np_hwc.shape[0],img_np_hwc.shape[1],3))

                # Run YOLOv8 inference on the current frame
                res = ob_det.run(img_np_nhwc)

                # Draw detection results on the frame
                ob_det.draw_result(img, res)

                # Show result on display
                if [img.width(), img.height()] == display_size:
                    Display.show_image(img)
                else:
                    if display_resize is None:
                        display_resize = DisplayImage(display_size)
                    display_img = display_resize.run(img.to_numpy_ref())
                    Display.show_image(display_img)

                # Explicitly release image buffer
                img.__del__()

                gc.collect()

            # Print current frame rate
            print(f"fps: {clock.fps()}")
    except KeyboardInterrupt:
        pass
    finally:
        # Clean up: stop display and media system
        try:
            UVC.stop()
            time.sleep_ms(100)
            ob_det.deinit()
            csc.destroy()
        finally:
            try:
                if display_resize is not None:
                    display_resize.deinit()
            finally:
                Display.deinit()
```

### AI+UVC Software Decoding Inference

Use a UVC camera to acquire images, and use software decoding to convert the images to RGB888 format, create tensors, input the tensors into the AI model, get the output results of the AI model, and finally draw the output results on the screen. The AI inference scenario here is YOLOv8 detection. The complete code corresponds to **This PC->CanMV->sdcard->examples->21-AI-With-Others->ai_uvc_soft_decode.py** on the development board; the example code is as follows:

```python
from libs.PipeLine import PipeLine
from libs.AIBase import AIBase
from libs.AI2D import Ai2d
from libs.Utils import *
import os,sys,ujson,gc,math, urandom
from media.display import *
from libs.DisplayConfig import init_display, DisplayImage
from media.media import *
from media.uvc import *
import nncase_runtime as nn
import ulab.numpy as np
import image
import aidemo

# Custom YOLOv8 object detection class
class ObjectDetectionApp(AIBase):
    def __init__(self, kmodel_path, labels, model_input_size, max_boxes_num, confidence_threshold=0.5, nms_threshold=0.2, rgb888p_size=[224,224], display_size=[1920,1080], debug_mode=0):
        """
        Initialize object detection system.

        Parameters:
        - kmodel_path: Path to YOLOv8 KModel.
        - labels: List of class labels.
        - model_input_size: Model input size.
        - max_boxes_num: Max detection results to keep.
        - confidence_threshold: Detection score threshold.
        - nms_threshold: Non-max suppression threshold.
        - rgb888p_size: Camera input size (aligned to 16-width).
        - display_size: Output display size.
        - debug_mode: Enable debug timing logs.
        """
        super().__init__(kmodel_path, model_input_size, rgb888p_size, debug_mode)
        self.kmodel_path = kmodel_path
        self.labels = labels
        self.model_input_size = model_input_size
        self.confidence_threshold = confidence_threshold
        self.nms_threshold = nms_threshold
        self.max_boxes_num = max_boxes_num

        # Align width to multiple of 16 for hardware compatibility
        self.rgb888p_size = [ALIGN_UP(rgb888p_size[0], 16), rgb888p_size[1]]
        self.display_size = [ALIGN_UP(display_size[0], 16), display_size[1]]
        self.debug_mode = debug_mode

        # Predefined colors for each class
        self.color_four = get_colors(len(self.labels))

        # Input scaling factors
        self.x_factor = float(self.rgb888p_size[0]) / self.model_input_size[0]
        self.y_factor = float(self.rgb888p_size[1]) / self.model_input_size[1]

        # Ai2d instance for preprocessing
        self.ai2d = Ai2d(debug_mode)
        self.ai2d.set_ai2d_dtype(nn.ai2d_format.NCHW_FMT, nn.ai2d_format.NCHW_FMT, np.uint8, np.uint8)

    def config_preprocess(self, input_image_size=None):
        """
        Configure pre-processing: padding and resizing using Ai2d.
        """
        with ScopedTiming("set preprocess config", self.debug_mode > 0):
            ai2d_input_size = input_image_size if input_image_size else self.rgb888p_size
            top, bottom, left, right, self.scale = letterbox_pad_param(self.rgb888p_size, self.model_input_size)
            self.ai2d.pad([0,0,0,0,top,bottom,left,right], 0, [128,128,128])
            self.ai2d.resize(nn.interp_method.tf_bilinear, nn.interp_mode.half_pixel)
            self.ai2d.build(
                [1, 3, ai2d_input_size[1], ai2d_input_size[0]],
                [1, 3, self.model_input_size[1], self.model_input_size[0]]
            )

    def postprocess(self, results):
        """
        Apply YOLOv8 post-processing including NMS and thresholding.
        """
        with ScopedTiming("postprocess", self.debug_mode > 0):
            new_result = results[0][0].transpose()
            det_res = aidemo.yolov8_det_postprocess(
                new_result.copy(),
                [self.rgb888p_size[1], self.rgb888p_size[0]],
                [self.model_input_size[1], self.model_input_size[0]],
                [self.display_size[1], self.display_size[0]],
                len(self.labels),
                self.confidence_threshold,
                self.nms_threshold,
                self.max_boxes_num
            )
            return det_res

    def draw_result(self, img, dets):
        """
        Draw detection results and send label info via UART.
        """
        with ScopedTiming("display_draw",self.debug_mode >0):
            if dets:
                for i in range(len(dets[0])):
                    x, y, w, h = map(lambda x: int(round(x, 0)), dets[0][i])
                    img.draw_rectangle(x,y, w, h, color=self.color_four[dets[1][i]],thickness=4)
                    img.draw_string_advanced( x , y-50,32," " + self.labels[dets[1][i]] + " " + str(round(dets[2][i],2)) , color=self.color_four[dets[1][i]])


if __name__ == "__main__":

    display_mode = "auto"
    requested_display_size = None  # Optional [width, height] override.

    display_size = init_display(display_mode, requested_display_size, to_ide=True)
    # Reuse AI2D configuration; inference and annotations stay in source coordinates.
    display_resize = None

    # Initialize media manager to manage frame buffers and UVC stream


    # Wait for USB camera to be detected
    while True:
        plugin, dev = UVC.probe()
        if plugin:
            print(f"detect USB Camera {dev}")
            break
        time.sleep_ms(100)

    # Select and configure UVC video mode: 640x480 @ 30 FPS, MJPEG format
    mode = UVC.video_mode(640, 480, UVC.FOURCC_MJPEG, 30)
    succ, mode = UVC.select_video_mode(mode)
    print(f"select mode success: {succ}, mode: {mode}")

    # Define input image from USB camera (sensor side)
    rgb888p_size = [640, 480]

    # Path to the YOLOv8n kmodel
    kmodel_path = "/sdcard/examples/kmodel/yolov8n_224.kmodel"

    # COCO class labels used for detection
    labels = ["person", "bicycle", "car", "motorcycle", "airplane", "bus", "train", "truck", "boat",
              "traffic light", "fire hydrant", "stop sign", "parking meter", "bench", "bird", "cat",
              "dog", "horse", "sheep", "cow", "elephant", "bear", "zebra", "giraffe", "backpack",
              "umbrella", "handbag", "tie", "suitcase", "frisbee", "skis", "snowboard", "sports ball",
              "kite", "baseball bat", "baseball glove", "skateboard", "surfboard", "tennis racket",
              "bottle", "wine glass", "cup", "fork", "knife", "spoon", "bowl", "banana", "apple",
              "sandwich", "orange", "broccoli", "carrot", "hot dog", "pizza", "donut", "cake", "chair",
              "couch", "potted plant", "bed", "dining table", "toilet", "tv", "laptop", "mouse", "remote",
              "keyboard", "cell phone", "microwave", "oven", "toaster", "sink", "refrigerator", "book",
              "clock", "vase", "scissors", "teddy bear", "hair drier", "toothbrush"]

    # Detection parameters
    confidence_threshold = 0.3  # Minimum confidence to accept a detection
    nms_threshold = 0.4         # Non-Maximum Suppression threshold
    max_boxes_num = 30          # Max boxes per frame after filtering

    # Initialize object detection application with YOLOv8 model
    ob_det = ObjectDetectionApp(
        kmodel_path,
        labels=labels,
        model_input_size=[224, 224],
        max_boxes_num=max_boxes_num,
        confidence_threshold=confidence_threshold,
        nms_threshold=nms_threshold,
        rgb888p_size=rgb888p_size,
        display_size=rgb888p_size,
        debug_mode=0
    )

    # Configure Ai2d preprocessing (resize + letterbox pad)
    ob_det.config_preprocess()

    # Start UVC video stream with pixel format conversion enabled
    UVC.start(cvt=False)

    clock = time.clock()

    try:
        # Main loop: acquire frame, run inference, draw and display
        while True:
            clock.tick()
            img = UVC.snapshot()
            if img is not None:
                # Convert format (e.g., to RGB888)
                img = img.to_rgb888()
                # Convert to Ulab.Numpy.ndarray
                img_np_hwc = img.to_numpy_ref()
                # HWC->CHW
                img_np_chw = hwc2chw(img_np_hwc)

                # Run YOLOv8 inference on the current frame
                res = ob_det.run(img_np_chw)

                # Draw detection results on the frame
                ob_det.draw_result(img, res)

                # Show result on display
                if [img.width(), img.height()] == display_size:
                    Display.show_image(img)
                else:
                    if display_resize is None:
                        display_resize = DisplayImage(display_size)
                    display_img = display_resize.run(img.to_numpy_ref())
                    Display.show_image(display_img)

                # Explicitly release image buffer
                img.__del__()

                gc.collect()

            # Print current frame rate
            print(f"fps: {clock.fps()}")
    except KeyboardInterrupt:
        pass
    finally:
        # Clean up: stop display and media system
        try:
            UVC.stop()
            time.sleep_ms(100)
            ob_det.deinit()
        finally:
            try:
                if display_resize is not None:
                    display_resize.deinit()
            finally:
                Display.deinit()
```

### AI+LVGL Graphical Interface

Overlay an LVGL graphical interface on top of AI inference, and use a touchscreen to start and stop inference tasks. In the examples, YOLOv8 object detection and face detection each run in a separate thread. The results are drawn onto two separate OSD layers, while the LVGL interface is drawn onto another layer, so they do not interfere with each other.

Key points:

- **Multiple OSD layers**: Request multiple OSD layers through `init_display(..., osd_num=2)` to draw AI results and the LVGL interface separately, avoiding mutual overwriting.
- **LVGL display driver integration**: Implement `disp_drv_flush_cb` to flush the buffer rendered by LVGL to the Display.
- **Touch input**: Register a POINTER-type input device through `lv.indev_create()`, read `TOUCH` data in the callback, and convert it into LVGL coordinates.
- **Threads and resource release**: Assign one thread to each detection task. Note that the KPU is a mutually exclusive resource, so access must be serialized during multi-threaded inference. Upon exit, release resources in the order "stop threads → deinitialize models with `deinit()` → deinitialize LVGL → deinitialize media".

```python
from libs.DisplayConfig import init_display
import lvgl as lv
import _thread

def media_init():
    # 申请 2 个 OSD 图层：一个给 AI 结果，一个给 LVGL 界面
    display_size = init_display(display_mode, requested_display_size, to_ide=True, osd_num=2)
    ...

def disp_drv_flush_cb(disp_drv, area, color):
    # 把 LVGL 渲染结果刷到 Display 的 OSD 图层
    ...

def lvgl_init():
    lv.init()
    disp_drv = lv.disp_create(DISPLAY_WIDTH, DISPLAY_HEIGHT)
    disp_drv.set_flush_cb(disp_drv_flush_cb)
    ...

# 两个检测任务各起一个线程
_thread.start_new_thread(face_det_thread, ())
_thread.start_new_thread(yolov8_det_thread, ())
```

For the complete code, see **This PC->CanMV->sdcard->examples->21-AI-With-Others->ai_lvgl.py** on the development board.

### AI+Save MP4

During real-time object detection, when a specified object (`apple` in the example) is detected, the video is automatically encoded and saved as a standard MP4 file, suitable for scenarios such as event snapshots and alarm recordings.

Key points:

- **Dual-channel image output**: One channel provides RGB888P for AI inference, while the other provides YUV for the hardware encoder, with no interference between them.
- **Hardware encoding**: Uses `media.vencoder` for H.264/H.265 hardware encoding. The example defaults to `K_PT_H265` with a bitrate of 512 kbps.
- **MP4 encapsulation**: Uses `mpp.mp4_format` to create the muxer and video track, and writes the encoded bitstream into a standard MP4 file.
- **Recording starts from an I-frame**: The first packet output by the encoder must be an IDR frame; otherwise, the recorded file cannot be played normally. The example uses `save_idr` to cache SPS/PPS and IDR frames, ensuring that each file starts with a keyframe.

```python
from media.vencoder import *
from mpp.mp4_format import *

def draw_result(self, osd_img, dets):
    has_apple = False
    for i in range(len(dets[0])):
        if self.labels[dets[1][i]] == "apple":
            has_apple = True
        ...
    return has_apple

# 主循环中：检测到目标才开始录制
has_apple = ob_det.draw_result(osd_img, res)
if has_apple:
    file_name = "/data/has_apple_" + str(mp4_id) + ".mp4"
    mp4_handle = mp4_muxer_init(file_name, fmp4_flag)
    mp4_muxer_create_video_track(mp4_handle, mp4_size[0], mp4_size[1], venc_payload_type)
    ...
```

For the complete code, see **This PC->CanMV->sdcard->examples->21-AI-With-Others->ai_save_mp4.py** on the development board.

```{admonition} Message
The recording files are saved in the `/data` directory. Note that this partition has limited capacity, so you must clear it yourself before long-term recording or switch to an SD card path.
```

### AI+MP4 File Inference

The preceding examples all perform inference on real-time camera feeds. This example demonstrates inference on a **local MP4 file**: it demuxes the MP4 to extract the video bitstream, obtains image frames through hardware decoding, and then feeds them into an AI model. It is suitable for batch analysis of offline videos. The example uses the YuNet face detection model.

Key points:

- **Demuxing + decoding**: `mpp.mp4_format` is used to demux the MP4, and `media.vdecoder` performs H.264/H.265 hardware decoding.
- **Format Conversion**: The decoding output is YUV, converted to RGB888 by `CSC` hardware for `nonai2d` modules.
- **Show Fitness**: Video resolution is not usually consistent with screen resolution. Use `libs.DisplayConfig` It's... `DisplayImage` Zoom the image to actual display resolution, as detailed [DisplayConfig Module API Manual](./api/aidemo/display_config_module_api_manual.md)。

```python
from mpp.mp4_format import *
import media.vdecoder as vdecoder
from nonai2d import CSC
from libs.DisplayConfig import get_display_type, init_display, DisplayImage

# display_type 为 None 时按开发板型号自动选择屏驱动
display_type = None
requested_display_size = None
```

For the complete code, see **This PC->CanMV->sdcard->examples->21-AI-With-Others->face_detect_yunet_from_mp4.py** on the development board.

## FAQ

### How to find the problem during development?

📝 First, take different approaches based on different stages and errors:

- If an error occurs during model conversion, there may be an issue with the conversion code. You need to read the usage of nncase and adjust the conversion code;
- If the model conversion succeeds but the performance is not as expected, consider adjusting the threshold, changing the quantization method for model conversion, or adjusting training parameters during training;
- If the model conversion succeeds but the frame rate is low, consider switching to a lighter model or reducing the model input resolution;
- If a deployment error occurs, please check the line number where the deployment code reports an error, refer to the API documentation to find the cause of the error, and adjust the code;

### Which operators does nncase support?

📝 The ONNX operators and TFLite operators supported by nncase can be found at the following links: [ONNX operator support](https://github.com/kendryte/nncase/blob/master/docs/onnx_ops.md) and [TFLite operator support](https://github.com/kendryte/nncase/blob/master/docs/tflite_ops.md)

### Error "ImportError: DLL load failed while importing _nncase" when converting the model

📝 Please refer to the solution at the following link: [ImportError: DLL load failed while importing _nncase](https://github.com/kendryte/nncase/issues/451)

### Error "RuntimeError: Failed to initialize hostfxr" when converting the model

Please install dotnet-sdk-7.0, and no more dotnet-sdk in the Anaconda virtual environment.

Linux:

```shell
sudo apt-get update
sudo apt-get install dotnet-sdk-7.0
If you still have problems after installation, maybe you install dotnet in a virtual enviroment, set the environment variables. dotnet error
export DOTNET_ROOT=/usr/share/dotnet
```

Windows: Please refer to the Microsoft official website.

### What is the difference between the online training platform and AICube?

📝 The online training platform uses cloud computing power, which requires queuing when resources are tight. At the same time, parameter configuration is relatively simple, with one-click training and low flexibility; AICube uses local private computing power, with more complex environment and parameter configuration but high flexibility. The purpose of both is to obtain the kmodel and configuration files, which can be deployed using the `CanMV/sdcard/examples/19-CloudPlatScripts` script in the firmware.

<a id="faq-script-autostart"></a>

### How to set the debugged script as auto-start?

⁇ Save scripts to be named after `main.py` in the `/sdcard` directory. Or using CanMV IDE `& Tools`- `Save open script to CanMV board (as main.py)` saved, reactivated.

### Which tasks are supported in the YOLO library?

📝 YOLOv5 supports three types of tasks: classification, detection, and segmentation; YOLOv8, YOLO11, and YOLO26 support five types of tasks: classification, detection, segmentation, rotated object detection, and keypoint detection. For support details, see the [YOLO Module API Manual](./api/aidemo/yolo_module_api_manual.md).

In addition, the YOLO26 model directly outputs results with semantic information, and the constructor **no longer includes** the `nms_thresh` parameter.

### What is the difference between UVC hardware and software decoding?

📝 Hardware decoding uses CSC to implement format conversion, converting UVC image data into an RGB888 Image instance; software decoding uses the `to_rgb888` interface of the Image instance to convert image data into an RGB888 Image instance. Hardware decoding is faster than software decoding and has a higher frame rate.

### How to get support?

📝 If you encounter problems during development, you can go to the Canaan Developer Community Q&A Forum to post a question. Forum address: [Canaan Q&A Forum](https://www.kendryte.com/answer/).

## Appendix

### API

For K230 MicroPython API documentation, see the link: [API Documentation](./api/index.md)

### KTS

`K230_training_scripts（KTS）` is an end-to-end training process implementation. However, the code for this project is developed based on a dual-system C++ implementation. You can use this tool to obtain kmodel, but this tool does not include MicroPython deployment code, and you will need to write it yourself. Project address: [K230_training_scripts](https://github.com/kendryte/K230_training_scripts).
