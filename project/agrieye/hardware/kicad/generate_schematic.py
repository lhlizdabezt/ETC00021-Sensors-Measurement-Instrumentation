from copy import deepcopy
from pathlib import Path
from uuid import uuid4

from kiutils.schematic import Schematic
from kiutils.items.common import Effects, Font, Justify, Position, Stroke, TitleBlock
from kiutils.items.schitems import (
    Connection,
    LocalLabel,
    NoConnect,
    SchematicSymbol,
    SymbolProjectInstance,
    SymbolProjectPath,
    Text,
)


PROJECT = "AgriEye_NodeCamBien"
ROOT = Path(__file__).resolve().parent
TEMPLATE = Path(
    r"C:\Program Files\KiCad\10.0\share\kicad\demos\tiny_tapeout\tinytapeout-demo.kicad_sch"
)
OUTPUT = ROOT / f"{PROJECT}.kicad_sch"


def new_uuid() -> str:
    return str(uuid4())


def effects(size: float = 1.27, *, bold: bool = False, align: str | None = None) -> Effects:
    result = Effects(font=Font(height=size, width=size, bold=bold))
    if align:
        result.justify = Justify(horizontally=align)
    return result


def property(symbol: SchematicSymbol, key: str):
    return next(item for item in symbol.properties if item.key == key)


def make_symbol(
    template: SchematicSymbol,
    *,
    lib_id: str,
    reference: str,
    value: str,
    x: float,
    y: float,
) -> SchematicSymbol:
    symbol = deepcopy(template)
    symbol.libId = lib_id
    symbol.position = Position(x, y, 0)
    symbol.uuid = new_uuid()
    symbol.unit = 1
    symbol.inBom = True
    symbol.onBoard = True
    symbol.dnp = False
    symbol.fieldsAutoplaced = False
    symbol.pins = {number: new_uuid() for number in symbol.pins}

    ref = property(symbol, "Reference")
    ref.value = reference
    ref.position = Position(x + 5.08, y - 10.16, 0)
    ref.effects = effects(1.27, bold=True, align="left")

    val = property(symbol, "Value")
    val.value = value
    val.position = Position(x + 5.08, y - 7.62, 0)
    val.effects = effects(1.27, align="left")

    for key in ("Footprint", "Datasheet", "Description"):
        item = property(symbol, key)
        item.position = Position(x, y, 0)
        item.effects = effects(1.0)
        item.effects.hide = True
    property(symbol, "Footprint").value = ""
    property(symbol, "Datasheet").value = "~"
    property(symbol, "Description").value = (
        "AgriEye system-level module connector; verify physical header order before PCB layout"
    )

    symbol.instances = [
        SymbolProjectInstance(
            name=PROJECT,
            paths=[
                SymbolProjectPath(
                    sheetInstancePath=f"/{schematic.uuid}",
                    reference=reference,
                    unit=1,
                )
            ],
        )
    ]
    return symbol


def add_text(text: str, x: float, y: float, size: float, *, bold: bool = False) -> None:
    schematic.texts.append(
        Text(
            text=text,
            position=Position(x, y, 0),
            effects=effects(size, bold=bold, align="left"),
            uuid=new_uuid(),
        )
    )


def add_net(pin_x: float, pin_y: float, name: str, *, lead: float = 17.78) -> None:
    anchor_x = pin_x - lead
    schematic.graphicalItems.append(
        Connection(
            type="wire",
            points=[Position(pin_x, pin_y), Position(anchor_x, pin_y)],
            stroke=Stroke(width=0.0, type="default"),
            uuid=new_uuid(),
        )
    )
    schematic.labels.append(
        LocalLabel(
            text=name,
            position=Position(anchor_x, pin_y, 180),
            effects=effects(1.27),
            uuid=new_uuid(),
        )
    )


template = Schematic.from_file(str(TEMPLATE), encoding="utf-8")
schematic = Schematic.create_new()
schematic.uuid = new_uuid()
schematic.generator = "kiutils"
schematic.titleBlock = TitleBlock(
    title="AgriEye - ESP32 NodeMCU Sensor Node",
    date="2026-08-22",
    revision="1.0",
    company="University of Science, VNU-HCM - 24DTV_DKD3",
    comments={
        1: "Firmware V3.4.0 pin map",
        2: "Luong Hai Long - 22207056",
        3: "System-level module wiring",
        4: "All sensor modules use 3.3 V",
    },
)

lib4 = deepcopy(next(item for item in template.libSymbols if item.entryName == "Conn_01x04"))
lib6 = deepcopy(next(item for item in template.libSymbols if item.entryName == "Conn_01x06"))
lib4.libId = "Connector_Generic:Conn_01x04"
lib6.libId = "Connector_Generic:Conn_01x06"
schematic.libSymbols = [lib4, lib6]

base4 = next(item for item in template.schematicSymbols if item.entryName == "Conn_01x04")
base6 = next(item for item in template.schematicSymbols if item.entryName == "Conn_01x06")

# Position units are millimetres on an A4 landscape schematic.  Every symbol
# and wire endpoint is kept on KiCad's 1.27 mm connection grid.
placements = [
    make_symbol(
        base6,
        lib_id="Connector_Generic:Conn_01x06",
        reference="A1",
        value="ESP32 NodeMCU-32S + expansion base",
        x=149.86,
        y=91.44,
    ),
    make_symbol(
        base4,
        lib_id="Connector_Generic:Conn_01x04",
        reference="U1",
        value="MKE-S13 soil-moisture module",
        x=60.96,
        y=55.88,
    ),
    make_symbol(
        base4,
        lib_id="Connector_Generic:Conn_01x04",
        reference="U2",
        value="MKE-S12 rain module",
        x=60.96,
        y=124.46,
    ),
    make_symbol(
        base4,
        lib_id="Connector_Generic:Conn_01x04",
        reference="U3",
        value="BH1750 light-sensor module",
        x=238.76,
        y=55.88,
    ),
    make_symbol(
        base4,
        lib_id="Connector_Generic:Conn_01x04",
        reference="DS1",
        value="OLED SH1106 1.3-inch 128x64",
        x=238.76,
        y=124.46,
    ),
]
schematic.schematicSymbols.extend(placements)

# A1 is a logical six-net breakout from the NodeMCU expansion base.
# Connector pin order is chosen for a readable drawing and documented below.
a1_x = 149.86 - 5.08
for y, net in zip(
    (86.36, 88.90, 91.44, 93.98, 96.52, 99.06),
    ("I2C_SDA_GPIO21", "RAIN_AO_GPIO35", "SOIL_AO_GPIO34", "GND", "3V3", "I2C_SCL_GPIO22"),
):
    add_net(a1_x, y, net, lead=22.86)

# U1/U2 logical pin order: 1 VCC, 2 GND, 3 AO, 4 DO (unused).
for center_y, analog_net in ((55.88, "SOIL_AO_GPIO34"), (124.46, "RAIN_AO_GPIO35")):
    pin_x = 60.96 - 5.08
    add_net(pin_x, center_y - 2.54, "3V3")
    add_net(pin_x, center_y, "GND")
    add_net(pin_x, center_y + 2.54, analog_net, lead=25.40)
    schematic.noConnects.append(NoConnect(position=Position(pin_x, center_y + 5.08), uuid=new_uuid()))

# U3/DS1 follow the silkscreen order documented by the actual modules:
# 1 GND, 2 VCC, 3 SCL/SCK, 4 SDA.
for center_y in (55.88, 124.46):
    pin_x = 238.76 - 5.08
    add_net(pin_x, center_y - 2.54, "GND")
    add_net(pin_x, center_y, "3V3")
    add_net(pin_x, center_y + 2.54, "I2C_SCL_GPIO22", lead=27.94)
    add_net(pin_x, center_y + 5.08, "I2C_SDA_GPIO21", lead=27.94)

add_text("AGRIEYE - ESP32 NODEMCU-32S SENSOR NODE", 24.0, 19.0, 3.0, bold=True)
add_text(
    "Firmware V3.4.0 is the pin-map authority. NodeMCU is mounted on the expansion base and powered through USB.",
    24.0,
    25.0,
    1.5,
)
add_text(
    "Analog modules use 3.3 V so AO remains within the ESP32 ADC input range; DO outputs are intentionally unused.",
    24.0,
    29.0,
    1.5,
)
add_text("Logical pins: 1 VCC | 2 GND | 3 AO | 4 DO (NC)", 28.0, 68.0, 1.35)
add_text("Logical pins: 1 VCC | 2 GND | 3 AO | 4 DO (NC)", 28.0, 138.0, 1.35)
add_text("Header: 1 GND | 2 VCC | 3 SCL | 4 SDA | address 0x23", 198.0, 68.0, 1.35)
add_text(
    "Header: 1 GND | 2 VCC | 3 SCL/SCK | 4 SDA | firmware probes 0x3C, 0x3D",
    188.0,
    138.0,
    1.35,
)
add_text("Expansion base exposes NodeMCU pins 1:1; net labels are the authoritative GPIO map.", 128.0, 105.0, 1.25)
add_text("NET SUMMARY", 24.0, 160.0, 1.9, bold=True)
add_text("MKE-S13 AO -> GPIO34 (ADC1)   |   MKE-S12 AO -> GPIO35 (ADC1)", 24.0, 166.0, 1.45)
add_text("BH1750 + OLED SDA -> GPIO21   |   BH1750 + OLED SCL -> GPIO22", 24.0, 171.0, 1.45)
add_text("All module VCC -> 3V3         |   All module GND -> common GND", 24.0, 176.0, 1.45)
add_text(
    "System-level module wiring. Verify the header order printed on each purchased module before making PCB footprints.",
    24.0,
    183.0,
    1.25,
)

schematic.to_file(str(OUTPUT), encoding="utf-8")
print(OUTPUT)
