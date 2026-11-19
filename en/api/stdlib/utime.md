# Time and Timing (time/utime) API Reference

## Overview

This module implements a subset of the functionality of the CPython module, as described below. For more information, refer to the original CPython documentation: [time](https://docs.python.org/3.5/library/time.html#module-time).

The `utime` module provides functions for obtaining the current time and date, measuring time intervals, and performing delayed operations.

**Epoch time**: The Unix system port version uses 1970-01-01 00:00:00 UTC as the standard epoch time for POSIX systems.

**Maintaining the actual calendar date/time**: This requires the use of a real-time clock (RTC). On systems running underlying operating systems (including some real-time operating systems, RTOSes), the RTC may be enabled by default. Setting and maintaining the actual calendar time is handled by the operating system or RTOS outside of MicroPython. MicroPython only queries the date and time through the operating system's API.

## API Reference

### ntp_sync

**Description**

When the system is connected to the internet, calling this function can synchronize the current time from the internet. The function returns `True` or `False`, indicating whether synchronization was successful. Some development boards do not support the RTC module, so this function always returns `False` on those boards.

**Syntax**

```python
utime.ntp_sync()
```

### localtime

**Description**

Converts a time in seconds since the epoch into an 8-tuple containing the following information: (year, month, day, hour, minute, second, weekday, yearday). If no number of seconds is provided, the current time from the RTC is returned.

- The year includes the century (e.g., 2014)
- The month ranges from 1-12
- The day (mday) ranges from 1-31
- The hour ranges from 0-23
- The minute ranges from 0-59
- The second ranges from 0-59
- The weekday ranges from 0 (Monday) to 6 (Sunday)
- The yearday ranges from 1-366

**Syntax**

```python
utime.localtime([secs])
```

### mktime

**Description**

This function is the inverse of `localtime()`. It accepts an 8-tuple representing local time and returns the number of seconds since 1970-01-01 00:00:00.

**Syntax**

```python
utime.mktime(tuple)
```

### sleep

**Description**

Delays execution for the specified number of seconds. Some development boards support passing a floating-point number of seconds to achieve sub-second delays. However, for compatibility, the `sleep_ms()` and `sleep_us()` functions are recommended for millisecond and microsecond delays.

**Syntax**

```python
utime.sleep(seconds)
```

### sleep_ms

**Description**

Delays execution for the specified number of milliseconds.

**Syntax**

```python
utime.sleep_ms(ms)
```

### sleep_us

**Description**

Delays execution for the specified number of microseconds.

**Syntax**

```python
utime.sleep_us(us)
```

### ticks_ms

**Description**

Returns an incrementing millisecond counter with an arbitrary internal system time reference point. The counter wraps around after reaching a certain value.

**Syntax**

```python
utime.ticks_ms()
```

### ticks_us

**Description**

Similar to `ticks_ms()`, but returns a microsecond counter.

**Syntax**

```python
utime.ticks_us()
```

### ticks_cpu

**Description**

Provides a counter with the highest resolution, typically associated with the CPU clock, for high-precision benchmarking or compact real-time loops.

**Syntax**

```python
utime.ticks_cpu()
```

### ticks_add

**Description**

Calculates a new ticks value based on a specified time increment (`delta`, which may be positive or negative), for use in setting task deadlines, etc.

**Syntax**

```python
utime.ticks_add(ticks, delta)
```

### ticks_diff

**Description**

Calculates the difference between two `ticks` values, with support for counter wraparound.

**Syntax**

```python
utime.ticks_diff(ticks1, ticks2)
```

### time

**Description**

Returns the number of seconds since the epoch, provided that the RTC has been set. If the RTC has not been set, it returns the number of seconds since the system was powered on or reset.

**Syntax**

```python
utime.time()
```

### ticks

**Description**

Equivalent to `utime.ticks_ms()`.

**Syntax**

```python
utime.ticks()
```

### clock

**Description**

Returns a `clock` object for time measurement and FPS calculation.

**Syntax**

```python
utime.clock()
```

### clock Class

#### Constructor

**Syntax**

```python
utime.clock()
```

#### Methods

##### tick

**Description**

Records the current time (in milliseconds), which can be used for FPS calculation.

**Syntax**

```python
clock.tick()
```

##### fps

**Description**

Calculates the frame rate (FPS) based on the time interval since the previous `clock.tick()` call.

**Syntax**

```python
clock.fps()
```

**Example**

```python
import utime
clock = utime.clock()
while True:
    clock.tick()
    utime.sleep(0.1)
    print("fps = ", clock.fps())
```

##### reset

**Description**

Resets all timing markers.

**Syntax**

```python
clock.reset()
```

##### avg

**Description**

Calculates the average time consumed per frame.

**Syntax**

```python
clock.avg()
```
