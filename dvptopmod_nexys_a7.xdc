## dvptopmod (OV5640 DVP -> Pmod) on Digilent Nexys A7-100T: J2 -> JA, J3 -> JB
## Pin numbers taken from Digilent's Nexys-A7-100T-Master.xdc.
## cam_d[7:0] = camera D9..D2 (8-bit DVP, D9 = MSB)

## ---- JA (board J2)
set_property -dict { PACKAGE_PIN C17 IOSTANDARD LVCMOS33 } [get_ports { cam_reset_n }]; # JA1
set_property -dict { PACKAGE_PIN D18 IOSTANDARD LVCMOS33 } [get_ports { cam_d[1] }];    # JA2  D3
set_property -dict { PACKAGE_PIN E18 IOSTANDARD LVCMOS33 } [get_ports { cam_d[3] }];    # JA3  D5
set_property -dict { PACKAGE_PIN G17 IOSTANDARD LVCMOS33 } [get_ports { cam_d[5] }];    # JA4  D7
set_property -dict { PACKAGE_PIN D17 IOSTANDARD LVCMOS33 } [get_ports { cam_pwdn }];    # JA7
set_property -dict { PACKAGE_PIN E17 IOSTANDARD LVCMOS33 } [get_ports { cam_d[0] }];    # JA8  D2
set_property -dict { PACKAGE_PIN F18 IOSTANDARD LVCMOS33 } [get_ports { cam_d[2] }];    # JA9  D4
set_property -dict { PACKAGE_PIN G18 IOSTANDARD LVCMOS33 } [get_ports { cam_d[4] }];    # JA10 D6

## ---- JB (board J3)
set_property -dict { PACKAGE_PIN D14 IOSTANDARD LVCMOS33 } [get_ports { cam_d[7] }];    # JB1  D9
set_property -dict { PACKAGE_PIN F16 IOSTANDARD LVCMOS33 } [get_ports { cam_vsync }];   # JB2
set_property -dict { PACKAGE_PIN G16 IOSTANDARD LVCMOS33 } [get_ports { cam_scl }];     # JB3
set_property -dict { PACKAGE_PIN H14 IOSTANDARD LVCMOS33 } [get_ports { cam_sda }];     # JB4
set_property -dict { PACKAGE_PIN E16 IOSTANDARD LVCMOS33 } [get_ports { cam_d[6] }];    # JB7  D8
set_property -dict { PACKAGE_PIN F13 IOSTANDARD LVCMOS33 } [get_ports { cam_xclk }];    # JB8
set_property -dict { PACKAGE_PIN G13 IOSTANDARD LVCMOS33 } [get_ports { cam_href }];    # JB9
set_property -dict { PACKAGE_PIN H16 IOSTANDARD LVCMOS33 } [get_ports { cam_pclk }];    # JB10 IO_L13P_T2_MRCC_15

## ---- signal integrity settings
# XCLK: soft edges; the board adds 33R damping (R4) at the Pmod entry
set_property SLEW SLOW [get_ports cam_xclk]
set_property DRIVE 8   [get_ports cam_xclk]
# SCCB is open-drain with 10k pull-ups on the camera module; drive it as 0 / Z in RTL
set_property SLEW SLOW [get_ports {cam_scl cam_sda cam_reset_n cam_pwdn}]

## ---- PCLK: H16 is the P side of a clock-capable pair, so it can drive a BUFG/BUFR directly.
# Set the period to the PCLK you configure on the OV5640 (24 MHz shown; ~41.667 ns).
create_clock -period 41.667 -name cam_pclk [get_ports cam_pclk]
# PCLK/HREF/VSYNC polarity is set in OV5640 register 0x4740; sample on the edge opposite the
# one the camera launches data on. Fill these in from the datasheet output timing:
# set_input_delay -clock cam_pclk -max <tPD_max> [get_ports {cam_d[*] cam_href cam_vsync}]
# set_input_delay -clock cam_pclk -min <tPD_min> [get_ports {cam_d[*] cam_href cam_vsync}]
