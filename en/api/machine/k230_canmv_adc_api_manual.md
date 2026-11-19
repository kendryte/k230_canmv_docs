# Analog-to-Digital Conversion (machine.ADC) API Reference

## Overview

The K230 processor integrates an ADC (analog-to-digital conversion) hardware module that provides 6 independent channels. The sampling resolution of this module is 12 bits, with an output range of 0-4095 and a sampling rate of 1 MHz.

## API Reference

The ADC class belongs to the `machine` module.

### Example

```python
from machine import ADC

# Instantiate ADC channel 0
adc = ADC(0)

# Get the sampled value of ADC channel 0
print(adc.read_u16())

# Get the voltage value of ADC channel 0 (in microvolts)
print(adc.read_uv(), "uV")
```

### Constructor

**Syntax**

```python
adc = ADC(channel)
```

**Parameters**

| Parameter Name | Description |
| --- | --- |
| `channel` | Indicates the ADC channel number to be used, in the range [0, 5] |

### read_u16

**Description**

Gets the current sampled value of the specified channel.

**Syntax**

```python
ADC.read_u16()
```

**Parameters**

None.

**Return Value**

Returns the sampled value of the ADC channel, in the range [0, 4095].

### read_uv

**Description**

Gets the current voltage value (in microvolts) of the specified channel.

**Syntax**

```python
ADC.read_uv()
```

**Parameters**

None.

**Return Value**

Returns the voltage value of the ADC channel in microvolts (uV), in the range [0, 1800000] microvolts.
