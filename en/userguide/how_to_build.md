# Custom Firmware Compilation Guide

```{note}
This chapter introduces how to develop on K230 CanMV. If you do not have custom requirements, you may skip this chapter.
```

## Overview

K230 CanMV is a Micropython + OpenMV application platform developed based on the K230 SDK, allowing users to call hardware resources through the Python language. This document provides two build methods:

- **Build with Docker** (recommended): No need to install any build dependencies, completes the build with a single command
- **Build directly on host**: Manually set up the environment on Ubuntu 20.04

## Build with Docker (recommended)

Use the preconfigured [k230-builder](https://github.com/huangzhenming/k230-builder) image, which includes the full toolchain, repo, genimage, and all build dependencies. The only prerequisite is to install Docker.

### Prerequisites

- **Install Docker**

  ```bash
  # Ubuntu/Debian
  sudo apt install docker.io
  sudo usermod -aG docker $USER && newgrp docker
  ```

  For other systems, refer to the [Docker official documentation](https://docs.docker.com/engine/install/).

- **Configure Gitee SSH key** (required for code download)
  Register an account on [Gitee](https://gitee.com) and [add an SSH public key](https://gitee.com/profile/sshkeys).

- **Configure Git user information**

  ```bash
  git config --global user.email "you@example.com"
  git config --global user.name "Your Name"
  ```

### Install the k230 command

```bash
curl -fsSL https://www.kendryte.com/misc/install.sh | bash
source ~/.bashrc
```

After installation, run `k230 pull` to pull the Docker image (the first time depends on the network, about 1GB+).

### Quick Start

```bash
# 1) 创建工作目录
mkdir -p ~/canmv_k230 && cd ~/canmv_k230

# 2) 拉取 docker 镜像
k230 pull

# 3) 下载工具链（仅需首次执行一次）
k230 download-toolchains TC1 TC3

# 4) 下载代码（容器内置 repo，自动挂载宿主 SSH 密钥）
# 从 Gitee 下载（推荐国内用户，需 SSH 密钥）
k230 repo init -u git@gitee.com:canmv-k230/manifest.git --repo-url=git@gitee.com:canmv-k230/git-repo.git

# 从 GitHub 下载（国际用户）
# k230 repo init -u https://github.com/canmv-k230/manifest --repo-url=https://github.com/canmv-k230/git-repo.git --repo-branch stable

k230 repo sync -j$(nproc)

# 5) 选择板级配置并编译
k230 make list-def                      # 查看所有板级配置
k230 make k230_canmv_01studio_defconfig # 选择目标板子
k230 make

# 6) 查看输出镜像
ls -lh output/k230_canmv_01studio_defconfig/images/
```

### Common Commands

```bash
k230 list-toolchains                  # List available toolchains
k230 make                             # Build (incremental)
k230 make list-def                    # List all board defconfigs
k230 make menuconfig                  # Top-level SDK interactive configuration
k230 make rtsmart-menuconfig          # RT-Smart kernel, driver, and built-in MSH command configuration
k230 bash                             # Enter container shell
k230 repo sync -j$(nproc)             # Sync source code
k230 pull                             # Update k230-builder image
```

> Note: Built-in RT-Smart MSH commands are selected via Kconfig (`RT-Thread Components → MSH: command shell → Built-in MSH commands` and `K230 MSH commands` in `make rtsmart-menuconfig`). Core memory and system commands such as `free` (including `free -h`), `list_heap`, and `list_page` are enabled by default, while lab and hardware debug commands (such as `rd`/`wr`, `rtl`, `ota_confirm`/`ota_rollback`, `k230_*_dump`, and `mkfs`) default to disabled and can be enabled as needed. If an incremental build from an older tree reports a stale `rtconfig.h`/`.config`, run `make rtsmart-clean` and rebuild.

### Git and SSH

`k230` automatically mounts the host `~/.ssh` and `~/.gitconfig` into the container, so `repo init` / `git clone` can be used directly without additional configuration.

### Host Network Restricted

If ghcr.io is unreachable (common in China), `k230` automatically switches to the `registry.kendryte.com` mirror source. Specify the version manually:

```bash
K230_BUILDER_TAG=dev k230 make
```

---

## Direct Local Compilation

> It is recommended to use Docker for compilation. Only when Docker cannot be used, refer to the following manual setup process.

### System Requirements

- **Operating System**: Ubuntu 20.04 LTS (x86_64)
- **Memory**: ≥ 2GB
- **Disk**: ≥ 10GB

### Configure APT Sources (Optional, recommended for users in China)

```bash
sudo cp /etc/apt/sources.list /etc/apt/sources_bak.list
sudo sed -i "s/archive.ubuntu.com/mirrors.tuna.tsinghua.edu.cn/g" /etc/apt/sources.list
sudo sed -i "s/security.ubuntu.com/mirrors.tuna.tsinghua.edu.cn/g" /etc/apt/sources.list
sudo apt update
```

### Install System Dependencies

```bash
sudo dpkg --add-architecture i386
sudo apt update
sudo apt install -y --no-install-recommends \
    sudo vim wget curl git git-lfs openssh-client net-tools sed tzdata expect \
    mtd-utils inetutils-ping locales \
    make cmake binutils build-essential gcc g++ bash patch perl tar cpio unzip \
    rsync file bc dosfstools mtools bison flex autoconf automake \
    python3 python3-pip python3-dev python-is-python3 \
    lib32z1 scons libncurses5-dev fakeroot pigz tree doxygen gawk pkg-config \
    libyaml-dev libconfuse-dev libssl-dev libc6-dev-i386 libncurses5:i386
sudo apt clean
```

### Configure Python Environment

```bash
pip3 config set global.index-url https://pypi.tuna.tsinghua.edu.cn/simple
pip3 install -U pyyaml pycryptodome gmssl jsonschema jinja2
```

### Install repo Tool

```bash
mkdir -p ~/.bin
curl https://storage.googleapis.com/git-repo-downloads/repo > ~/.bin/repo
chmod a+rx ~/.bin/repo
echo 'export PATH="$HOME/.bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### Download Code and Compile

```bash
mkdir -p ~/canmv_k230 && cd ~/canmv_k230

# 从 Gitee 下载（推荐国内用户，需 SSH 密钥）
repo init -u git@gitee.com:canmv-k230/manifest.git \
  --repo-url=git@gitee.com:canmv-k230/git-repo.git

# 从 GitHub 下载（国际用户）
# repo init -u https://github.com/canmv-k230/manifest \
#   --repo-url=https://github.com/canmv-k230/git-repo.git --repo-branch stable

repo sync -j $(nproc)

# 下载工具链（首次一次）
make dl_toolchain

# 选择板级配置并编译
make k230_canmv_01studio_defconfig
time make
```

---

## Build Output

After the build completes, the image files will be generated in the `output/<defconfig>/images/` directory.

Common files:

- `*.img`: SD card flashing or command-line flashing
- `*.kdimg`: K230BurningTool USB flashing or OTA upgrade

---

## Directory Structure

```text
canmv_k230/
├── boards/          # 板级支持包（BSP）
├── configs/         # defconfig 配置入口
├── output/          # 编译输出（按 defconfig 分目录）
├── src/
│   ├── applications # 用户自定义应用
│   ├── canmv/       # CanMV 组件
│   ├── opensbi/     # OpenSBI（二级引导）
│   ├── rtsmart/     # RT-Smart 内核、驱动、MPP
│   └── uboot/       # U-Boot
└── tools/           # 构建脚本、kconfig 等
```

### Key Directories

| Directory | Description |
| --- | --- |
| `output/<defconfig>/images/` | Final flashable image |
| `configs/` | Default configuration templates (run `make list-def` to view all) |
| `src/canmv/` | CanMV component source code |
| `src/applications/` | User-defined application entry |

---

## Troubleshooting

### `k230` command not found

Run `source ~/.bashrc` or re-login to the terminal. Verify that `~/.local/bin` is in `$PATH`.

### `repo sync` fails

1. Check your network connection; users in China should use the Gitee repository
2. Retry: `k230 repo sync -j4 --fail-fast`
3. Verify that the Gitee SSH key is configured and the corresponding private key exists under `~/.ssh`

### Toolchain download fails

The toolchain is stored in the Docker volume `k230_toolchains`. The first download is large; when the network is unstable, you can download in batches:

```bash
k230 download-toolchains TC1     # 先下 TC1
k230 download-toolchains TC3     # 再下 TC3
```
