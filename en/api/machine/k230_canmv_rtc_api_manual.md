# Real-Time Clock (machine.RTC) API Reference

## Overview

The current CanMV K230 provides an RTC (Real-Time Clock) module, which users can use to set and get the current system time.

## API Reference

The RTC class is located under the `machine` module.

### Example

```python
from machine import RTC

# 实例化 RTC
rtc = RTC()
# 获取当前时间
print(rtc.datetime())
# 设置当前时间
rtc.init((2024, 2, 28, 2, 23, 59, 0, 0))
```

### Constructor

**Syntax**

```python
rtc = RTC()
```

**Parameters**

None.

### init

**Syntax**

```python
rtc.init(year, month, day, hour, minute, second, microsecond, tzinfo)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `year` | Year |
| `month` | Month |
| `day` | Day |
| `hour` | Hours |
| `minute` | min |
| `second` | Second |
| `microsecond` | microseconds, ignore this parameter |
| `tzinfo` | Time zone, range of values [-12 ~ 12] |

**Return Value**

None.

### datetime

**Syntax**

```python
print(rtc.datetime())
```

**Parameters**

None

**Return Value**

Returns the current date and time information, including:

- `year`: Year
- `mon`: Month
- `day`: Day
- `wday`: Day of the week
- `hour`: Hour
- `min`: Minute
- `sec`: Second
- `microsec`: Microsecond
