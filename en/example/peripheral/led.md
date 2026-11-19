# NeoPixel LED Strip Control Example

## 1. Introduction: What is NeoPixel?

NeoPixel is the commercial name for RGB LEDs based on the **WS2812** single-wire bus. Its features include:

* Each LED has an integrated control chip, single-wire control
* Supports RGB color settings
* Multiple LEDs can be cascaded, supporting individual control

The K230 provides native support for NeoPixel, suitable for creative lighting effects, status indicators, visual demonstrations, and other projects.

## 2. Hardware Connection Instructions

| Item | Content |
| --- | --- |
| Control Pin | GPIO42 (used in example) |
| LED Power Supply | External power supply recommended (5V) |
| GND Grounding | Common ground with K230 board GND |
| LED Count Limit | Subject to actual test |

> ⚠️ Note: Each WS2812 LED can draw up to 60mA at full brightness; external power is required for multiple LEDs.

## 3. Example Code: Quick Start

```python
import time
from machine import Pin
import neopixel

# === 参数配置 ===
NEOPIXEL_PIN = 42     # 控制 WS2812 的 GPIO 引脚
NUM_PIXELS   = 10     # 灯珠个数

# === 初始化 NeoPixel ===
np = neopixel.NeoPixel(Pin(NEOPIXEL_PIN), NUM_PIXELS)

# === 函数：统一颜色设置 ===
def test_colors():
    print("[TEST] 全灯统一设置颜色")
    colors = [(255, 0, 0), (0, 255, 0), (0, 0, 255), (255, 255, 0)]  # 红绿蓝黄
    for color in colors:
        np.fill(color)
        np.write()
        print(f" → 颜色: {color}")
        time.sleep(0.5)

# === 函数：逐个点亮测试 ===
def test_pixels():
    print("[TEST] 依次点亮每个灯珠")
    for i in range(NUM_PIXELS):
        np.fill((0, 0, 0))
        np[i] = (0, 255, 128)
        np.write()
        print(f" → 灯珠 {i} 点亮")
        time.sleep(0.2)

# === 函数：关闭全部灯珠 ===
def clear():
    np.fill((0, 0, 0))
    np.write()
    print("[TEST] 全部灯珠熄灭")

# === 主测试流程 ===
def run_test():
    test_colors()
    test_pixels()
    clear()
    print("[完成] NeoPixel 测试结束")

run_test()
```

## 4. Code Structure Explanation

### Initialize the LED strip object

```python
np = neopixel.NeoPixel(Pin(42), 10)
```

* The first parameter is the GPIO control pin (e.g., 42)
* The second parameter is the number of LEDs (e.g., 10)

By default, the RGB format is used. You can set colors with `np[i] = (r, g, b)`.

### Set a uniform color

```python
np.fill((255, 0, 0))  # All red
np.write()            # Write updates
```

You can use `fill()` to set the color of all LEDs at once, then send it to the LEDs with `write()`.

### Light it up one by one

```python
for i in range(NUM_PIXELS):
    np.fill((0, 0, 0))   # Clear
    np[i] = (0, 255, 128)
    np.write()
```

Lighting up individual LEDs is used for **LED number identification**, **installation direction debugging**, etc.

### Turn off the LEDs

```python
np.fill((0, 0, 0))
np.write()
```

Setting the color to black `(0, 0, 0)` will turn off all the LEDs.

## V. Common Application Scenarios

| Scenario | Example Description |
| --- | --- |
| Status indicator light | Different colors represent different states |
| Rainbow light strip | Different LEDs display different colors |
| Interactive lighting effects | Touch or sensor triggers dynamic changes |
| Programming teaching demo | Used for Python hardware control teaching practice |

## VI. Usage Suggestions and Precautions

| Item | Suggestion Description |
| --- | --- |
| Number of LEDs | Recommended not to exceed 16, too many may affect system timing |
| Power supply | Multiple LEDs require external 5V power supply (pay attention to current) |
| Performance | Disable interrupts during data transmission, frequent refreshing is not recommended |
| Stability | All GND must share a common ground, otherwise communication may fail |

## VII. Reference Materials and Advanced Extensions

* 📘 [MicroPython Official NeoPixel Module Documentation](https://docs.micropython.org/en/latest/library/neopixel.html)
