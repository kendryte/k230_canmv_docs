# Watchdog (WDT) Example

## What is WDT?

**WDT (Watchdog Timer)**
is a defensive mechanism for system stability, ensuring that when a program encounters an exception (such as an infinite loop or freeze), the system can automatically restart to resume operation.

Typical uses include:

- Preventing embedded devices from being stuck for long periods
- Ensuring programs respond in a timely manner in mission-critical tasks
- A core component of the system self-recovery mechanism

## K230 WDT Features

| Feature | Description |
| --- | --- |
| Supported channels | Built-in **2 WDT channels** (WDT0 / WDT1) |
| Minimum timeout | Second-level precision, timeout is usually 1 second or more |
| Reset mechanism | Automatically triggers **system reset** upon timeout |
| Manual feeding | Call the `feed()` method to reset the timer before the timeout |

## Application Example: Basic Watchdog Test

The following example starts WDT1 with a 3-second timeout and feeds it after 2 seconds to restart the countdown.

### Example Code

```python
import time
from machine import WDT

# Start WDT1 with a 3-second timeout.
wdt1 = WDT(1, 3)

# Wait 2 seconds.
time.sleep(2)

# Restart the watchdog countdown.
wdt1.feed()

# Wait another 2 seconds.
time.sleep(2)

# If the watchdog remains active, it resets the system 3 seconds after the last feed.
```

## Interface Description

| Method Name | Description |
| --- | --- |
| `WDT(channel, timeout)` | Create a watchdog object, with parameters being the channel number and timeout duration (in seconds) |
| `feed()` | Feed the watchdog to restart its countdown |

## Usage Recommendations

| Scenario | Recommended Operation |
| --- | --- |
| System task deadlock prevention | Call `feed()` in each main loop to feed the watchdog |
| Serial/Network stall detection | Feed the watchdog only after successfully receiving data |
| Multi-threaded applications | Use a message queue to notify the main thread to feed the watchdog periodically |

## Frequently Asked Questions and Troubleshooting

| Issue | Cause and Solution |
| --- | --- |
| Program auto-restarts after running for a while | The watchdog was not fed, and the timeout reset has been triggered |
| Still restarts after feeding the watchdog | Check that the time between calls to `feed()` is shorter than the timeout and that the main loop reaches the call |
| Want to disable the watchdog | K230 currently has no disable interface; it is recommended to adapt and avoid it at the logic level |

## Further Reading

- [K230 WDT API Documentation](../../api/machine/k230_canmv_wdt_api_manual.md)
