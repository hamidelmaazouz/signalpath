# ==========================================================================
# RZ-EasyFPGA (Cyclone IV EP4CE6E22C8N) Official Golden Constraints Map
# Source Validation: Ruizhi Technology Factory Example Packages
# ==========================================================================

# Force global I/O electrical signaling standard
set_global_assignment -name STRATIX_DEVICE_IO_STANDARD "3.3-V LVTTL"

# Crucial Protection: Set unassigned pins to a safe tri-stated pull-up logic profile
set_global_assignment -name RESERVE_ALL_UNUSED_PINS_WEAK_PULLUP "AS INPUT TRI-STATED"

# --------------------------------------------------------------------------
# Clock Engine
# --------------------------------------------------------------------------
set_location_assignment PIN_23 -to clk

# --------------------------------------------------------------------------
# Onboard User Interfaces (Active-Low)
# --------------------------------------------------------------------------
# Status LEDs
set_location_assignment PIN_87 -to led1
set_location_assignment PIN_86 -to led2
set_location_assignment PIN_85 -to led3
set_location_assignment PIN_84 -to led4

# Tactile Push-Buttons
set_location_assignment PIN_88 -to key1
set_location_assignment PIN_89 -to key2
set_location_assignment PIN_90 -to key3
set_location_assignment PIN_91 -to key4

# Hardwired System Hardware Reset
set_location_assignment PIN_25 -to reset_n

# --------------------------------------------------------------------------
# Secondary Static Logic Inputs
# --------------------------------------------------------------------------
# 4-Position Slideway DIP Switches
set_location_assignment PIN_58 -to sw1
set_location_assignment PIN_59 -to sw2
set_location_assignment PIN_60 -to sw3
set_location_assignment PIN_64 -to sw4

# --------------------------------------------------------------------------
# Onboard Acoustic Signalling
# --------------------------------------------------------------------------
set_location_assignment PIN_110 -to buzzer

# --------------------------------------------------------------------------
# 4-Digit 7-Segment Dynamic Tube Display (Common Anode Layout)
# --------------------------------------------------------------------------
# Cathodes (Logic 0 illuminates segment)
set_location_assignment PIN_128 -to seg_a
set_location_assignment PIN_121 -to seg_b
set_location_assignment PIN_125 -to seg_c
set_location_assignment PIN_129 -to seg_d
set_location_assignment PIN_132 -to seg_e
set_location_assignment PIN_126 -to seg_f
set_location_assignment PIN_124 -to seg_g
set_location_assignment PIN_127 -to seg_dp

# Anodes (Logic 1 enables specific display digit)
set_location_assignment PIN_133 -to dig1
set_location_assignment PIN_135 -to dig2
set_location_assignment PIN_136 -to dig3
set_location_assignment PIN_137 -to dig4

# --------------------------------------------------------------------------
# Peripheral Communications, Ports & Sensors
# --------------------------------------------------------------------------
# Legacy PS/2 Keyboard Port
set_location_assignment PIN_119 -to ps2_clk
set_location_assignment PIN_120 -to ps2_data

# Infrared Receiver Diode Node
set_location_assignment PIN_100 -to ir_recv

# LM75A Internal I2C Temperature Probe
set_location_assignment PIN_112 -to lm75_scl
set_location_assignment PIN_113 -to lm75_sda

# AT24C08 Configuration I2C EEPROM Storage Matrix
set_location_assignment PIN_99  -to eeprom_scl
set_location_assignment PIN_98  -to eeprom_sda

# --------------------------------------------------------------------------
# Analog Video Block (Resistor R-2R DAC Ladder Configuration)
# --------------------------------------------------------------------------
set_location_assignment PIN_101 -to vga_hsync
set_location_assignment PIN_103 -to vga_vsync
set_location_assignment PIN_104 -to vga_r
set_location_assignment PIN_105 -to vga_g
set_location_assignment PIN_106 -to vga_b
