# Watchdog (machine.WDT) API Reference

## Overview

The K230 has two hardware watchdog timers (WDTs). Once started, a watchdog resets the system if the application does not feed it before the timeout expires. This lets the system recover if the application hangs or crashes.

## API Reference

The WDT class is located in the `machine` module.

### Example Code

```python
from machine import WDT

# Start WDT1 with a 3-second timeout.
wdt1 = WDT(1, 3)

# Feed the watchdog.
wdt1.feed()
```

### Constructor

**Syntax**

```python
wdt = WDT(id=1, timeout=5, auto_close = True)
```

**Parameters**

| Parameter | Description |
| --- | --- |
| `id` | WDT module number, range value [0, 1], default 1 |
| `timeout` | Timeout in seconds (s), default 5 |
| `auto_close` | Automatically stop the watchdog when the Python interpreter exits to prevent a watchdog reset |

**Notes**

WDT0 is not available for the moment.

### feed

**Description**

Feed the watchdog to restart its countdown.

**Syntax**

```python
WDT.feed()
```

**Parameters**

None.

**Return Value**

None.
