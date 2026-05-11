#===============================================================================
# Makefile for Nibble CPU Testbench
#===============================================================================

SEED      = 500
TESTCASE ?= random
TEST_FILE = test_$(TESTCASE)

VLOG      = vlog -64 -sv -mfcu +acc +cover=bcesft
VSIM      = vsim -64 -sv_seed $(SEED) -assertdebug -coverage -do "coverage save -onexit $(TESTCASE)_$(SEED).ucdb"
WORK      = work
OUTPUTDIR = coverage_report

# ----------------------------------------------------------------------
# IMPORTANT:
# TB class files are included inside nibble_cpu_tb_pkg.sv using `include.
# Do NOT compile class files separately in SRC_ALL, or you get type mismatch.
# ----------------------------------------------------------------------

SRC_BASE = \
	nibble_cpu_tb_pkg.sv \
	interfaces.sv

SRC_RTL = \
	cmd_controller.sv \
	cpu_top.sv \
	done_generator.sv \
	memory_model.sv \
	output_serializer.sv \
	serial_interface.sv \
        coverage.sv

SRC_PROG = $(TEST_FILE).sv
SRC_TOP  = tb_top.sv

SRC_ALL = $(SRC_BASE) $(SRC_RTL) $(SRC_PROG) $(SRC_TOP)

BASIC_FLAGS = +acc
RAND_FLAGS  = +acc +define+RAND

.PHONY: all comp_basic comp_rand run run_rand gui gui_rand covreport clean help

all: comp_basic

comp_basic:
	$(VLOG) $(BASIC_FLAGS) $(SRC_ALL)

comp_rand:
	$(VLOG) $(RAND_FLAGS) $(SRC_ALL)

run: comp_basic
	$(VSIM) -c work.tb_top -do "run -all; quit"

run_rand: comp_rand
	$(VSIM) -c work.tb_top -do "run -all; quit"

gui: comp_basic
	$(VSIM) work.tb_top &

gui_rand: comp_rand
	$(VSIM) work.tb_top

covreport:
	mkdir -p $(OUTPUTDIR)
	vcover -64 report -all -details -annotate -output $(OUTPUTDIR)/cover_$(SEED).rpt $(TESTCASE)_$(SEED).ucdb
	vcover report -details -annotate -du=serial_interface -output $(OUTPUTDIR)/serial_interface_uncov_$(SEED).rpt -zeros $(TESTCASE)_$(SEED).ucdb
	vcover report -details -annotate -du=cmd_controller -output $(OUTPUTDIR)/cmd_controller_uncov_$(SEED).rpt -zeros $(TESTCASE)_$(SEED).ucdb
	vcover report -details -annotate -du=output_serializer -output $(OUTPUTDIR)/output_serializer_uncov_$(SEED).rpt -zeros $(TESTCASE)_$(SEED).ucdb
	vcover report -details -annotate -du=done_generator -output $(OUTPUTDIR)/done_generator_uncov_$(SEED).rpt -zeros $(TESTCASE)_$(SEED).ucdb
	vcover report -details -annotate -du=cpu_top -output $(OUTPUTDIR)/cpu_top_uncov_$(SEED).rpt -zeros $(TESTCASE)_$(SEED).ucdb
	vcover report -annotate -hierarchical -output $(OUTPUTDIR)/cover_summary_$(SEED).rpt -zeros $(TESTCASE)_$(SEED).ucdb
	vcover report -annotate -cvg -details -output $(OUTPUTDIR)/cover_func_$(SEED).rpt -zeros $(TESTCASE)_$(SEED).ucdb

clean:
	rm -rf $(WORK) transcript vsim.wlf *.ucdb $(OUTPUTDIR)

help:
	@echo "Targets:"
	@echo "  comp_basic   - compile without +define+RAND"
	@echo "  comp_rand    - compile with +define+RAND"
	@echo "  run          - run basic in command line"
	@echo "  run_rand     - run rand in command line"
	@echo "  gui          - run basic with GUI"
	@echo "  gui_rand     - run rand with GUI"
	@echo "  covreport    - generate coverage reports"
	@echo "  clean        - remove build/sim artifacts"
