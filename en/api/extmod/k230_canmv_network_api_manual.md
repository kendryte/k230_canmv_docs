# Network Management (`network`) API Reference

## Overview

This module is primarily used to configure and view network parameters. Network communication can only be performed using the `socket` module after configuration is complete.

The system automatically registers network devices when the network interface card driver is loaded. Device names are dynamically assigned by the system. For example, USB Ethernet interfaces are usually named `eth0`, while Wi-Fi STA/AP interfaces are usually named `wlan0`/`wlan0ap`. Applications should not hardcode device names; instead, they should use this module's device query interface or `libs.Network` to obtain the current name. The path to the public network library in the development board firmware is `/sdcard/libs/Network.py`, while its path in the SDK source code is `src/canmv/resources/libs/Network.py`.

For supported Wi-Fi vendor drivers, firmware configurations, and security mode restrictions, see [Wi-Fi Drivers and Device Selection](../../userguide/wifi_drivers.md).

## API Reference

### Network Device Management

#### network.get_dev_list

**Description**

Returns a list of the names of currently registered network devices. The list changes when devices are hot-plugged.

**Syntax**

```python
import network

print(network.get_dev_list())
```

#### network.get_default_dev

**Description**

Returns the name of the current default uplink network device. Returns `None` when no device satisfies the routing conditions.

**Syntax**

```python
network.get_default_dev()
```

#### network.set_default_dev

**Description**

Sets the preferred default uplink device. `device` may be a LAN/WLAN object, a device name returned by `get_dev_list()`, or a logical interface constant. A Wi-Fi AP cannot be used as the default uplink device.

When the preferred device is unavailable, the system automatically switches to another available uplink device and automatically switches back when the preferred device becomes available again. Passing `None` clears the preferred device and restores fully automatic selection:

Automatic selection considers only LAN and Wi-Fi STA interfaces that are enabled, have an established link, and have acquired a non-zero IP address and gateway. When multiple interfaces are available simultaneously, LAN is preferred by default.

**Syntax**

```python
import network

lan = network.LAN()
network.set_default_dev(lan)
print(network.get_default_dev())

# Restore automatic selection instead of disabling the default route
network.set_default_dev(None)
```

#### network.get_netdev_name

**Description**

Resolves a logical interface to its current device name. `interface_id` may be `network.STA_IF`, `network.AP_IF`, or `network.LAN_IF`; returns `None` when the interface is not yet available.

**Syntax**

```python
network.get_netdev_name(interface_id)
```

### LAN Class

Reference documentation: [MicroPython LAN](https://docs.micropython.org/en/latest/library/network.LAN.html)

This class provides a configuration interface for wired networks. The example code is as follows:

```python
import network
nic = network.LAN()
print(nic.ifconfig())

# Once configuration is complete, you can use socket as usual
...
```

#### Constructor

- **class** `network.LAN([interface_id])` [¶](https://docs.micropython.org/en/latest/library/network.LAN.html#network.LAN)

  Creates a wired Ethernet object. It is recommended to omit `interface_id` or pass
  `network.LAN_IF`. `LAN_RTL8152`, `LAN_NCM`, and `LAN_ECM` are retained for compatibility with legacy code;
  new code should not select a LAN by chip model.

#### Methods

- **LAN.active([state])** [¶](https://docs.micropython.org/en/latest/library/network.LAN.html#network.LAN.active)

  Queries whether the interface is available when called without arguments. Pass `True` to confirm that the interface is ready; RT-Smart does not support
  deactivating the network interface through this method, and passing `False` will not shut down the device.

- **LAN.isconnected()** [¶](https://docs.micropython.org/en/latest/library/network.LAN.html#network.LAN.isconnected)

  Returns `True` if connected to the network and `False` otherwise.

- **LAN.ifconfig([(ip, subnet, gateway, dns)])** [¶](https://docs.micropython.org/en/latest/library/network.LAN.html#network.LAN.ifconfig)

  Gets or sets the IP-level network interface parameters, including the IP address, subnet mask, gateway, and DNS server. When called without arguments, it returns a four-tuple containing the above information; to set the parameters, pass a four-tuple containing the IP address, subnet mask, gateway, and DNS. For example:

  ```python
  nic.ifconfig(('192.168.0.4', '255.255.255.0', '192.168.0.1', '8.8.8.8'))
  ```

- **LAN.config(*config_parameters*)** [¶](https://docs.micropython.org/en/latest/library/network.LAN.html#network.LAN.config)

  Gets or sets network interface parameters. Currently, only setting or getting the MAC address is supported. For example:

  ```python
  import network
  lan = network.LAN()
  # Set the MAC address
  lan.config(mac="42:EA:D0:C2:0D:83")
  # Get the MAC address
  print(lan.config("mac"))
  ```

- **LAN.netdev_name()**

  Returns the dynamic network device name currently associated with the object; returns `None` when the device is unavailable.

### WLAN Class

Reference documentation: [MicroPython WLAN](https://docs.micropython.org/en/latest/library/network.WLAN.html)

This class provides an interface for configuring WiFi networks. Example code:

```python
import network
import time

SSID = "TEST"
PASSWORD = "12345678"

sta = network.WLAN(network.STA_IF)

sta.connect(SSID, PASSWORD)

timeout = 10  # Unit: seconds
start_time = time.time()

while not sta.isconnected():
    if time.time() - start_time > timeout:
        print("Connection timeout")
        break
    time.sleep(1)  # Please wait a moment before connecting

print(sta.ifconfig())

print(sta.status())

# Disconnecting from the network here is only a test. It can remain connected in actual applications
sta.disconnect()
print("Disconnected from the network")
print(sta.status())

```

#### Constructor

**Description**

- **class** `network.WLAN([interface_id[, wlan_device]])`

  Creates a WLAN network interface object. When `interface_id` is omitted, STA is used by default. This parameter supports
  `network.STA_IF` (station mode, connecting to an
  upstream Wi-Fi access point) and `network.AP_IF` (access point mode). The optional
  `wlan_device` is used to select the physical transport type when multiple Wi-Fi devices are available:

  - `network.WLAN_AUTO`: Automatically selects a device; recommended;
  - `network.WLAN_USB`: USB Wi-Fi;
  - `network.WLAN_SDIO`: SDIO Wi-Fi;
  - `network.WLAN_SPI`: SPI Wi-Fi.

  Automatic selection prefers devices already operating in the current role; otherwise, it searches in the order SDIO, SPI, USB. This parameter selects the transport type, not the vendor model; pass the second argument only when a specific hardware connection method is genuinely required.

**Syntax**

```python
# Automatically select an available Wi-Fi device
sta = network.WLAN(network.STA_IF, network.WLAN_AUTO)

# Explicitly select USB Wi-Fi
usb_sta = network.WLAN(network.STA_IF, network.WLAN_USB)
```

#### Methods

- **WLAN.active()**

  Queries whether the interface is available when called without arguments. When `True` is passed, it waits for the selected WLAN device to complete registration; RT-Smart does not support disabling the interface through this method, and passing `False` will not turn off the device.

- **WLAN.connect(ssid=None, key=None, [info = None])**

  Connects to the specified `ssid` or `info`. `info` is the result returned by `scan`.

  > Available only in `Sta` mode

- **WLAN.disconnect()**

  Disconnects the current WiFi network connection in `Sta` mode.
  In `Ap` mode, a specified `mac` can be passed to disconnect the device.

- **WLAN.scan()**

  Scans for available WiFi networks. This method is valid only in STA mode. The returned list contains information about each network, for example:

  ```bash
  # print(sta.scan())
  [{"ssid":"XCTech", "bssid":xxxxxxxxx, "channel":3, "rssi":-76, "security":"SECURITY_WPA_WPA2_MIXED_PSK", "band":"2.4G", "hidden":0},...]
  ```

- **WLAN.status([param])**

  Returns information about the current network connection. When called without arguments, it returns the current connection status. For example:

  ```python
  # View the connection status; equivalent to sta.isconnected()
  print(sta.status())

  # View the signal quality of the connection
  print(sta.status("rssi"))
  ```

  Supported configuration parameters include:

  - In `Sta` mode
    - `rssi`: Connection signal quality
    - `ap`: Name of the connected hotspot
  - In `Ap` mode
    - `stations`: Returns information about connected devices

- **WLAN.isconnected()**

  Returns whether the device is connected to a hotspot

  > Available only in `Sta` mode

- **WLAN.ifconfig([(ip, subnet, gateway, dns)])**

  Gets or sets IP-level network interface parameters. When called without arguments, it returns a four-tuple containing the IP address, subnet mask, gateway, and DNS server; passing arguments sets these values. For example:

  ```python
  sta.ifconfig(('192.168.0.4', '255.255.255.0', '192.168.0.1', '8.8.8.8'))
  ```

- **WLAN.config(param)**

  Gets or sets network interface configuration parameters. Use keyword argument syntax when setting parameters; pass the parameter name when querying a parameter. For example:

  ```python
  # View the auto_reconnect configuration
  print(sta.config('auto_reconnect'))

  # Enable automatic reconnection
  sta.config(auto_reconnect = True)
  ```

  Supported configuration parameters include:

  - In `Sta` mode
    - `mac`: `mac` address
    - `auto_reconnect`: Whether to reconnect automatically
  - In `Ap` mode
    - `ssid`: Hotspot name. Passing this parameter configures and starts the hotspot. `key` and `security` can be used simultaneously to specify the password and security type
    - `key`: Hotspot password. In encrypted mode, the length should be 8 to 64 characters; omit this parameter in open mode
    - `security`: Hotspot security type. `ssid` must be passed when configuring this parameter. The current value can also be queried through `ap.config('security')`
    - `info`: Current hotspot information; query only
    - `country`: Country code

  Common security types for AP mode are listed below. The available types depend on the WiFi driver used by the development board. Unsupported types will cause configuration to fail and return `False`.

  - `SECURITY_OPEN`: Open hotspot, without a password
  - `SECURITY_WPA_TKIP_PSK`: WPA-PSK (TKIP)
  - `SECURITY_WPA2_AES_PSK`: WPA2-PSK (AES), recommended
  - `SECURITY_WPA2_MIXED_PSK`: WPA2-PSK (AES/TKIP mixed mode)

  Create a WPA2-encrypted hotspot:

  ```python
  import network

  ap = network.WLAN(network.AP_IF)
  result = ap.config(
      ssid='CanMV_AP',
      key='12345678',
      security=ap.SECURITY_WPA2_AES_PSK,
  )
  print(result)
  print(ap.config('security'))
  ```

  When creating an open hotspot, omit `key` and set the security type to `SECURITY_OPEN`:

  ```python
  ap.config(ssid='CanMV_Open', security=ap.SECURITY_OPEN)
  ```

  When `security` is not specified, passing `key` uses `SECURITY_WPA2_AES_PSK` by default; when `key` is not passed, `SECURITY_OPEN` is used by default.

- **WLAN.stop()**

  Stops the hotspot

  > Available only in `Ap` mode

- **WLAN.info()**

  Queries current hotspot information

  > Available only in `Ap` mode

- **WLAN.netdev_name()**

  Returns the dynamic network device name of the physical device selected by this WLAN object in the current role; returns `None` when the device is unavailable.

### libs.Network Public Network Library

CanMV examples uniformly use `/sdcard/libs/Network.py` to manage networking. The library is responsible for selecting an interface, waiting for
IP, setting the default uplink, displaying device information, and allowing the components of an application to reuse the same interface object.

#### Network Types and Wi-Fi Devices

`network_type` supports:

- `"default"`：reuses the default/auto interface that is already connected to the network;
- `"lan"`：uses LAN;
- `"wifi_sta"`：connects to a Wi-Fi AP;
- `"wifi_ap"`：creates a Wi-Fi AP.

`wlan_device` supports `"auto"`, `"usb"`, `"sdio"`, and `"spi"`, and uses
`"auto"` by default.

#### connect_network

**Description**

Connects to the specified network and returns `(netif, ip)`:

Common parameters include `ip_config` (`"dhcp"` or a static `ifconfig` four-tuple), `channel`,
`set_default`, and `show`. LAN and Wi-Fi STA are set as the preferred uplink by default; Wi-Fi AP
is not set as the default uplink.

**Syntax**

```python
from libs.Network import connect_network

netif, ip = connect_network(
    "wifi_sta",
    ssid="TEST",
    password="12345678",
    wlan_device="auto",
    timeout=20,
)
print(ip)
```

#### NetworkManager

**Description**

`NetworkManager` stores and reuses interfaces, making it suitable for applications in which HTTP, WebSocket, media streaming, and other components
share the network. When `connect()` is called repeatedly, no second interface is created if the original interface is still available.

Main methods:

- `connect(**kwargs)`：connects to or reuses an interface and returns `(netif, ip)`;
- `disconnect(restore_default=True)`：stops Wi-Fi and restores automatic route selection as needed;
- `info()` / `show_info()`：returns or prints the current interface information;
- `show_devices()`：prints and returns the list of registered devices;
- `wait_for_ip()`：waits for the current interface to obtain an IP;
- `set_default()`：sets the current interface as the preferred uplink;
- `scan()`：scans for hotspots using the selected Wi-Fi device.

**Syntax**

```python
from libs.Network import NetworkManager

manager = NetworkManager(
    network_type="wifi_sta",
    ssid="TEST",
    password="12345678",
    wlan_device="auto",
    timeout=20,
)
netif, ip = manager.connect()
manager.show_info()
```

#### Other Helper Functions

- `get_interface()`：obtains the interface object without connecting or modifying the default route;
- `get_devices()` / `get_default_device()` / `set_default_device()`：device list and default
  uplink management;
- `configure_ip()` / `wait_for_ip()` / `has_ip()`：IP configuration and readiness checks;
- `network_device_name()` / `network_info()` / `show_network_info()`：queries interface runtime
  information;
- `mac_address()`：returns the MAC address in lowercase colon-separated format;
- `scan_wifi()`：scans for hotspots on the specified Wi-Fi device.
