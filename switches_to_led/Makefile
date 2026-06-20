# FPGA Project Makefile for Nandland GO Board (iCE40 HX1K)
# Targets: all, synth, place_route, bitstream, program, clean, help

DEVICE    := hx1k
PACKAGE   := vq100
TOP_MODULE := top
SRC_FILE   := rtl/$(TOP_MODULE).v
JSON_FILE  := $(TOP_MODULE).json
ASC_FILE   := $(TOP_MODULE).asc
BIN_FILE   := $(TOP_MODULE).bin
PCF_FILE   := syn/nandland_go_board.pcf

.PHONY: all synth place_route bitstream program clean help

# Default target: build and program the FPGA
all: program

# Synthesis: Verilog -> RTL netlist (JSON)
synth: $(JSON_FILE)

$(JSON_FILE): $(SRC_FILE)
	yosys -p "synth_ice40 -top $(TOP_MODULE) -json $(JSON_FILE)" $(SRC_FILE)

# Place & Route: JSON -> timing-constrained ASC
$(ASC_FILE): $(JSON_FILE) $(PCF_FILE)
	nextpnr-ice40 \
		--$(DEVICE) \
		--package $(PACKAGE) \
		--json $(JSON_FILE) \
		--pcf $(PCF_FILE) \
		--asc $(ASC_FILE)

# Bitstream generation: ASC -> BIN
$(BIN_FILE): $(ASC_FILE)
	icepack $(ASC_FILE) $(BIN_FILE)

# Program the FPGA via JTAG
program: $(BIN_FILE)
	iceprog $(BIN_FILE)

# Clean generated files
clean:
	rm -f $(JSON_FILE) $(ASC_FILE) $(BIN_FILE)

# Display help
help:
	@echo "Available targets:"
	@echo "  all       - Build and program the FPGA (default)"
	@echo "  synth     - Run synthesis (Verilog -> JSON)"
	@echo "  place_route - Run place & route (JSON -> ASC)"
	@echo "  bitstream - Generate bitstream (ASC -> BIN)"
	@echo "  program   - Program the FPGA via JTAG"
	@echo "  clean     - Remove generated files"
	@echo "  help      - Show this help message"
