SRCDIR = .
# Streaming truncated-column variants of the 6x6 output tile (input 8x8); see README.md and
# ../stream-column.  Section copied from ../conv4x4/Makefile; PARAM and MATRICES point straight at
# data/<algorithm>/sv/ (no pack-param/ or mult-matrices/ copies here).  Simulation and synthesis run on Paxos;
# on the notebook only lint-stream-column.
CONFIG ?= bsn36
PARAM = $(SRCDIR)/data/$(CONFIG)/sv/pack_param.sv
MATRICES = $(SRCDIR)/data/$(CONFIG)/sv/mult_matrices.sv
CSA = ../csa/csa_lib.sv
MULTIP = ../multip/multip.sv
MEM = $(SRCDIR)/../mem/mem.sv

# ---------------------------------------------------------------------------
# Streaming truncated-column variants: configurable row batches and the column
# memory interface (see ../stream-column).  CONFIG selects the algorithm and
# the dataset/RTL pair; the default NUM_MULT is one Hadamard row per cycle.
#   make run-stream-column CONFIG=<algorithm> [STREAM_COLUMN_NUM_MULT=<multiple>]
STREAM_COLUMN_DATASET ?= sim-032-3-12-normal-trunc-nbits20
STREAM_COLUMN_NUM_MULT ?= $(if $(filter tcn36,$(CONFIG)),8,$(if $(filter sfc36,$(CONFIG)),10,11))
STREAM_COLUMN_NUM_MULT_PADDED = $(shell printf '%02d' $(STREAM_COLUMN_NUM_MULT))
STREAM_COLUMN_PREFETCH_COLUMNS ?= 6
STREAM_COLUMN_PREFETCH_WORDS = $(shell expr $(STREAM_COLUMN_PREFETCH_COLUMNS) \* 8)
STREAM_COLUMN_DATA_DIR = $(SRCDIR)/data/$(CONFIG)/sim/$(STREAM_COLUMN_DATASET)
STREAM_COLUMN_DATA = $(STREAM_COLUMN_DATA_DIR)/pack_data.sv
STREAM_COLUMN_SRC = $(wildcard $(SRCDIR)/conv-$(CONFIG)-*-m$(STREAM_COLUMN_NUM_MULT_PADDED)-stream*-prefetch$(STREAM_COLUMN_PREFETCH_WORDS)-*trunc-column.sv)
STREAM_COLUMN_TB = $(SRCDIR)/../stream-column/testbench_stream_column.sv
STREAM_COLUMN_OBJDIR = obj_dir/stream-column-$(CONFIG)-m$(STREAM_COLUMN_NUM_MULT)-p$(STREAM_COLUMN_PREFETCH_COLUMNS)
STREAM_COLUMN_BIN = $(STREAM_COLUMN_OBJDIR)/Vtb_stream_column
STREAM_COLUMN_FILES = $(STREAM_COLUMN_DATA) $(PARAM) $(MEM) $(CSA) $(MULTIP) $(MATRICES) $(STREAM_COLUMN_SRC) $(STREAM_COLUMN_TB)
STREAM_COLUMN_VERILATOR = verilator -j 0 -DSIMULATION --top-module tb_stream_column -GNUM_MULT=$(STREAM_COLUMN_NUM_MULT) -Wno-fatal --Mdir $(STREAM_COLUMN_OBJDIR)
STREAM_COLUMN_EXTRA_FLAGS ?=

stream-column: $(STREAM_COLUMN_BIN)

$(STREAM_COLUMN_BIN): $(STREAM_COLUMN_FILES)
	mkdir -p $(STREAM_COLUMN_OBJDIR)
	$(STREAM_COLUMN_VERILATOR) $(STREAM_COLUMN_EXTRA_FLAGS) --binary --exe $(STREAM_COLUMN_FILES) --build

run-stream-column: stream-column
	$(STREAM_COLUMN_BIN)

lint-stream-column:
	$(STREAM_COLUMN_VERILATOR) $(STREAM_COLUMN_EXTRA_FLAGS) --timing --lint-only $(STREAM_COLUMN_FILES)

clean-stream-column:
	rm -rf $(STREAM_COLUMN_OBJDIR)
