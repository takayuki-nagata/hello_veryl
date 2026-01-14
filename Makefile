.DELETE_ON_ERROR:
NAME = hello_veryl
TOP = led
CST = tangnano9k.cst
DEVICE = GW1NR-LV9QN88PC6/I5
FAMILY = GW1N-9C
BOARD = tangnano9k

PYTHON ?= python3

all: $(TOP).fs

target/$(TOP).sv: Veryl.toml $(wildcard src/*.veryl)
	veryl build

$(TOP).json: target/$(TOP).sv
	yosys -p "read_verilog -sv $<; synth_gowin -top $(NAME)_$(TOP) -json $@"

$(CST):
	wget https://raw.githubusercontent.com/YosysHQ/apicula/master/examples/tangnano9k.cst

$(TOP)_pnr.json: $(TOP).json $(CST)
	nextpnr-himbaechel --json $< --write $@ --device $(DEVICE) --vopt family=$(FAMILY) --vopt cst=$(CST) --report pnr_report_raw.json
	#nextpnr-gowin --json $< --write $@ --device $(DEVICE) --family=$(FAMILY) --cst=$(CST) --report pnr_report_raw.json
	cat pnr_report_raw.json | $(PYTHON) -m json.tool > pnr_report.json
	rm pnr_report_raw.json

$(TOP).fs: $(TOP)_pnr.json
	gowin_pack -d $(FAMILY) -o $@ $<

show: target/$(TOP).sv
	yosys -p "read_verilog -sv $<; hierarchy -top $(NAME)_$(TOP); proc -noopt; show"

clean::
	rm -f $(TOP).json $(TOP)_pnr.json $(TOP).fs pnr_report.json
	rm -rf __pycache__
	veryl clean

prog: $(TOP).fs
	openFPGALoader -b $(BOARD) $(TOP).fs
	#programmer_cli --device GW1NR-9C -r 2 --fsFile $(TOP).fs #SRAM Program

SIM ?= icarus
TOPLEVEL_LANG ?= verilog
WAVES = 1
VERILOG_SOURCES += target/$(TOP).sv
COCOTB_TOPLEVEL = $(NAME)_$(TOP)
COCOTB_TEST_MODULES = test_$(TOP)
ifneq ($(filter test sim wave clean results.xml,$(MAKECMDGOALS)),)
include $(shell cocotb-config --makefiles)/Makefile.sim
endif

test: $(VERILOG_SOURCES) sim
wave: test
	gtkwave sim_build/$(NAME)_$(TOP).fst

.PHONY: all clean prog show test wave
