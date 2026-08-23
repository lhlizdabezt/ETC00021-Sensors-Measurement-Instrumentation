# AgriEye — ESP32 NodeMCU-32S sensor node

Open `AgriEye_NodeCamBien.kicad_pro` with KiCad 10. The editable native schematic is
`AgriEye_NodeCamBien.kicad_sch`.

## Wiring authority

The pin map was verified against firmware V3.4.0:

| Module | Module pin | NodeMCU-32S pin |
|---|---|---|
| MKE-S13 soil moisture | VCC / GND / AO / DO | 3V3 / GND / GPIO34 / NC |
| MKE-S12 rain | VCC / GND / AO / DO | 3V3 / GND / GPIO35 / NC |
| BH1750 | GND / VCC / SCL / SDA | GND / 3V3 / GPIO22 / GPIO21 |
| OLED SH1106 | GND / VCC / SCL-SCK / SDA | GND / 3V3 / GPIO22 / GPIO21 |

All sensor modules are powered from 3.3 V. GPIO34 and GPIO35 are ADC1 input-only
pins. BH1750 and OLED share the I2C bus.

## Verification

- KiCad 10 ERC: 0 errors, 0 warnings.
- Native netlist: 5 components, 6 functional nets, 2 intentional no-connect pins.
- PDF and SVG exports are generated from the native KiCad schematic.
- Connector footprints are intentionally unassigned because this deliverable is a
  system-level schematic. Verify the purchased module header order before PCB layout.
