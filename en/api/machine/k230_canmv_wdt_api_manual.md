# Watchdog (machine.WDT) API Reference

## Overview

The K230 integrates two WDT (Watchdog Timer) hardware modules internally, designed to ensure that the system can restart when an application crashes and enters an unrecoverable state. After the WDT is started, if the "feed dog" operation is not performed periodically during hardware runtime, the system will automatically reset after a timeout.

## API Reference

The WDT class is located in the `machine` module.

### Example Code

```python
from machine import WDT

# 实例化 WDT1，超时时间为 3 秒
wdt1 = WDT(1, 3)

# 执行喂狗操作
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
| `auto_close` | Stop the door dog automatically when the `python` interpreter stops running and prevents the system from being restarted |

**Notes**

WDT0 is not available for the moment.

### feed

**Description**

Performs the feed dog operation.

**Syntax**

```python
WDT.feed()
```

**Parameters**

None.

**Return Value**

None.
