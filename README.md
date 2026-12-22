# DVP to Pmod: OV5640 camera breakout for the Nexys A7

A small 2-layer adapter board (57.5 × 43 mm) that plugs an
[Adafruit OV5640 camera breakout (product 5673)](https://www.adafruit.com/product/5673)
into two Pmod ports of a Digilent **Nexys A7** FPGA board (**JA** and **JB**).
It carries the camera's 8-bit DVP interface (D2–D9, PCLK, HREF, VSYNC), the XCLK input,
SCCB (I²C) and the RESET/PWDN lines.

Designed in **KiCad 10**.

| Top | Bottom |
|---|---|
| ![Top](docs/board_top.png) | ![Bottom](docs/board_bottom.png) |

Schematic: [docs/schematic.pdf](docs/schematic.pdf)

> **Status:** rev A, not yet fabricated or tested. Check the Pmod orientation against
> your board before ordering (see [Mechanical](#mechanical)).

## Pinout

The board plugs into the right-hand Pmod ports of the Nexys A7: **J2 → JA**, **J3 → JB**.
The back silkscreen carries the same tables beside each header.

**JA (J2)**

| Pmod pin | Signal | FPGA pin | | Pmod pin | Signal | FPGA pin |
|---|---|---|---|---|---|---|
| 1 | RESET_N | C17 | | 7 | PWDN | D17 |
| 2 | D3 | D18 | | 8 | D2 | E17 |
| 3 | D5 | E18 | | 9 | D4 | F18 |
| 4 | D7 | G17 | | 10 | D6 | G18 |
| 5 | GND | | | 11 | GND | |
| 6 | 3V3 | | | 12 | 3V3 | |

**JB (J3)**

| Pmod pin | Signal | FPGA pin | | Pmod pin | Signal | FPGA pin |
|---|---|---|---|---|---|---|
| 1 | D9 | D14 | | 7 | D8 | E16 |
| 2 | VSYNC | F16 | | 8 | XCLK | F13 |
| 3 | SCL | G16 | | 9 | HREF | G13 |
| 4 | SDA | H14 | | 10 | **PCLK** | **H16** |
| 5 | GND | | | 11 | GND | |
| 6 | 3V3 | | | 12 | 3V3 | |

The pin order is not alphabetical on purpose: it lets every signal leave the camera socket
and reach the Pmods on the top layer without crossings (see below).
A ready-made constraints file with these pins is in
[`dvptopmod_nexys_a7.xdc`](dvptopmod_nexys_a7.xdc) (`cam_d[7:0]` = D9..D2).

## Design notes (signal integrity)

- **PCLK is on a clock-capable pin.** JB10 = H16 = `IO_L13P_T2_MRCC_15`, the P side of a
  clock-capable pair, so it can drive a BUFG/BUFR directly. JB1 is *not* clock-capable.
- **Source termination at the camera.** The Nexys A7 Pmod traces have no impedance control
  or termination, so every camera output (D2–D9, PCLK, HREF, VSYNC) has a 22 Ω series
  resistor right at the camera socket (RN1/RN2 arrays, R1–R3).
- **XCLK damping.** XCLK is driven by the FPGA, so R4 (33 Ω) damps it where it enters this
  board. The XDC also sets it to `SLEW SLOW` / `DRIVE 8`.
- **Solid reference plane.** All signals are routed on the top layer with no vias. The bottom
  layer is a continuous GND plane; the only break is the 3V3 feed, which crosses under PCLK
  once at a right angle, with stitching vias beside the crossing. The top layer is filled
  with GND between traces and stitched to the plane.
- **Clocks kept apart.** PCLK leaves the socket on the opposite side from everything else and
  enters JB next to the GND pins; XCLK runs on the other side of the board, more than 13 mm
  away. PCLK is ~25 mm longer than the data lines (≈0.15 ns), negligible at DVP rates.
- **Optional: no XCLK at all.** The Adafruit module has its own 24 MHz oscillator. Move its
  XCLK solder jumper from EXT to INT and `cam_xclk` can be left unused.

## Power

The module runs from 3.3 V only (it has its own 2.8 V and 1.5 V regulators). Power comes from
the Pmod VCC pins of both ports; C1 (10 µF) and C2 (100 nF) decouple it at the camera socket.
SCL/SDA have 10 kΩ pull-ups on the module; RESET has a pull-up and PWDN a pull-down there too.

## Bill of materials

| Ref | Value | Footprint | Notes |
|---|---|---|---|
| J1 | 2×9 female socket | 2.54 mm, vertical | for the Adafruit OV5640 module |
| J2, J3 | 2×6 male header | 2.54 mm, right-angle | Pmod plugs |
| RN1, RN2 | 4 × 22 Ω | 4×0603 convex array | data source termination |
| R1 | 22 Ω | 0603 | PCLK source termination |
| R2, R3 | 22 Ω | 0402 | VSYNC, HREF source termination |
| R4 | 33 Ω | 0402 | XCLK damping (0 Ω if not needed) |
| C1 | 10 µF | 0805 | |
| C2 | 100 nF | 0603 | |
| H1, H2 | M2.5 holes | | line up with the module's mounting holes, for standoffs |

## Mechanical

- The right-angle headers sit with their plastic flush against the board edge; the two Pmods
  are 22.86 mm (0.9 in) apart, the standard Digilent spacing used by JA/JB.
- Pmod pin 1 is at the top when the header points left (VCC/GND at the bottom), matching the
  3V3/GND marking at the bottom of JA/JB on the Nexys A7. Double-check against your board.
- The camera module plugs into J1 face up; its body extends over the right half of the board.

## Files

| Path | Contents |
|---|---|
| `dvptopmod.kicad_pro/.kicad_sch/.kicad_pcb` | KiCad 10 project, schematic, PCB |
| `dvptopmod.kicad_sym`, `sym-lib-table` | project symbols (camera module, Pmod plug) |
| `dvptopmod.pretty/`, `fp-lib-table` | project footprints (logo) |
| `dvptopmod_nexys_a7.xdc` | Vivado constraints for the Nexys A7-100T |
| `production/` | fabrication output (Gerber zip, BOM, positions, IPC netlist); regenerate after edits |
| `docs/` | renders and schematic PDF |

## References

- Adafruit OV5640 breakout design files: <https://github.com/adafruit/Adafruit-OV5640-Camera-Breakout-PCB>
- Nexys A7 master XDC: <https://github.com/Digilent/digilent-xdc>
- Digilent Pmod Interface Specification
