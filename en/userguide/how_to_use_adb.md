# ADB User Guide

## ADB Function Description

K230 supports Android Debug Bridge (ADB) functionality, providing capabilities for device debugging and file transfer. Through ADB, developers can interact with the K230 device on the PC side, including executing shell commands and transferring files. The ADB feature is particularly suitable for:

- Remote debugging and log viewing
- Application deployment and testing
- File upload and download

## ADB Configuration Instructions

### Board-side Function Configuration

```bash
make rtsmart-menuconfig

# 找到对应的配置项
Components Configuration > Enable CherryUSB > Enable CherryUSB Device

# 选择打开功能
选择 CDC + ADB 或者 ADB
```

![ENABL ADB](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/a4f124f2eb4b.png)

### Host Environment Configuration

#### Windows Environment

1. Download Android SDK Platform Tools:
   - Visit the Android Developer official website
   - Download the platform-tools archive for the corresponding platform

1. Extract and configure environment variables:

```shell
   # Add the platform-tools directory to the system PATH environment variable
   C:\path\to\platform-tools
```

1. Verify the installation:

```console
   adb version
```

#### Linux Environment

```bash
# Ubuntu/Debian系统
sudo apt update
sudo apt install android-tools-adb

# 或者下载platform-tools
wget https://dl.google.com/android/repository/platform-tools-latest-linux.zip
unzip platform-tools-latest-linux.zip
export PATH=$PATH:$(pwd)/platform-tools
```

## ADB Command Description

### Device Connection Verification

After connecting the device, execute the following command on the PC to verify the connection:

```console
# View the list of connected devices
adb devices

# Expected output:
# List of devices attached
# 001000000    device
```

### ADB Shell

#### Entering the Interactive Shell

```console
adb shell
```

#### Executing a Single Command in the Shell

##### Basic Syntax

```console
adb shell <command>
```

##### Usage Examples

```console
# View memory usage (free -h, list_heap, and list_page are also available)
adb shell free -h
```

### ADB File Transfer

#### adb push - Upload file to device

##### Basic Syntax

```console
adb push <local_file_path> <remote_file_path>
```

##### Usage Examples

```console
# Upload a single file
adb push C:\Users\user\test.txt /tmp/test.txt

# Upload a file and rename it
adb push ./local_config.json /tmp/config.json

# Upload to a specific directory
adb push ./app.bin /tmp
```

#### adb pull - Download file to PC

##### Basic Syntax

```console
adb pull <remote_file_path> [local_file_path]
```

##### Usage Examples

```console
# Download a single file
adb pull /tmp/syslog ./logs/

# Download and rename
adb pull /tmp/debug.log ./debug_backup.log

# Download to the current directory
adb pull /home/user/config.json ./
```

## Precautions

1. The file transfer function only supports a single file and does not support transferring directories.
1. If adb suddenly disconnects during use, it may be because the USB cable was moved; try wiggling and firmly reinserting the USB cable.
1. `adb shell` depends on the kernel enabling `RT_USING_MSH` (the `exit` command for exiting the session is controlled by `MSH_CMD_EXIT`, enabled by default). If custom firmware disables `RT_USING_MSH=n`, `adb push` / `adb pull` file synchronization still works normally, while `adb shell` requests are actively rejected by the device and will not cause the ADB channel to hang.
