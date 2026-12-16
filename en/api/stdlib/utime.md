# Time and Timing (time/utime) API Reference

## Overview

This module implements a subset of the functionality of the CPython module, as described below. For more details, refer to the original CPython documentation: [time](https://docs.python.org/3.5/library/time.html#module-time).

The `utime` module provides functionality for obtaining the current time and date, measuring time intervals, and delaying operations.

**Epoch time**: The Unix system port uses 1970-01-01 00:00:00 UTC as the standard epoch time for POSIX systems.

**Maintaining the actual calendar date/time**: This requires the use of a real-time clock (RTC). On systems running the underlying operating system (including some real-time operating systems, RTOSes), the RTC may be enabled by default. Setting and maintaining the actual calendar time is the responsibility of the operating system or RTOS and is performed outside MicroPython. MicroPython only queries the date and time through the operating system API.

## API Reference

### ntp_sync

**Description**

When the system is connected to the network, calling this function synchronizes the current time from the Internet. The function returns `True` or `False`, indicating whether synchronization succeeded. Some development boards do not support the RTC module, so this function always returns `False` on those boards.

**Syntax**

```python
utime.ntp_sync()
```

### localtime

**Description**

Converts the time since the epoch, in seconds, into an 8-tuple containing the following information: (year, month, day, hour, minute, second, weekday, yearday). If no number of seconds is provided, the current time from the RTC is returned.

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

### gmtime

`utime.gmtime` uses the same implementation as `utime.localtime`. When passed epoch seconds, `utime.gmtime(secs)` converts them into an 8-tuple without applying a time-zone correction. When called without arguments, `utime.gmtime()` reads the local time from the system, which is not necessarily UTC.

### time_ns

`utime.time_ns()` returns a nanosecond count (integer) derived from a hardware counter, not a timestamp from the Unix epoch. To obtain the current epoch seconds, use `utime.time()`. To measure time intervals, use `ticks_ms()` or `ticks_us()` together with `ticks_diff()`.

### sleep

**Description**

Delays execution for the specified number of seconds. Some development boards support passing the number of seconds as a floating-point value to achieve sub-second delays. However, for compatibility, it is recommended to use the `sleep_ms()` and `sleep_us()` functions for millisecond and microsecond delays.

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

Returns an incrementing millisecond counter with an arbitrary internal system time as its reference point. The counter wraps around after reaching a certain value.

**Syntax**

```python
utime.ticks_ms()
```

### ticks_us

**Description**

Similar to `ticks_ms()`, but returns a microsecond count.

**Syntax**

```python
utime.ticks_us()
```

### ticks_cpu

**Description**

Provides the highest-resolution counter, which is usually related to the CPU clock and is used for high-precision benchmarking or compact real-time loops.

**Syntax**

```python
utime.ticks_cpu()
```

### ticks_add

**Description**

Calculates a new ticks value based on a specified time increment (`delta`, which may be positive or negative). This is used to set task deadlines, among other purposes.

**Syntax**

```python
utime.ticks_add(ticks, delta)
```

### ticks_diff

**Description**

Calculates the difference between two `ticks` values and handles counter wraparound.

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

Records the current time (in milliseconds) for use in FPS calculations.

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

Calculates the average time spent per frame.

**Syntax**

```python
clock.avg()
```
