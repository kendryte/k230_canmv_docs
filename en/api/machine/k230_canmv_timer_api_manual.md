# Timer (machine.Timer) API Reference

## Overview

`machine.Timer` provides 6 hardware timers and 1 software timer:

- `Timer(0)` through `Timer(5)` use K230 hardware timers and occupy the corresponding hardware resources.
- `Timer(-1)` uses the system software timer and does not occupy a hardware timer resource.

The timer source and the execution context of the Python callback are controlled by different parameters. `index` determines whether a hardware timer or software timer is used; `hard` determines whether the callback is executed directly in the timer interrupt context or deferred to a normal Python context.

The unit of `period` is milliseconds, with a minimum of 5 ms.

## Usage Example

The following example uses `hard=False`, so the callback can safely execute `print()`. The periodic callback uses a counter to determine whether it has executed 3 times, rather than immediately calling `deinit()` after exactly 3 seconds.

```python
from machine import Timer
import time

ticks = 0


def on_one_shot(timer):
    print("one-shot")


def on_periodic(timer):
    global ticks
    ticks += 1
    print("periodic", ticks)


# -1 represents the software timer
tim = Timer(-1)

# Execute once after 100 ms
tim.init(period=100, mode=Timer.ONE_SHOT, callback=on_one_shot, hard=False)
time.sleep_ms(150)

# Execute once per second and wait for 3 callbacks to complete
tim.init(freq=1, mode=Timer.PERIODIC, callback=on_periodic, hard=False)
while ticks < 3:
    time.sleep_ms(10)

tim.deinit()
```

## API Reference

### Constructor

**Description**

Creates a timer object. Parameters other than `index` can also be set in [`init`](#init).

**Syntax**

```python
timer = Timer(index, mode=Timer.PERIODIC, freq=-1, period=-1, callback=None, *, hard=True)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `index` | Timer number. `-1` is the software timer; `0` through `5` are hardware timers |
| `mode` | Operating mode: `Timer.ONE_SHOT` is one-shot mode, and `Timer.PERIODIC` is periodic mode. The default value is `Timer.PERIODIC` |
| `freq` | Timer frequency, a positive integer in Hz. When this parameter is set, it takes precedence over `period`; the actual period is calculated as `1000 // freq` milliseconds |
| `period` | Timer duration, a positive integer in milliseconds. Used when `freq` is not set, and must be no less than 5 ms |
| `callback` | Timeout callback function. It must be callable and accept one `Timer` parameter |
| `hard` | Keyword-only parameter, boolean, default `True`. Controls the execution context of the Python callback; see [Callback Execution Mode](#timer-callback-context) for details |

At any given time, a timer number can be used by only one `Timer` object. There is only one software timer instance for `Timer(-1)`; creating another `Timer` with the same number returns the existing object.

<a id="timer-init"></a>

### init

**Description**

Configures and starts the timer. Calling `init()` again on a running timer stops the original configuration and applies the new configuration.

**Syntax**

```python
Timer.init(mode=Timer.PERIODIC, freq=-1, period=-1, callback=None, *, hard=True)
```

**Parameters**

The parameters have the same meanings as `mode`, `freq`, `period`, `callback`, and `hard` in the constructor.

**Return Value**

None.

<a id="timer-callback-context"></a>

### Callback Execution Mode

`hard` and `index` are independent of each other. For example, `Timer(-1, ..., hard=True)` still invokes the Python callback in the timer interrupt context; although `Timer(0, ..., hard=False)` expires via a hardware timer, the Python callback is deferred to a normal Python context.

| `hard` | Callback Execution Mode | Applicable Scenarios and Limitations |
| --- | --- | --- |
| `True` (default) | Invokes the Python callback directly in the timer interrupt context. | Use only for very short, interrupt-safe operations that do not allocate memory. Do not use `print()`, `sleep()`, blocking I/O, network or file system operations, or create Python objects in the callback; these operations may fail or cause system instability. |
| `False` | The expiration event is captured by the interrupt, and the Python callback is subsequently executed in a normal Python context. | Recommended for `print()`, general Python logic, and operations that may allocate memory. The callback is affected by interpreter load and is unsuitable for hard real-time tasks. |

When `hard=False`, the same timer retains at most one pending callback while an existing callback is awaiting execution. If the timer expires faster than Python can process the callbacks, multiple expiration events may be merged or lost because the scheduling queue is full. Therefore, do not use the number of callbacks with `hard=False` as a strict hard real-time count.

### Timer Accuracy and Waiting Method

Software timers are affected by system scheduling, and Python callbacks for hardware timers are also affected by the `hard` setting and interpreter load. `time.sleep()` only guarantees that the main program waits for at least the corresponding duration; it does not guarantee that the callback at the boundary has already executed.

For example, when the period is 1 Hz, calling `deinit()` immediately after `time.sleep(3)` may prevent the third expiration event from executing because it may still be awaiting scheduling or may not yet have been delivered. When accurately waiting for a number of callbacks, use a counter, flag, or event synchronization. When used only to observe output, allow a small margin after the expected duration.

### deinit

**Description**

Stops the timer and releases its resources. After this call, the object cannot call `init()` again; a `Timer` object with the corresponding number must be recreated.

**Syntax**

```python
Timer.deinit()
```

**Parameters**

None.

**Return Value**

None.
