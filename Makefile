TOP=top
PCF=icebreaker.pcf
SRC=rtl/top.v

all: build/$(TOP).bin

build:
	mkdir -p build

build/$(TOP).json: $(SRC) | build
	yosys -p "read_verilog $(SRC); synth_ice40 -top $(TOP) -json $@"

build/$(TOP).asc: build/$(TOP).json $(PCF)
	nextpnr-ice40 --up5k --package sg48 --pcf $(PCF) --json build/$(TOP).json --asc $@

build/$(TOP).bin: build/$(TOP).asc
	icepack $< $@

prog: build/$(TOP).bin
	iceprog $<

clean:
	rm -rf build
