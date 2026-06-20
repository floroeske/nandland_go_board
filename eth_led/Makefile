DEVICE     := hx1k
PACKAGE    := vq100
TOP_MODULE := top
PCF_FILE   := syn/nandland_go_board_eth.pcf

SRCS := rtl/packet_recv.v rtl/top.v

JSON_FILE  := $(TOP_MODULE).json
ASC_FILE   := $(TOP_MODULE).asc
BIN_FILE   := $(TOP_MODULE).bin

.PHONY: all program clean

all: program

$(JSON_FILE): $(SRCS)
	yosys -p "synth_ice40 -top $(TOP_MODULE) -json $(JSON_FILE)" $(SRCS)

$(ASC_FILE): $(JSON_FILE) $(PCF_FILE)
	nextpnr-ice40 \
		--$(DEVICE) \
		--package $(PACKAGE) \
		--json $(JSON_FILE) \
		--pcf $(PCF_FILE) \
		--asc $(ASC_FILE) \
		--pcf-allow-unconstrained

$(BIN_FILE): $(ASC_FILE)
	icepack $(ASC_FILE) $(BIN_FILE)

program: $(BIN_FILE)
	iceprog $(BIN_FILE)

clean:
	rm -f $(JSON_FILE) $(ASC_FILE) $(BIN_FILE)

arp-entry:
	sudo arp -s 192.168.1.100 e86a64e7e830

blink: arp-entry
	python3 blink.py

