# Watchdog (machine.WDT) API Reference

## Overview

K230 integrates two WDT (watchdog timer) hardware modules internally, designed to ensure that the system can reboot when an application hangs. By default, a complete process crash does not reset the system; see the `auto_close` parameter below for details. After the WDT starts, if the hardware is not regularly fed during operation, the system will automatically reset after the timeout expires.

## API Reference

The WDT class is located in the `machine` module.

### Example Code

```python
from machine import WDT

# Instantiate WDT1 with a timeout of 3 seconds
wdt1 = WDT(1, 3)

# Perform the watchdog feed operation
wdt1.feed()
```

### Constructor

**Syntax**

```python
wdt = WDT(id=1, timeout=5, auto_close = True)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `id` | WDT module number, with a range of [0, 1], and a default of 1 |
| `timeout` | Timeout value in seconds (s), with a minimum of 1 and a default of 5. The actual timeout is rounded up to the nearest hardware-supported level and may be up to approximately 3% longer. `print(wdt)` displays the actual timeout in whole seconds. |
| `auto_close` | By default, the kernel takes over feeding the watchdog (`True`) during a soft restart, interpreter shutdown, process exit, or crash. When set to `False`, the watchdog continues counting down until the system resets. Only keyword arguments are supported. |

**Notes**

WDT0 is currently unavailable.

Choose `auto_close` according to the scenarios in which a reset is required:

- `True`: The system resets when the process is still running but no longer feeds the watchdog (for example, when the script hangs or has already finished). If the process itself crashes, the kernel takes over feeding the watchdog again, and the system will **not** reset.
- `False`: In addition to the cases above, the system also resets when the process crashes, exits, or performs a soft restart.

Regardless of how `auto_close` is set, deleting the last Python reference or triggering garbage collection will not stop a running watchdog. Retain a reference to the object so that `feed()` or `close()` can be called. A WDT object cannot be created again while the watchdog is running. If the watchdog is no longer fed, the system will reset after the timeout expires.

The end of a script does not mean that the interpreter has shut down. If the script finishes running, raises an exception, or calls `sys.exit()` without calling `close()`, the watchdog will continue running, and the system will reset after the timeout expires even if `auto_close=True`. If you do not want the system to reset, use `try`/`finally`:

```python
wdt = WDT(1, 5)
try:
    while True:
        do_work()
        wdt.feed()
finally:
    wdt.close()
```

After setting `auto_close=False`, the countdown also continues during a soft restart, after which the system resets. Connecting CanMV IDE while a script is running triggers a soft restart. If `main.py` creates such a watchdog, every connection attempt may reset the system and cause `main.py` to run again. It is recommended to use `auto_close=True` during development and set it to `False` only in the final product.

### close

**Description**

Actively hands the watchdog-feeding task back to the kernel, even when `auto_close=False` is set. Call this before the planned exit. `stop()` is an alias of `close()`, and neither stops the hardware watchdog.

Calling `close()` repeatedly has no effect. Calling `feed()` after `close()` raises `OSError`.

**Syntax**

```python
WDT.close()
```

**Parameters**

None.

**Return Value**

None. If the watchdog-feeding task cannot be handed back to the kernel, `OSError` is raised, and the system may still reset after the timeout expires.

### feed

**Description**

Performs the watchdog feed operation.

**Syntax**

```python
WDT.feed()
```

**Parameters**

None.

**Return Value**

None.
