/*
   CONVOLUTION CONTROLLER - streaming fast convolution, truncated weight transform,
   column interface, a configurable integer number of Hadamard rows per cycle.

   Algorithm: bsh16   input tile 6x6   Hadamard 7x7   output tile 4x4
   Adapted from the WPN16 row-constant streaming controller for the 7-product
   bit-shift-ternary F(4,3) identity (HADAMARD_SIZE = 7, NUM_MULT = 7).  The control
   structure is unchanged; only the constant row transform, the inverse row
   transform and the geometry defaults follow the bsh16 matrices.
*/
`timescale 1ns / 1ps

module Conv
  #(
    parameter int unsigned N_CHANNEL_IN        = 3,
    parameter int unsigned N_CHANNEL_OUT       = 3,
    parameter int unsigned FEAT_INPUT_SIZE     = 32,
    parameter int unsigned FEAT_INPUT_WIDTH    = 32,
    parameter int unsigned NADDR               = 16,  // bits to p_input_addr the memory
    parameter int unsigned NBITS               = 16,
    parameter int unsigned QUANT               = 8,
    parameter int unsigned CONV_OUTPUT_SIZE    = 4,
    parameter int unsigned CONV_KERNEL_SIZE    = 3,
    parameter int unsigned CONV_INPUT_SIZE     = 6,
    parameter int unsigned HADAMARD_SIZE       = 7,
    // Number of parallel multipliers; must be a whole number of Hadamard rows.
    parameter int unsigned NUM_MULT            = 7,
    // Nearest rounding for the weight transform, products and final shift.
    parameter bit          ROUND               = 1'b1,
    // Extra fractional bits retained in the transformed weights.
    parameter int unsigned WEIGHT_FRAC_BITS    = 0,
    // Fractional bits removed by the final output shift.
    parameter int unsigned EXTRA_FRAC_BITS     = 0
  ) (
    input  logic clk,
    input  logic reset,
    input  logic p_start,
    output logic p_end,

    output logic p_input_en,                       // Enables a read operation on the input RAM
    output logic [NADDR-1:0] p_input_addr,
    input  logic [CONV_INPUT_SIZE*NBITS-1:0] p_input_data,
    input  logic p_input_valid,                    // Read-valid flag from the input RAM

    output logic p_output_en,                      // Enables access to the output RAM port
    output logic p_output_wr,                      // Write strobe for the output RAM port
    output logic [NADDR-1:0] p_output_addr,        // Address issued to the output RAM
    output logic [CONV_OUTPUT_SIZE*NBITS-1:0] p_output_data_write,  // One output column per write beat
    input  logic [CONV_OUTPUT_SIZE*NBITS-1:0] p_output_data_read,   // One output column per read beat
    input  logic p_output_valid                    // Read-valid flag from the output RAM
  );

  localparam int unsigned FIXED_NUM_MULT = NUM_MULT;
  localparam int unsigned ROWS_PER_CYCLE = FIXED_NUM_MULT / HADAMARD_SIZE;
  localparam int unsigned WEIGHT_NBITS = NBITS + WEIGHT_FRAC_BITS;
  // Products carry EXTRA_FRAC_BITS until the final output shift.
  localparam int PRODUCT_QUANT = QUANT + WEIGHT_FRAC_BITS - EXTRA_FRAC_BITS;
  // Keep shift amounts non-negative for the EXTRA_FRAC_BITS = 0 case.
  localparam int unsigned EXTRA_SHIFT = (EXTRA_FRAC_BITS == 0) ? 1 : EXTRA_FRAC_BITS;

  // Elaboration checks for the fixed geometry of this streaming variant.
  // NUM_MULT only has to be a whole number of Hadamard rows.  It does not have
  // to divide the 49 products: when it does not, the last row batch is partial.
  if ((NUM_MULT < HADAMARD_SIZE) || ((NUM_MULT % HADAMARD_SIZE) != 0)) begin: NUM_MULT_CHECK
    $error("NUM_MULT (%0d) must be a positive whole number of Hadamard rows", NUM_MULT);
  end
  if (CONV_INPUT_SIZE != CONV_OUTPUT_SIZE + CONV_KERNEL_SIZE - 1) begin: TILE_GEOMETRY_CHECK
    $error("CONV_INPUT_SIZE (%0d) must equal CONV_OUTPUT_SIZE + CONV_KERNEL_SIZE - 1", CONV_INPUT_SIZE);
  end

  function automatic int f_width_min1(input int x);
    if (x <= 1)
      f_width_min1 = 1;
    else
      f_width_min1 = $clog2(x);
  endfunction

  // Feature tile: bank index is lane*CONV_INPUT_SIZE + beat, where a beat is one
  // input-memory column transfer and a lane is one word of that beat.
  localparam int unsigned TILE_WORDS = CONV_INPUT_SIZE * CONV_INPUT_SIZE;
  // Consecutive windows share KEEP_COLUMNS columns and fetch NEW_COLUMNS new ones.
  localparam int unsigned KEEP_COLUMNS = CONV_KERNEL_SIZE - 1;
  localparam int unsigned NEW_COLUMNS = CONV_OUTPUT_SIZE;
  localparam int unsigned BEAT_COUNT_WIDTH = f_width_min1(CONV_INPUT_SIZE);

  logic [NBITS-1:0] r_input_feat[TILE_WORDS - 1:0];  // input feature register bank
  logic [NBITS-1:0] w_input_feat_next[TILE_WORDS - 1:0];  // next values for feature shift bank
  logic [NADDR-1:0] r_input_addr_feat;
  logic [NADDR-1:0] r_input_addr_kernel;
  logic [NADDR-1:0] r_input_window_next;
  logic [TILE_WORDS - 1:0] w_input_feat_en;  // write-enable per feature register
  logic w_input_feat_write_valid;
  // Prefetch bank for the NEW_COLUMNS columns of the next tile.
  localparam int unsigned PREFETCH_WORDS = NEW_COLUMNS * CONV_INPUT_SIZE;
  logic [NBITS-1:0] r_input_prefetch[PREFETCH_WORDS-1:0];
  logic r_input_prefetch_full;
  logic r_input_prefetch_active;
  logic r_input_prefetch_enabled;
  logic [NADDR-1:0] r_input_prefetch_addr;
  // Column beat index inside the prefetch bank.
  localparam int unsigned PREFETCH_PHASE_WIDTH = f_width_min1(NEW_COLUMNS);
  logic [PREFETCH_PHASE_WIDTH-1:0] r_input_prefetch_phase;
  logic w_input_prefetch_commit;
  logic r_stream_transfer_pending;
  logic w_input_feature_shift;
  logic w_input_prefetch_mode;
  logic w_input_last_window_col;
  logic w_input_last_window_acc;
  logic w_input_last_channel;
  logic w_input_last_output_channel;
  logic w_input_job_complete;
  logic w_input_read_weights;  // debug/testbench visibility of the weight-read state

  localparam WINDOW_COUNT_PER_LINE = (FEAT_INPUT_SIZE - 2 + CONV_OUTPUT_SIZE - 1) / CONV_OUTPUT_SIZE;
  localparam WINDOW_COUNT_PER_COLUMN = (FEAT_INPUT_SIZE - 2 + CONV_OUTPUT_SIZE - 1) / CONV_OUTPUT_SIZE;

  localparam WINDOW_COUNTER_WIDTH = f_width_min1((WINDOW_COUNT_PER_LINE * WINDOW_COUNT_PER_COLUMN) + 1);
  logic [WINDOW_COUNTER_WIDTH-1:0] r_input_window_counter_acc;

  localparam WINDOW_ROW_COUNTER_WIDTH = f_width_min1(WINDOW_COUNT_PER_LINE + 1);
  logic [WINDOW_ROW_COUNTER_WIDTH-1:0] r_input_window_counter_col;

  // Column beat currently written into the feature bank.
  logic [BEAT_COUNT_WIDTH-1:0] r_input_beat;

  localparam CHANNEL_INPUT_COUNTER_WIDTH = f_width_min1(N_CHANNEL_IN + 1);
  logic [CHANNEL_INPUT_COUNTER_WIDTH-1:0] r_input_channel_counter_input;

  localparam CHANNEL_OUTPUT_COUNTER_WIDTH = f_width_min1(N_CHANNEL_OUT + 1);
  logic [CHANNEL_OUTPUT_COUNTER_WIDTH-1:0] r_input_channel_counter_output;

  // REGISTER BANK FOR THE WEIGHTS ////////////////////////////////////////////
  localparam WEIGHT_CYCLES = HADAMARD_SIZE * HADAMARD_SIZE;
  // Raw spatial weights are retained for the tile. ROWS_PER_CYCLE transformed
  // rows are held in the MAC weight bank for each Hadamard batch.
  localparam int RAW_WEIGHT_WORDS = CONV_KERNEL_SIZE * CONV_KERNEL_SIZE;
  localparam int RAW_WEIGHT_COUNT_WIDTH = f_width_min1(RAW_WEIGHT_WORDS);
  localparam int RAW_WEIGHT_BASE = (N_CHANNEL_IN * FEAT_INPUT_SIZE * FEAT_INPUT_WIDTH) +
                                   (N_CHANNEL_IN * N_CHANNEL_OUT * WEIGHT_CYCLES);
  // Process ROWS_PER_CYCLE Hadamard rows in parallel per streaming cycle.
  // HADAMARD_SIZE rows may not be a multiple of ROWS_PER_CYCLE, so round up:
  // the final batch is partial and its spare lanes are driven with zero.
  localparam STREAM_CYCLES = (HADAMARD_SIZE + ROWS_PER_CYCLE - 1) / ROWS_PER_CYCLE;
  logic [(f_width_min1(STREAM_CYCLES + 1))-1:0] r_conv_multiply_count;
  // The spatial weights are retained for the complete tile. The MAC weight
  // bank holds ROWS_PER_CYCLE transformed rows for the active batch.
  logic signed [NBITS-1:0] r_weight_spatial[RAW_WEIGHT_WORDS-1:0];
  logic [WEIGHT_NBITS-1:0] r_input_weight[FIXED_NUM_MULT-1:0];
  localparam WEIGHT_ROW_COUNT_WIDTH = RAW_WEIGHT_COUNT_WIDTH;
  logic [WEIGHT_ROW_COUNT_WIDTH-1:0] r_weight_row_count;
  logic r_weight_tile_valid;
  logic [NADDR-1:0] r_input_addr_kernel_base;
  logic w_input_write_done;

  logic [NBITS-1:0] w_conv_transform [HADAMARD_SIZE*HADAMARD_SIZE-1:0];
  // One constant-row transform per Hadamard row.  Only one enable is asserted
  // per cycle by the convolution FSM; inactive rows drive zero (operand isolation).
  logic [WEIGHT_NBITS-1:0] w_weight_batch [ROWS_PER_CYCLE-1:0][HADAMARD_SIZE-1:0];
  logic [HADAMARD_SIZE-1:0] w_weight_row_enable;
  logic signed [NBITS-1:0] w_conv_product [FIXED_NUM_MULT-1:0];
  logic w_conv_end;
  logic w_conv_input_release;

  // Flattened lanes are row-major: each HADAMARD_SIZE lanes form one row.
  localparam int ROW_INDEX_WIDTH = f_width_min1(HADAMARD_SIZE);
  localparam int PRODUCT_INDEX_WIDTH = f_width_min1(WEIGHT_CYCLES);
  logic [NBITS-1:0] r_transform_feature_reg [FIXED_NUM_MULT-1:0];
  logic [ROW_INDEX_WIDTH-1:0] r_inverse_row_idx;
  // Pipeline register separating the Hadamard products from InverseRow.
  logic [NBITS-1:0] r_hadamard_product_reg [FIXED_NUM_MULT-1:0];
  logic [ROW_INDEX_WIDTH-1:0] r_hadamard_product_row_idx_reg;
  logic r_hadamard_product_valid;
  logic [PRODUCT_INDEX_WIDTH-1:0] r_transform_product_idx;
  logic [NBITS-1:0] w_inverse_partial_current [FIXED_NUM_MULT/HADAMARD_SIZE*CONV_OUTPUT_SIZE-1:0];
  logic [NBITS-1:0] w_output_acc_next [CONV_OUTPUT_SIZE*CONV_OUTPUT_SIZE-1:0];
  logic [NBITS-1:0] w_inverse_product_rows [FIXED_NUM_MULT-1:0];
  logic [NBITS-1:0] w_hadamard_product_current [FIXED_NUM_MULT-1:0];
  logic [NBITS-1:0] w_transform_feature [FIXED_NUM_MULT-1:0];

  localparam OUTPUT_RW_COUNT_MAX = CONV_OUTPUT_SIZE - 1;
  localparam OUTPUT_RW_COUNT_WIDTH = f_width_min1(CONV_OUTPUT_SIZE);
  logic [OUTPUT_RW_COUNT_WIDTH-1:0] r_output_read_count;
  logic [OUTPUT_RW_COUNT_WIDTH-1:0] r_output_write_count;
  logic [NBITS-1:0] r_output_write [CONV_OUTPUT_SIZE*CONV_OUTPUT_SIZE-1:0];
  logic [NBITS-1:0] r_output_read [CONV_OUTPUT_SIZE*CONV_OUTPUT_SIZE-1:0];
  logic [NADDR-1:0] w_output_addr;

  localparam FEAT_OUTPUT_SIZE = (FEAT_INPUT_SIZE - 2);
  // The output memory is laid out on a physical grid made of whole windows, so
  // the last window never wraps into the next row; the logical map is the
  // FEAT_OUTPUT_SIZE x FEAT_OUTPUT_SIZE corner of that grid.
  localparam OUTPUT_PHYSICAL_SIZE = WINDOW_COUNT_PER_LINE * CONV_OUTPUT_SIZE;
  logic [WINDOW_COUNTER_WIDTH-1:0] r_output_window_counter_col;
  logic [WINDOW_ROW_COUNTER_WIDTH-1:0] r_output_window_counter_row;
  logic [WINDOW_COUNTER_WIDTH-1:0] r_output_window_counter_acc;
  logic [CHANNEL_INPUT_COUNTER_WIDTH-1:0] r_output_channel_counter_input;
  logic [CHANNEL_OUTPUT_COUNTER_WIDTH-1:0] r_output_channel_counter_output;

  localparam OUTPUT_ADDR_OFFSET_WIDTH =
      f_width_min1((CONV_OUTPUT_SIZE * OUTPUT_PHYSICAL_SIZE) + CONV_OUTPUT_SIZE);
  logic [OUTPUT_ADDR_OFFSET_WIDTH-1:0] r_output_addr_offset_read;
  logic [OUTPUT_ADDR_OFFSET_WIDTH-1:0] r_output_addr_offset_write;

  localparam OUTPUT_ADDR_CHANNEL_WIDTH = f_width_min1(N_CHANNEL_OUT * OUTPUT_PHYSICAL_SIZE * OUTPUT_PHYSICAL_SIZE);
  logic [OUTPUT_ADDR_CHANNEL_WIDTH-1:0] r_output_addr_channel;

  localparam OUTPUT_ADDR_COL_WIDTH = f_width_min1(OUTPUT_PHYSICAL_SIZE);
  logic [OUTPUT_ADDR_COL_WIDTH-1:0] r_output_addr_col;

  localparam OUTPUT_ADDR_ROW_WIDTH = f_width_min1(OUTPUT_PHYSICAL_SIZE * OUTPUT_PHYSICAL_SIZE);
  logic [OUTPUT_ADDR_ROW_WIDTH-1:0] r_output_addr_row;

  logic w_output_last_window_row;
  logic w_output_last_window_col;
  logic w_output_last_channel_input;
  logic w_output_last_channel_output;
  logic w_output_job_complete;
  logic w_output_last_window_acc;


  // -------------------------------------------------------------------------
  // FSM STATES DECLARION
  // -------------------------------------------------------------------------
  // READ_WEIGHTS must keep encoding 2: the shared testbenches decode it.
  typedef enum logic [3:0] {
    WAIT_INPUT,
    ADDRESS_INPUT,
    READ_WEIGHTS,
    READ_IN,
    HOLD_WRITE,
    CONV_INPUT,
    TRANSFER,
    NEXT_ROW_INPUT
  } type_st_input;
  type_st_input st_input_current;
  type_st_input st_input_next;

  typedef enum logic [2:0] {
    WAIT_CONV,
    TRANSFORM,
    HADAMARD,
    INVERSE
  } type_st_conv;
  type_st_conv st_conv_current;
  type_st_conv st_conv_next;

  typedef enum logic [2:0] {
    WAIT_OUTPUT,
    ADDRESS_OUTPUT,
    RESET_OUTPUT,
    WRITE_OUTPUT,
    READ_OUTPUT,
    NEXT_ROW_OUTPUT
  } type_st_output;
  type_st_output st_output_current;
  type_st_output st_output_next;

  assign w_input_read_weights = (st_input_current == READ_WEIGHTS);

  // ----------------------------------------------------------------------------------------------------
  // -------  PART 1 - ADDRESS TO ACCESS THE IFMAP AND WEIGHT MEMORY ------------------------------------
  // ----------------------------------------------------------------------------------------------------

  assign p_input_en = r_input_prefetch_active ||
                      (st_input_current inside {READ_WEIGHTS, READ_IN});
  assign p_input_addr = r_input_prefetch_active
                      ? r_input_prefetch_addr
                      : (st_input_current == READ_WEIGHTS)
                      ? r_input_addr_kernel
                      : r_input_addr_feat;  // One input-column address per beat.

  // r_input_addr_feat always points at the last column already loaded for the
  // current tile.  The next window starts one column after it (TRANSFER) and
  // fetches NEW_COLUMNS columns, either directly (READ_IN) or from the prefetch
  // bank (commit), so the pointer moves NEW_COLUMNS columns per window.
  always_ff @(posedge clk or posedge reset) begin: INPUT_ADDR_POINTER_BLOCK
    if (reset) begin
      r_input_addr_feat <= '0;
      r_input_window_next <= CONV_OUTPUT_SIZE;
    end
    else if ((st_input_current == READ_IN && p_input_valid && r_input_beat != BEAT_COUNT_WIDTH'(CONV_INPUT_SIZE - 1)))
      r_input_addr_feat <= r_input_addr_feat + NADDR'(FEAT_INPUT_WIDTH);    // next column beat inside a tile load
    else if (st_input_current == HOLD_WRITE && st_input_next == CONV_INPUT && w_input_prefetch_commit)
      r_input_addr_feat <= r_input_addr_feat + NADDR'((NEW_COLUMNS - 1) * FEAT_INPUT_WIDTH);  // remaining prefetched columns
    else if (st_input_current == TRANSFER)
      r_input_addr_feat <= r_input_addr_feat + NADDR'(FEAT_INPUT_WIDTH);    // first column of the next window
    else if (st_input_current == NEXT_ROW_INPUT && !w_input_last_window_acc) begin  // when change the line, the read pointer moves 'r_input_window_next'
      r_input_addr_feat <= r_input_window_next + NADDR'(r_input_channel_counter_input * FEAT_INPUT_SIZE * FEAT_INPUT_WIDTH);  // restart for the first line
      r_input_window_next <= r_input_window_next + CONV_OUTPUT_SIZE;
    end else if (st_input_current == ADDRESS_INPUT && w_input_last_window_acc) begin
      r_input_window_next <= CONV_OUTPUT_SIZE;

      if (st_input_next != WAIT_INPUT) begin
        if (r_input_channel_counter_input == CHANNEL_INPUT_COUNTER_WIDTH'(N_CHANNEL_IN-1) ) begin               // change the IFMAP
          r_input_addr_feat <= 0;
`ifdef SIMULATION
          $display(
            "RESETANDO PARA O CANAL 0 - DEU A VOLTA NOS IFMAPS time=%0t %d (%0d) st_input_current = %s",
            $time, r_input_channel_counter_input, N_CHANNEL_IN, st_input_current.name()
          );
`endif
        end else begin
          r_input_addr_feat <= NADDR'((r_input_channel_counter_input + 1) *
                                      FEAT_INPUT_SIZE * FEAT_INPUT_WIDTH);
        end
      end
    end
  end

  always_ff @(posedge clk or posedge reset) begin: WEIGHT_ADDR_POINTER_BLOCK
    if (reset) begin
      r_input_addr_kernel <= '0;
      r_input_addr_kernel_base <= '0;
    end else if (st_input_current == WAIT_INPUT && st_input_next == ADDRESS_INPUT) begin
      // The first weight tile starts immediately after all input feature maps.
      r_input_addr_kernel <= NADDR'(RAW_WEIGHT_BASE);
      r_input_addr_kernel_base <= NADDR'(RAW_WEIGHT_BASE);
    end else if (st_input_current == ADDRESS_INPUT && st_input_next != WAIT_INPUT &&
                 !((r_input_channel_counter_input == '1) && (r_input_channel_counter_output == '0))) begin
      // Advance to the next input/output-channel weight tile.  A tile is
      // revisited for every spatial window, so keep its base address separate.
      r_input_addr_kernel_base <= r_input_addr_kernel_base + NADDR'(RAW_WEIGHT_WORDS);
      r_input_addr_kernel <= r_input_addr_kernel_base + NADDR'(RAW_WEIGHT_WORDS);
    end else if (st_input_current == HOLD_WRITE && st_input_next == READ_WEIGHTS) begin
      // Restart at the first raw-weight vector.  Each vector contains one row
      // of the 3x3 kernel.
      r_input_addr_kernel <= r_input_addr_kernel_base;
    end else if (st_input_current == READ_WEIGHTS) begin
      r_input_addr_kernel <= r_input_addr_kernel + NADDR'(CONV_KERNEL_SIZE);
    end
  end

  // ----------------------------------------------------------------------------------------------------
  // -------  PART 2 - INPUT FSM AND REGISTERS -----------------------------------------------------------
  // ----------------------------------------------------------------------------------------------------
  always_ff @(posedge clk or posedge reset) begin: INPUT_STATE_REG_BLOCK
    if (reset)
      st_input_current <= WAIT_INPUT;
    else
      st_input_current <= st_input_next;
  end

  always_comb begin: INPUT_NEXT_STATE_BLOCK
    st_input_next = st_input_current;
    priority case (st_input_current)
      WAIT_INPUT: if (p_start) st_input_next = ADDRESS_INPUT;
      ADDRESS_INPUT:
        if (w_input_job_complete) st_input_next = WAIT_INPUT;
        else st_input_next = READ_IN;
      READ_WEIGHTS:
        if (r_weight_row_count == WEIGHT_ROW_COUNT_WIDTH'(RAW_WEIGHT_WORDS - CONV_KERNEL_SIZE)) st_input_next = HOLD_WRITE;
      // Load one column beat per valid read; the last beat completes the tile.
      READ_IN: if (p_input_valid && (r_input_beat == BEAT_COUNT_WIDTH'(CONV_INPUT_SIZE - 1)))
                 st_input_next = CONV_INPUT;
      CONV_INPUT: if ((st_conv_current == WAIT_CONV) && (st_output_next != WRITE_OUTPUT))
                    st_input_next = TRANSFER;
      TRANSFER: st_input_next = HOLD_WRITE;  // p_start the convolution
      HOLD_WRITE:
        if ((st_conv_current == TRANSFORM) && !r_weight_tile_valid)
          st_input_next = READ_WEIGHTS;
        else if ((w_conv_input_release || w_conv_end) && w_input_last_window_col && w_input_write_done) st_input_next = NEXT_ROW_INPUT;
          else if (!w_input_last_window_col && w_input_write_done) begin
            // The direct path must wait for the same release boundary as the
            // legacy stream-shift.  Otherwise READ_IN overwrites a column
            // before it can be copied into the shared leftmost columns.
            if (!w_input_prefetch_mode && !w_conv_input_release)
              st_input_next = HOLD_WRITE;
            else if (w_input_prefetch_mode && r_input_prefetch_full && w_input_prefetch_commit)
              st_input_next = CONV_INPUT;
            else if (w_input_prefetch_mode)
              st_input_next = HOLD_WRITE;
            else
              st_input_next = READ_IN;
          end
        else st_input_next = HOLD_WRITE;
      NEXT_ROW_INPUT:
        if (w_input_last_window_acc) st_input_next = ADDRESS_INPUT;
        else st_input_next = READ_IN;
      default: st_input_next = WAIT_INPUT;
    endcase
  end

  assign w_input_write_done = r_output_write_count == 0 || r_output_write_count == OUTPUT_RW_COUNT_MAX;  // compare to zero for the first write test or the last value in the next convolutions

  assign w_input_last_window_col = (r_input_window_counter_col == WINDOW_ROW_COUNTER_WIDTH'(WINDOW_COUNT_PER_LINE));
  assign w_input_last_window_acc = (r_input_window_counter_acc == WINDOW_COUNTER_WIDTH'(WINDOW_COUNT_PER_LINE * WINDOW_COUNT_PER_COLUMN));
  assign w_input_last_channel =
      (r_input_channel_counter_input == CHANNEL_INPUT_COUNTER_WIDTH'(N_CHANNEL_IN - 1));
  assign w_input_last_output_channel =
      (r_input_channel_counter_output == CHANNEL_OUTPUT_COUNTER_WIDTH'(N_CHANNEL_OUT - 1));
  // ADDRESS_INPUT is reached after the final spatial window of each input
  // channel. Stop at the boundary after the final input/output-channel pair,
  // instead of incrementing the output counter and launching an unused tile.
  assign w_input_job_complete = w_input_last_channel && w_input_last_output_channel;
  assign w_output_job_complete = w_output_last_channel_input &&
                                 w_output_last_channel_output &&
                                 w_output_last_window_acc;

  assign w_input_prefetch_mode = r_input_prefetch_enabled;

  // STREAM_FREEZE lifetime policy: the current feature tile remains stable
  // until the last transform row has been consumed by the Hadamard stage.
  assign w_conv_input_release =
                                (st_conv_current == INVERSE) ||
                                ((st_conv_current == HADAMARD) &&
                                 (r_conv_multiply_count == $bits(r_conv_multiply_count)'(STREAM_CYCLES - 1)));

  // The next tile may replace the current feature bank only after the
  // convolution has consumed its final Hadamard row.
  assign w_input_prefetch_commit = r_input_prefetch_full &&
                                   (w_conv_input_release || w_conv_end ||
                                    ((st_conv_current == WAIT_CONV) &&
                                     (st_output_current inside {RESET_OUTPUT, READ_OUTPUT}))) &&
                                   w_input_write_done;

  // When no prefetch is available (the first tile and the right edge), retain
  // the stream-freeze shift: the KEEP_COLUMNS rightmost columns of the current
  // tile become the leftmost columns of the next tile.
  assign w_input_feature_shift = r_stream_transfer_pending && w_conv_input_release;

  assign p_end = (st_output_current == WRITE_OUTPUT) &&
                 (r_output_write_count == OUTPUT_RW_COUNT_WIDTH'(OUTPUT_RW_COUNT_MAX)) &&
                 w_output_job_complete;  // Signal completion only after the final output write.

  // -------------------------------------------------------------------------
  // READING REGISTER BANK
  // -------------------------------------------------------------------------

  // SET OF CONTROL REGISTERS:
  // r_input_channel_counter_input: number of the current IFMAP channel being read
  // r_input_channel_counter_output: number of the current OFMAP channel being processed
  // r_input_window_counter_acc: number of convolutions in a given IFMAP channel
  // r_input_window_counter_col :  number of horizontal convolutions in a given IFMAP channel - detect the last line
  // r_weight_row_count:          raw spatial words read for the active weight tile
  // r_input_beat:                column beat written by READ_IN
  always_ff @(posedge clk or posedge reset) begin: INPUT_CONTROL_COUNTERS_BLOCK
    if (reset) begin
      r_weight_row_count            <= '0;
      r_weight_tile_valid           <= 1'b0;
      r_input_window_counter_acc     <= 0;
      r_input_window_counter_col     <= 0;
      r_input_channel_counter_input  <= '1;  // p_start with all bits in '1' - IFchannel must be {0,1,2}
      r_input_channel_counter_output <= 0;
      r_input_beat                   <= '0;
    end else begin
      if (st_input_current == ADDRESS_INPUT) begin
        if (!w_input_job_complete) begin
          if (r_input_channel_counter_input == CHANNEL_INPUT_COUNTER_WIDTH'(N_CHANNEL_IN - 1)) begin
            r_input_channel_counter_input  <= '0;
            r_input_channel_counter_output <= r_input_channel_counter_output + 1;
          end else begin
            r_input_channel_counter_input <= r_input_channel_counter_input + 1;
          end
        end
        r_input_window_counter_acc <= 0;  // reset counters
        r_input_window_counter_col <= 0;
      end

      if (st_input_current == NEXT_ROW_INPUT) begin
        r_input_window_counter_col <= 0;
      end

      if (st_input_current == TRANSFER) begin
        r_input_window_counter_acc <= r_input_window_counter_acc + 1;
        r_input_window_counter_col <= r_input_window_counter_col + 1;
      end

      // A full tile load starts at beat 0; the direct path after a shift only
      // loads the new columns, which start right after the KEEP_COLUMNS shared ones.
      if (st_input_current == ADDRESS_INPUT || st_input_current == NEXT_ROW_INPUT)
        r_input_beat <= '0;
      else if (st_input_current == HOLD_WRITE && st_input_next == READ_IN)
        r_input_beat <= BEAT_COUNT_WIDTH'(KEEP_COLUMNS);
      else if (st_input_current == READ_IN && p_input_valid) begin
        if (r_input_beat == BEAT_COUNT_WIDTH'(CONV_INPUT_SIZE - 1))
          r_input_beat <= '0;
        else
          r_input_beat <= r_input_beat + 1'b1;
      end

      if (st_input_current == ADDRESS_INPUT)
        r_weight_tile_valid <= 1'b0;
      else if (st_input_current == HOLD_WRITE && st_input_next == READ_WEIGHTS)
        r_weight_row_count <= '0;
      else if (st_input_current == READ_WEIGHTS && p_input_valid) begin
        if (r_weight_row_count != WEIGHT_ROW_COUNT_WIDTH'(RAW_WEIGHT_WORDS - CONV_KERNEL_SIZE))
          r_weight_row_count <= r_weight_row_count + WEIGHT_ROW_COUNT_WIDTH'(CONV_KERNEL_SIZE);
        else begin
          r_weight_tile_valid <= 1'b1;
        end
      end
    end
  end

  // -------------------------------------------------------------------------
  // FEATURE BANK NEXT-VALUE AND WRITE-ENABLE LOGIC
  // -------------------------------------------------------------------------
  always_comb begin: INPUT_SHIFT_DATA_BLOCK
    for (int unsigned i = 0; i < TILE_WORDS; i++)
      w_input_feat_next[i] = p_input_data[0 +: NBITS];

    // Direct column load: lane l of the beat goes to bank word l*IN + beat.
    if (st_input_current == READ_IN) begin
      for (int unsigned lane = 0; lane < CONV_INPUT_SIZE; lane++)
        w_input_feat_next[lane * CONV_INPUT_SIZE + int'(r_input_beat)] = p_input_data[lane*NBITS +: NBITS];
    end

    // Stream shift: the KEEP_COLUMNS rightmost columns become the leftmost ones.
    if (w_input_feature_shift) begin
      for (int unsigned lane = 0; lane < CONV_INPUT_SIZE; lane++)
        for (int unsigned c = 0; c < KEEP_COLUMNS; c++)
          w_input_feat_next[lane * CONV_INPUT_SIZE + c] =
              r_input_feat[lane * CONV_INPUT_SIZE + (CONV_INPUT_SIZE - KEEP_COLUMNS) + c];
    end

    // Prefetch commit: shift plus the NEW_COLUMNS prefetched columns.
    if (w_input_prefetch_commit) begin
      for (int unsigned lane = 0; lane < CONV_INPUT_SIZE; lane++) begin
        for (int unsigned c = 0; c < KEEP_COLUMNS; c++)
          w_input_feat_next[lane * CONV_INPUT_SIZE + c] =
              r_input_feat[lane * CONV_INPUT_SIZE + (CONV_INPUT_SIZE - KEEP_COLUMNS) + c];
        for (int unsigned k = 0; k < NEW_COLUMNS; k++)
          w_input_feat_next[lane * CONV_INPUT_SIZE + KEEP_COLUMNS + k] =
              r_input_prefetch[k * CONV_INPUT_SIZE + lane];
      end
    end

  end

  always_comb begin: INPUT_SHIFT_WE_BLOCK  // 'w_input_feat_en' to write into the register bank r_input_feat
    w_input_feat_en = '0;
    if (w_input_prefetch_commit) begin
      w_input_feat_en = '1;
    end else begin
      if (w_input_feature_shift) begin
        for (int unsigned lane = 0; lane < CONV_INPUT_SIZE; lane++)
          for (int unsigned c = 0; c < KEEP_COLUMNS; c++)
            w_input_feat_en[lane * CONV_INPUT_SIZE + c] = 1'b1;
      end
      // The load of a new column happens on a valid beat, after the shift has
      // already copied the shared columns (the shift precedes the first beat).
      if (st_input_current == READ_IN && p_input_valid) begin
        for (int unsigned lane = 0; lane < CONV_INPUT_SIZE; lane++)
          w_input_feat_en[lane * CONV_INPUT_SIZE + int'(r_input_beat)] = 1'b1;
      end
    end
  end

  assign w_input_feat_write_valid = w_input_prefetch_commit || w_input_feature_shift || p_input_valid;

  always_ff @(posedge clk or posedge reset) begin: STREAM_TRANSFER_PENDING_BLOCK
    if (reset)
      r_stream_transfer_pending <= 1'b0;
    else if (st_input_current == TRANSFER)
      r_stream_transfer_pending <= 1'b1;
    else if (w_input_feature_shift)
      r_stream_transfer_pending <= 1'b0;
  end

  always_ff @(posedge clk or posedge reset) begin: INPUT_PREFETCH_BUFFER_BLOCK
    if (reset) begin
      r_input_prefetch <= '{default: '0};
      r_input_prefetch_full <= 1'b0;
      r_input_prefetch_active <= 1'b0;
      r_input_prefetch_enabled <= 1'b0;
      r_input_prefetch_addr <= '0;
      r_input_prefetch_phase <= '0;
    end else begin
      // Issue the first new-column read one cycle before TRANSFORM.  The
      // main tile remains untouched until commit.
      // The row-constant variant loads its nine spatial weights after the
      // first input tile.  Do not let the prefetch port steal those reads;
      // start overlapping only once the weight tile is cached.  CONV_INPUT may
      // last several cycles, so issue the prefetch only once per tile.
      if (st_input_current == CONV_INPUT && r_weight_tile_valid &&
          !r_input_prefetch_active && !r_input_prefetch_full &&
          (r_input_window_counter_col < WINDOW_ROW_COUNTER_WIDTH'(WINDOW_COUNT_PER_LINE - 1))) begin
        r_input_prefetch_active <= 1'b1;
        r_input_prefetch_addr <= r_input_addr_feat + NADDR'(FEAT_INPUT_WIDTH);
        r_input_prefetch_phase <= '0;
        r_input_prefetch_full <= 1'b0;
      end else if (r_input_prefetch_active && p_input_valid) begin
        for (int unsigned lane = 0; lane < CONV_INPUT_SIZE; lane++)
          r_input_prefetch[(int'(r_input_prefetch_phase) * CONV_INPUT_SIZE) + lane] <=
              p_input_data[lane*NBITS +: NBITS];
        r_input_prefetch_addr <= r_input_prefetch_addr + NADDR'(FEAT_INPUT_WIDTH);  // next column beat
        if (r_input_prefetch_phase == (NEW_COLUMNS - 1)) begin
          r_input_prefetch_active <= 1'b0;
          r_input_prefetch_full <= 1'b1;
        end else begin
          r_input_prefetch_phase <= r_input_prefetch_phase + 1'b1;
        end
      end
      if (st_input_current == NEXT_ROW_INPUT || st_input_current == ADDRESS_INPUT) begin
        r_input_prefetch_active <= 1'b0;
        r_input_prefetch_full <= 1'b0;
      end
      if (st_input_current == ADDRESS_INPUT || st_input_current == NEXT_ROW_INPUT)
        r_input_prefetch_enabled <= 1'b0;
      else if (st_input_current == CONV_INPUT && st_conv_current == WAIT_CONV)
        r_input_prefetch_enabled <= r_weight_tile_valid &&
                                    (r_input_window_counter_col < WINDOW_ROW_COUNTER_WIDTH'(WINDOW_COUNT_PER_LINE - 1));
      if (w_input_prefetch_commit)
        r_input_prefetch_full <= 1'b0;
    end
  end

  always_ff @(posedge clk or posedge reset) begin: INPUT_FEATURE_REG_BLOCK  // initializes and write into the register bank and convolution register bank
    if (reset) begin
      for (int unsigned i = 0; i < TILE_WORDS; i++)
        r_input_feat[i] <= '0;
    end else begin
      for (int unsigned i = 0; i < TILE_WORDS; i++)
        if (w_input_feat_en[i] && w_input_feat_write_valid) r_input_feat[i] <= w_input_feat_next[i];
    end
  end

  always_ff @(posedge clk or posedge reset) begin: WEIGHT_REG_BLOCK
    if (reset) begin
      for (int unsigned i = 0; i < RAW_WEIGHT_WORDS; i++)
        r_weight_spatial[i] <= '0;
    end
    else if (st_input_current == READ_WEIGHTS && p_input_valid) begin
      for (int unsigned lane = 0; lane < CONV_KERNEL_SIZE; lane++)
        r_weight_spatial[r_weight_row_count + WEIGHT_ROW_COUNT_WIDTH'(lane)] <=
            $signed(p_input_data[lane*NBITS +: NBITS]);
    end
  end

  // ----------------------------------------------------------------------------------------------------
  // -------  PART 3 - CONVOLUTION CONTROL AND CONVOLUTION MODULES --------------------------------------
  // ----------------------------------------------------------------------------------------------------
  always_ff @(posedge clk or posedge reset) begin: CONV_STATE_REG_BLOCK
    if (reset)
      st_conv_current <= WAIT_CONV;
    else
      st_conv_current <= st_conv_next;
  end

  always_comb begin: CONV_NEXT_STATE_BLOCK
    st_conv_next = st_conv_current;  // default prevents latch inference
    priority case (st_conv_current)
      WAIT_CONV: begin
        if ((st_input_current == CONV_INPUT) && (st_output_next != WRITE_OUTPUT)) begin
          st_conv_next = TRANSFORM;  // starts the convolution after moving data to the convolution register bank
        end
      end
      TRANSFORM:
        // The first tile remains here while the nine raw weights are read.
        // For subsequent windows the cached tile is already valid, so the
        // first transformed row is consumed on the next cycle.
        if (r_weight_tile_valid)
          st_conv_next = HADAMARD;
      HADAMARD: begin
        if (r_conv_multiply_count == $bits(r_conv_multiply_count)'(STREAM_CYCLES - 1)) begin
          st_conv_next = INVERSE;
        end else
          st_conv_next = HADAMARD;
      end
      INVERSE:
        st_conv_next = WAIT_CONV;
      default: st_conv_next = WAIT_CONV;
    endcase
  end

  // -------------------------------------------------------------------------
  // CONVOLUTION REGISTER BANK AND CONVOLUTION REGISTERS:  w_conv_end  -- r_conv_multiply_count
  // -------------------------------------------------------------------------
  always_ff @(posedge clk or posedge reset) begin: CONV_END_FLAG_BLOCK
    if (reset)
      w_conv_end <= 0;
    else begin
      if (st_conv_current == INVERSE)
        w_conv_end <= 1;
      else if (st_output_current == WRITE_OUTPUT)
        w_conv_end <= 0;
    end
  end

  always_ff @(posedge clk or posedge reset) begin: CONV_MULTIPLY_COUNTER_BLOCK
    if (reset)
      r_conv_multiply_count <= 0;
    else begin
      if (st_conv_current == TRANSFORM)
          r_conv_multiply_count <= 0;
      else if (st_conv_current == HADAMARD)
        r_conv_multiply_count <= r_conv_multiply_count + 1;
    end
  end

  // Register transformed features before Hadamard and register Hadamard
  // products before the inverse. Each product batch contains ROWS_PER_CYCLE
  // adjacent Hadamard rows, aligned by its first row index.
  always_ff @(posedge clk or posedge reset) begin: STREAMING_DATAPATH_BLOCK
    if (reset) begin
      r_transform_feature_reg <= '{default: '0};
      r_hadamard_product_reg <= '{default: '0};
      r_hadamard_product_row_idx_reg <= '0;
      r_hadamard_product_valid <= 1'b0;
      r_input_weight          <= '{default: '0};
      // The output-write bank also carries the streaming accumulation state.
      // Sharing this bank removes the duplicate accumulator bank.
      r_output_write              <= '{default: '0};
      r_inverse_row_idx <= '0;
      r_transform_product_idx <= '0;
    end else begin
      unique case (st_conv_current)
        TRANSFORM: begin
          // Lanes whose flat product index falls outside the 49-entry transform
          // are outside the tile; drive them with zero instead of reading past
          // w_conv_transform (only possible when NUM_MULT > HADAMARD_SIZE^2).
          for (int unsigned lane = 0; lane < FIXED_NUM_MULT; lane++) begin
            if (lane < WEIGHT_CYCLES)
              r_transform_feature_reg[lane] <= w_conv_transform[lane];
            else
              r_transform_feature_reg[lane] <= '0;
          end
          // Capture the first transformed weight batch after the raw spatial
          // tile is complete. TRANSFORM is held during the first weight read.
          // A lane above the last Hadamard row is a spare lane of a partial
          // batch and must not index w_weight_row.
          if (r_weight_tile_valid)
            for (int unsigned lane = 0; lane < FIXED_NUM_MULT; lane++) begin
              if ((lane / HADAMARD_SIZE) < HADAMARD_SIZE)
                r_input_weight[lane] <= w_weight_batch[lane / HADAMARD_SIZE][lane % HADAMARD_SIZE];
              else
                r_input_weight[lane] <= '0;
            end
          r_hadamard_product_valid <= 1'b0;
          r_output_write              <= '{default: '0};
          r_inverse_row_idx     <= '0;
          r_transform_product_idx <= '0;
        end
        HADAMARD: begin
          r_transform_product_idx <= r_transform_product_idx + PRODUCT_INDEX_WIDTH'(FIXED_NUM_MULT);
          // Advance the feature batch while a whole NUM_MULT-wide batch still
          // fits in the 49-entry transform.  The int cast keeps the comparison
          // correct when NUM_MULT is not a divisor of WEIGHT_CYCLES.
          if ((int'(r_transform_product_idx) + int'(FIXED_NUM_MULT)) < int'(WEIGHT_CYCLES)) begin
            for (int unsigned lane = 0; lane < FIXED_NUM_MULT; lane++) begin
              // The last batch can be partial: lanes whose flat index reaches
              // past the transform hold zero so the product is zero too.
              if ((int'(r_transform_product_idx) + int'(FIXED_NUM_MULT) + int'(lane)) < int'(WEIGHT_CYCLES))
                r_transform_feature_reg[lane] <=
                    w_conv_transform[int'(r_transform_product_idx) + int'(FIXED_NUM_MULT) + int'(lane)];
              else
                r_transform_feature_reg[lane] <= '0;
            end
          end
          // Capture the next transformed row batch at the same pipeline
          // boundary used by the feature transform. Current weights remain
          // active through this edge; the next batch is used in the next cycle.
          if (r_conv_multiply_count < $bits(r_conv_multiply_count)'(STREAM_CYCLES - 1)) begin
            for (int unsigned lane = 0; lane < FIXED_NUM_MULT; lane++) begin
              // Rows past the last Hadamard row belong to the partial batch;
              // zero weight keeps them out of the inverse accumulation and
              // keeps w_weight_row inside its bounds.
              if ((((int'(r_conv_multiply_count) + 1) * int'(ROWS_PER_CYCLE)) +
                   int'(lane / HADAMARD_SIZE)) < int'(HADAMARD_SIZE))
                r_input_weight[lane] <=
                    w_weight_batch[lane / HADAMARD_SIZE][lane % HADAMARD_SIZE];
              else
                r_input_weight[lane] <= '0;
            end
          end
          // Register the current Hadamard products. InverseRow consumes this
          // bank during the following cycle, while the next product row runs.
          for (int unsigned lane = 0; lane < FIXED_NUM_MULT; lane++)
            r_hadamard_product_reg[lane] <= w_hadamard_product_current[lane];
          r_hadamard_product_row_idx_reg <= r_inverse_row_idx;
          r_hadamard_product_valid <= 1'b1;
          if (r_hadamard_product_valid)
            r_output_write <= w_output_acc_next;
          r_inverse_row_idx <= r_inverse_row_idx + ROW_INDEX_WIDTH'(ROWS_PER_CYCLE);
        end
        INVERSE: begin
          if (r_hadamard_product_valid)
            r_output_write <= w_output_acc_next;
          r_hadamard_product_valid <= 1'b0;
        end
        default: begin end
      endcase
    end
  end

  // Instance of the feature transform "C".
  Transform #(
    .NBITS(NBITS),
    .CONV_OUTPUT_SIZE(CONV_OUTPUT_SIZE),
    .CONV_INPUT_SIZE(CONV_INPUT_SIZE),
    .HADAMARD_SIZE(HADAMARD_SIZE)
  ) trf (
      .pin (r_input_feat),
      .pout(w_conv_transform)
  );

  // Enable the constant weight-transform rows required by the active batch:
  // the first batch in TRANSFORM, then the next batch during each HADAMARD cycle.
  always_comb begin: WEIGHT_ROW_ENABLE_BLOCK
    int unsigned next_row_base;
    next_row_base = 0;
    w_weight_row_enable = '0;
    if ((st_conv_current == TRANSFORM) && r_weight_tile_valid) begin
      for (int unsigned row = 0; row < ROWS_PER_CYCLE; row++)
        if (row < HADAMARD_SIZE)
          w_weight_row_enable[row] = 1'b1;
    end else if ((st_conv_current == HADAMARD) &&
                 (r_conv_multiply_count < $bits(r_conv_multiply_count)'(STREAM_CYCLES - 1))) begin
      next_row_base = (int'(r_conv_multiply_count) + 1) * ROWS_PER_CYCLE;
      for (int unsigned row = 0; row < ROWS_PER_CYCLE; row++)
        // The final batch can be partial: do not enable a row past the tile.
        if ((next_row_base + row) < HADAMARD_SIZE)
          w_weight_row_enable[next_row_base + row] = 1'b1;
    end
  end

  // Each instance contains only one constant row of the weight transform.
  // Only the row needed by the next Hadamard cycle is enabled.
  for (genvar group = 0; group < ROWS_PER_CYCLE; group++) begin: WEIGHT_TRANSFORM_ROWS
    WeightTransformSubexpression #(.NBITS(NBITS), .WEIGHT_FRAC_BITS(WEIGHT_FRAC_BITS),
                             .GROUP(group), .GROUPS(ROWS_PER_CYCLE), .ROUND(ROUND)) weight_trf (
      .pin(r_weight_spatial), .enable(w_weight_row_enable), .pout(w_weight_batch[group]));
  end

  for (genvar lane = 0; lane < FIXED_NUM_MULT; lane++) begin: MAC_LANES
    assign w_transform_feature[lane] = r_transform_feature_reg[lane];
    assign w_hadamard_product_current[lane] = w_conv_product[lane];
    assign w_inverse_product_rows[lane] = r_hadamard_product_reg[lane];
    MultipBooth4FeatureSE #(.QUANT(PRODUCT_QUANT), .NBITS(NBITS),
                       .WEIGHT_NBITS(WEIGHT_NBITS), .ROUND(ROUND)) multip(
      .feature(w_transform_feature[lane]), .weight(r_input_weight[lane]), .product(w_conv_product[lane]));
  end
  for (genvar group = 0; group < ROWS_PER_CYCLE; group++) begin: INVERSE_ROW_BATCH
    logic [NBITS-1:0] inverse_input_row [HADAMARD_SIZE-1:0];
    logic [NBITS-1:0] inverse_partial [CONV_OUTPUT_SIZE-1:0];
    for (genvar column = 0; column < HADAMARD_SIZE; column++) begin: INVERSE_ROW_COLUMN
      assign inverse_input_row[column] =
          w_inverse_product_rows[group * HADAMARD_SIZE + column];
    end
    InverseRow #(.NBITS(NBITS)) inverse_row(
      .inverse_input_row(inverse_input_row), .inverse_partial(inverse_partial));
    for (genvar output_column = 0; output_column < CONV_OUTPUT_SIZE; output_column++) begin: INVERSE_PARTIAL_FLATTEN
      assign w_inverse_partial_current[group * CONV_OUTPUT_SIZE + output_column] =
          inverse_partial[output_column];
    end
  end
  InverseRowAccumulate #(.NBITS(NBITS), .ROWS_PER_CYCLE(ROWS_PER_CYCLE)) inverse_row_acc(
    .inverse_row_idx(r_hadamard_product_row_idx_reg),
    .accumulator_in(r_output_write), .inverse_partial(w_inverse_partial_current),
    .accumulator_out(w_output_acc_next));
  // ----------------------------------------------------------------------------------------------------
  // -------  PART 4 - OUTPUT FSM AND READ/WRITE COUNTER -------------------------------------------------
  // ----------------------------------------------------------------------------------------------------

  always_ff @(posedge clk or posedge reset) begin: OUTPUT_STATE_REG_BLOCK
    if (reset) st_output_current <= WAIT_OUTPUT;
    else st_output_current <= st_output_next;
  end

  always_comb begin: OUTPUT_NEXT_STATE_BLOCK
    st_output_next = st_output_current;  // default
    priority case (st_output_current)
      WAIT_OUTPUT:
        if (st_input_current == ADDRESS_INPUT)
          st_output_next = RESET_OUTPUT;
      RESET_OUTPUT:
        if (w_conv_end)
          st_output_next = (r_output_channel_counter_input > 0) ? READ_OUTPUT : WRITE_OUTPUT;
      READ_OUTPUT:
        if (w_conv_end && r_output_read_count == OUTPUT_RW_COUNT_WIDTH'(OUTPUT_RW_COUNT_MAX))
          st_output_next = WRITE_OUTPUT;
      WRITE_OUTPUT:
        if (r_output_write_count == OUTPUT_RW_COUNT_WIDTH'(OUTPUT_RW_COUNT_MAX)) begin
          if (((r_output_channel_counter_input) > 0) && !w_output_last_window_row)
            st_output_next = READ_OUTPUT;      // accumulate next input channel
          else if ((r_output_channel_counter_input) == 0 && !w_output_last_window_row)
            st_output_next = RESET_OUTPUT;     // next window, same output channel
          else if (w_output_job_complete)
            st_output_next = WAIT_OUTPUT;      // global termination from input traversal
          else if (w_output_last_window_row)
            st_output_next = NEXT_ROW_OUTPUT;   // change output channel only
        end
      NEXT_ROW_OUTPUT:
      // I need to use r_input_channel_counter because output version have delay
        if (w_output_last_window_col)
          st_output_next = ADDRESS_OUTPUT;      // accumulate next input channel
        else if ((r_input_channel_counter_input) == 0)
          st_output_next = RESET_OUTPUT;     // next window, same output channel
        else if ((r_input_channel_counter_input) > 0)
          st_output_next = READ_OUTPUT;      // accumulate next input channel
      ADDRESS_OUTPUT:
        if ((r_input_channel_counter_input) == 0)
            st_output_next = RESET_OUTPUT;     // next window, same output channel
          else if ((r_input_channel_counter_input) > 0)
            st_output_next = READ_OUTPUT;      // accumulate next input channel
      default:
        st_output_next = WAIT_OUTPUT;
    endcase
  end

  assign w_output_last_channel_input = (r_output_channel_counter_input == CHANNEL_INPUT_COUNTER_WIDTH'(N_CHANNEL_IN - 1));
  assign w_output_last_channel_output = (r_output_channel_counter_output == CHANNEL_OUTPUT_COUNTER_WIDTH'(N_CHANNEL_OUT - 1));

  assign w_output_last_window_col = (r_output_window_counter_col == WINDOW_COUNTER_WIDTH'(WINDOW_COUNT_PER_COLUMN - 1));
  assign w_output_last_window_row = (r_output_window_counter_row == WINDOW_ROW_COUNTER_WIDTH'(WINDOW_COUNT_PER_LINE - 1));
  assign w_output_last_window_acc = (r_output_window_counter_acc == $bits(r_output_window_counter_acc)'((WINDOW_COUNT_PER_LINE * WINDOW_COUNT_PER_COLUMN) - 1));

  always_ff @(posedge clk or posedge reset) begin: OUTPUT_CONTROL_COUNTERS_BLOCK
    if (reset) begin
      r_output_channel_counter_input  <= '0;
      r_output_channel_counter_output <= '0;
    end else if (st_output_current == ADDRESS_OUTPUT) begin
      if (w_output_last_channel_input)  begin
        r_output_channel_counter_input <= '0;
        r_output_channel_counter_output <= r_output_channel_counter_output + 1'b1;
      end else
        r_output_channel_counter_input <= r_output_channel_counter_input + 1'b1;
    end
  end

  always_ff @(posedge clk or posedge reset) begin: OUTPUT_WINDOW_COUNTERS_BLOCK
    if (reset) begin
      r_output_window_counter_acc <= '0;
      r_output_window_counter_col <= '0;
      r_output_window_counter_row <= '0;
    end else if (st_output_current == WRITE_OUTPUT && r_output_write_count == OUTPUT_RW_COUNT_WIDTH'(OUTPUT_RW_COUNT_MAX)) begin
      // Advance window only after accumulating all input channels for this output window.
      r_output_window_counter_acc <= r_output_window_counter_acc + 1'b1;
      r_output_window_counter_row <= r_output_window_counter_row + 1'b1;
    end else if (st_output_current == NEXT_ROW_OUTPUT) begin
      r_output_window_counter_col <= r_output_window_counter_col + 1'b1;
      r_output_window_counter_row <= 0;
    end else if (st_output_current == ADDRESS_OUTPUT) begin
      // New output channel starts from first window
      r_output_window_counter_acc <= '0;
      r_output_window_counter_col <= '0;
      r_output_window_counter_row <= '0;
    end
  end

  // -------------------------------------------------------------------------
  // WRITE REGISTERS - r_output_read_count e r_output_write_count
  // -------------------------------------------------------------------------
  always_ff @(posedge clk or posedge reset) begin: OUTPUT_RW_COUNTER_BLOCK
    if (reset) begin
      r_output_read_count  <= 0;
      r_output_write_count <= 0;
    end else begin
      if (st_output_current == WRITE_OUTPUT) begin
        r_output_read_count <= 0;
        if (r_output_write_count < OUTPUT_RW_COUNT_WIDTH'(OUTPUT_RW_COUNT_MAX))
          r_output_write_count <= r_output_write_count + 1;
        else
          r_output_write_count <= OUTPUT_RW_COUNT_WIDTH'(OUTPUT_RW_COUNT_MAX);
      end else if (st_output_current == RESET_OUTPUT || st_output_current == READ_OUTPUT) begin
        r_output_write_count <= 0;
        if (p_output_valid) begin
          if (r_output_read_count < OUTPUT_RW_COUNT_WIDTH'(OUTPUT_RW_COUNT_MAX))
            r_output_read_count <= r_output_read_count + 1;
          else
            r_output_read_count <= OUTPUT_RW_COUNT_WIDTH'(OUTPUT_RW_COUNT_MAX);
        end
      end
    end
  end

  always_ff @(posedge clk or posedge reset) begin: OUTPUT_DATA_BLOCK
    if (reset) begin
      r_output_read <= '{default: '0};
    end else begin
      if (st_output_current == RESET_OUTPUT) begin
        r_output_read <= '{default: '0};
      end else if ((st_output_current == READ_OUTPUT) && p_output_valid) begin
        for (int unsigned lane = 0; lane < CONV_OUTPUT_SIZE; lane++)
          r_output_read[(r_output_read_count * CONV_OUTPUT_SIZE) + lane] <=
              p_output_data_read[lane*NBITS +: NBITS];
      end
    end
  end

  always_ff @(posedge clk or posedge reset) begin: OUTPUT_ADDR_POINTER_BLOCK
    if (reset) begin
      r_output_addr_channel <= '0;
      r_output_addr_col <= '0;
      r_output_addr_row <= '0;
    end else begin
      // Address generation for output map (row-major physical grid):
      // - slide window every completed WRITE_OUTPUT window
      // - when one input-channel pass finishes, restart window scan at channel base
      // - when last input channel finishes, advance to next output channel base
      if (st_output_current == WRITE_OUTPUT && r_output_write_count == OUTPUT_RW_COUNT_WIDTH'(OUTPUT_RW_COUNT_MAX)) begin
        if (w_output_last_window_acc) begin
          r_output_addr_col <= '0;
          r_output_addr_row <= '0;
          if (w_output_last_channel_input && !w_output_last_channel_output)
            r_output_addr_channel <= r_output_addr_channel + OUTPUT_ADDR_CHANNEL_WIDTH'(OUTPUT_PHYSICAL_SIZE * OUTPUT_PHYSICAL_SIZE);
        end else if (w_output_last_window_row) begin
          r_output_addr_row <= '0;
          if (w_output_last_window_col)
            r_output_addr_col <= '0;
          else
            r_output_addr_col <= r_output_addr_col + OUTPUT_ADDR_COL_WIDTH'(CONV_OUTPUT_SIZE);
        end else begin
          r_output_addr_row <= r_output_addr_row + OUTPUT_ADDR_ROW_WIDTH'(OUTPUT_PHYSICAL_SIZE * CONV_OUTPUT_SIZE);
        end
      end
      if (st_output_current == ADDRESS_OUTPUT) begin
        // New channel starts at first window position.
        r_output_addr_col <= '0;
        r_output_addr_row <= '0;
      end
    end
  end

  always_ff @(posedge clk or posedge reset) begin: OUTPUT_ADDR_OFFSET_BLOCK
    if (reset) begin
      r_output_addr_offset_read <= '0;
      r_output_addr_offset_write <= '0;
    end else begin
      if (st_output_current != READ_OUTPUT) begin
        r_output_addr_offset_read <= '0;
      end else begin
        // Prepare offset for next READ cycle without lookup table.
        if (r_output_read_count == OUTPUT_RW_COUNT_WIDTH'(OUTPUT_RW_COUNT_MAX))
          r_output_addr_offset_read <= r_output_addr_offset_read;
        else
        r_output_addr_offset_read <= r_output_addr_offset_read + OUTPUT_ADDR_OFFSET_WIDTH'(1);
      end

      if (st_output_current != WRITE_OUTPUT) begin
        r_output_addr_offset_write <= '0;
      end else begin
        // Prepare offset for next WRITE cycle without lookup table.
        if (r_output_write_count == OUTPUT_RW_COUNT_WIDTH'(OUTPUT_RW_COUNT_MAX))
          r_output_addr_offset_write <= r_output_addr_offset_write;
        else
        r_output_addr_offset_write <= r_output_addr_offset_write + OUTPUT_ADDR_OFFSET_WIDTH'(1);
      end
    end
  end

  assign w_output_addr = NADDR'(r_output_addr_channel) + NADDR'(r_output_addr_col) + NADDR'(r_output_addr_row);

  // Remove the deferred fractional bits once all input channels are summed.
  function automatic logic signed [NBITS-1:0] f_extra_shift(
      input logic signed [NBITS-1:0] value);
    logic signed [NBITS-1:0] offset;
    if (EXTRA_FRAC_BITS == 0) return value;
    offset = '0;
    if (ROUND) offset = NBITS'(1) <<< (EXTRA_SHIFT - 1);
    return (value + offset) >>> EXTRA_SHIFT;
  endfunction

  always_comb begin: OUTPUT_COLUMN_DATA_BLOCK
    logic [NBITS-1:0] partial_sum;
    for (int unsigned lane = 0; lane < CONV_OUTPUT_SIZE; lane++) begin
      partial_sum = r_output_write[(r_output_write_count * CONV_OUTPUT_SIZE) + lane] +
                    r_output_read[(r_output_write_count * CONV_OUTPUT_SIZE) + lane];
      // Intermediate channel sums keep EXTRA_FRAC_BITS; only the last write shifts.
      if (w_output_last_channel_input)
        p_output_data_write[lane*NBITS +: NBITS] = NBITS'(f_extra_shift($signed(partial_sum)));
      else
        p_output_data_write[lane*NBITS +: NBITS] = partial_sum;
    end
  end
  assign p_output_addr = (st_output_current == READ_OUTPUT) ?
    (w_output_addr + NADDR'(r_output_addr_offset_read)) :
    (w_output_addr + NADDR'(r_output_addr_offset_write));  // p_input_addr mux
  // Keep read enabled through the last beat so the final column is fetched.
  assign p_output_en = (((st_output_current == READ_OUTPUT) && r_output_read_count <= OUTPUT_RW_COUNT_WIDTH'(OUTPUT_RW_COUNT_MAX)) || (st_output_current == WRITE_OUTPUT)) ? '1 : '0;
  // Keep write enabled for every WRITE_OUTPUT beat, including the final window/channel.
  assign p_output_wr = (st_output_current == WRITE_OUTPUT) ? '1 : '0;

endmodule

// -----------------------------------------------------------------------------
// Subexpression (separable) weight transform (derived by rtl/stream-column/gen_subexpression.py).
// Pass 1 applies the active row to the columns of the raw kernel, pass 2 applies
// all rows to that result. Both passes stay exact, so the single rounding below
// gives the same bits as the row-constant transform.
// -----------------------------------------------------------------------------
(* use_dsp = "no" *)
module WeightTransformSubexpression #(
    parameter int NBITS = 20,
    parameter int WEIGHT_FRAC_BITS = 0,
    parameter int GROUP = 0,
    parameter int GROUPS = 1,
    parameter bit ROUND = 1'b0
  ) (
    input  logic signed [NBITS-1:0] pin [8:0],
    input  logic [6:0]              enable,
    output logic        [NBITS+WEIGHT_FRAC_BITS-1:0] pout [6:0]
  );
  timeunit 1ns;
  timeprecision 1ps;

  localparam int TRANSFORM_WIDTH = NBITS + 8 + WEIGHT_FRAC_BITS;
  localparam logic signed [TRANSFORM_WIDTH-1:0] WEIGHT_ROUND_BIAS =
      ROUND ? (16 / 2) : '0;

  logic signed [TRANSFORM_WIDTH-1:0] weight [0:8];
  logic signed [TRANSFORM_WIDTH-1:0] t [0:2];
  logic signed [TRANSFORM_WIDTH-1:0] sum [0:6];
  logic signed [TRANSFORM_WIDTH-1:0] scaled [0:6];

  always_comb begin: WEIGHT_TRANSFORM_SUBEXPRESSION_BLOCK
    for (int unsigned k = 0; k < 9; k++)
      weight[k] = {{(TRANSFORM_WIDTH-NBITS){pin[k][NBITS-1]}}, pin[k]};
    for (int unsigned r = 0; r < 3; r++)
      t[r] = '0;
    if ((0 % GROUPS) == GROUP && enable[0]) begin
      t[0] = t[0] | ((4 * weight[6]));
      t[1] = t[1] | ((4 * weight[7]));
      t[2] = t[2] | ((4 * weight[8]));
    end
    if ((1 % GROUPS) == GROUP && enable[1]) begin
      t[0] = t[0] | ((2 * weight[3]));
      t[1] = t[1] | ((2 * weight[4]));
      t[2] = t[2] | ((2 * weight[5]));
    end
    if ((2 % GROUPS) == GROUP && enable[2]) begin
      t[0] = t[0] | ((1 * weight[0]) + (-1 * weight[3]) + (1 * weight[6]));
      t[1] = t[1] | ((1 * weight[1]) + (-1 * weight[4]) + (1 * weight[7]));
      t[2] = t[2] | ((1 * weight[2]) + (-1 * weight[5]) + (1 * weight[8]));
    end
    if ((3 % GROUPS) == GROUP && enable[3]) begin
      t[0] = t[0] | ((1 * weight[0]) + (1 * weight[3]) + (1 * weight[6]));
      t[1] = t[1] | ((1 * weight[1]) + (1 * weight[4]) + (1 * weight[7]));
      t[2] = t[2] | ((1 * weight[2]) + (1 * weight[5]) + (1 * weight[8]));
    end
    if ((4 % GROUPS) == GROUP && enable[4]) begin
      t[0] = t[0] | ((2 * weight[0]) + (-2 * weight[3]) + (-2 * weight[6]));
      t[1] = t[1] | ((2 * weight[1]) + (-2 * weight[4]) + (-2 * weight[7]));
      t[2] = t[2] | ((2 * weight[2]) + (-2 * weight[5]) + (-2 * weight[8]));
    end
    if ((5 % GROUPS) == GROUP && enable[5]) begin
      t[0] = t[0] | ((2 * weight[0]) + (-2 * weight[6]));
      t[1] = t[1] | ((2 * weight[1]) + (-2 * weight[7]));
      t[2] = t[2] | ((2 * weight[2]) + (-2 * weight[8]));
    end
    if ((6 % GROUPS) == GROUP && enable[6]) begin
      t[0] = t[0] | ((4 * weight[0]));
      t[1] = t[1] | ((4 * weight[1]));
      t[2] = t[2] | ((4 * weight[2]));
    end
    sum[0] = (4 * t[2]);
    sum[1] = (2 * t[1]);
    sum[2] = (1 * t[0]) + (-1 * t[1]) + (1 * t[2]);
    sum[3] = (1 * t[0]) + (1 * t[1]) + (1 * t[2]);
    sum[4] = (2 * t[0]) + (-2 * t[1]) + (-2 * t[2]);
    sum[5] = (2 * t[0]) + (-2 * t[2]);
    sum[6] = (4 * t[0]);
    for (int unsigned k = 0; k < 7; k++) begin
      scaled[k] = (sum[k] <<< WEIGHT_FRAC_BITS) + WEIGHT_ROUND_BIAS;
      pout[k] = scaled[k] >>> 4;
    end
  end
endmodule

// -----------------------------------------------------------------------------
// Row-streamed inverse transform.  With M the Hadamard product matrix, the
// output is Y = A0^T * M * A1.  InverseRow computes one row of M * A1 and
// InverseRowAccumulate adds A0[row][i] times that row to output row i.
// All arithmetic wraps at NBITS (modular), matching the golden model.
// -----------------------------------------------------------------------------
module InverseRow #(
    parameter int NBITS = 20,
    parameter int HADAMARD_SIZE = 7,
    parameter int CONV_OUTPUT_SIZE = 4
  ) (
    input  logic [NBITS-1:0] inverse_input_row [HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] inverse_partial [CONV_OUTPUT_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  // Grafo de somadores do CP-SAT (hub frentes/chaveamento-cpsat/m1/gera_cse.py).
  logic [NBITS-1:0] n0;
  logic [NBITS-1:0] n1;
  logic [NBITS-1:0] n2;
  logic [NBITS-1:0] n3;
  logic [NBITS-1:0] n4;
  logic [NBITS-1:0] n5;
  logic [NBITS-1:0] n6;
  logic [NBITS-1:0] n7;
  logic [NBITS-1:0] n8;
  logic [NBITS-1:0] n9;
  logic [NBITS-1:0] n10;
  logic [NBITS-1:0] n11;
  logic [NBITS-1:0] n12;
  logic [NBITS-1:0] n13;
  assign n0 = inverse_input_row[2] + inverse_input_row[6];
  assign n1 = inverse_input_row[2] + inverse_input_row[3];
  assign n2 = inverse_input_row[1] - inverse_input_row[2];
  assign n3 = inverse_input_row[1] + inverse_input_row[5];
  assign n4 = inverse_input_row[1] + inverse_input_row[2];
  assign n5 = inverse_input_row[0] - inverse_input_row[5];
  assign n6 = n0 + inverse_input_row[3];
  assign n7 = n3 + inverse_input_row[4];
  assign n8 = n4 - inverse_input_row[5];
  assign n9 = n5 + n2;
  assign n10 = inverse_input_row[3] - n8;
  assign n11 = n1 - n7;
  assign n12 = n9 + inverse_input_row[3];
  assign n13 = n7 + n6;
  assign inverse_partial[0] = n13;
  assign inverse_partial[1] = n10;
  assign inverse_partial[2] = n11;
  assign inverse_partial[3] = n12;
endmodule

module InverseRowAccumulate #(
    parameter int NBITS = 20,
    parameter int HADAMARD_SIZE = 7,
    parameter int CONV_OUTPUT_SIZE = 4,
    parameter int ROWS_PER_CYCLE = 1,
    parameter int ROW_INDEX_WIDTH = (HADAMARD_SIZE <= 1) ? 1 : $clog2(HADAMARD_SIZE)
  ) (
    input  logic [ROW_INDEX_WIDTH-1:0] inverse_row_idx,
    input  logic [NBITS-1:0] accumulator_in [CONV_OUTPUT_SIZE*CONV_OUTPUT_SIZE-1:0],
    input  logic [NBITS-1:0] inverse_partial [ROWS_PER_CYCLE*CONV_OUTPUT_SIZE-1:0],
    output logic [NBITS-1:0] accumulator_out [CONV_OUTPUT_SIZE*CONV_OUTPUT_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;

  localparam int OUTPUT_PIXELS = CONV_OUTPUT_SIZE * CONV_OUTPUT_SIZE;

  // bsh16 output transform A0 (HADAMARD_SIZE x CONV_OUTPUT_SIZE).  Row i of
  // M*A1 contributes A0[i][j] to output row j.  This matrix differs from the
  // WPN16 one, so the accumulate weights are taken from the bsh16 build data
  // instead of reusing the WPN16 case arms.
  localparam int A [0:HADAMARD_SIZE-1][0:CONV_OUTPUT_SIZE-1] = '{
    '{ 0,  0,  0,  1},
    '{ 1, -1, -1,  1},
    '{ 1, -1,  1, -1},
    '{ 1,  1,  1,  1},
    '{ 1,  0, -1,  0},
    '{ 1,  1, -1, -1},
    '{ 1,  0,  0,  0}
  };

  // Keep the read-modify-write chain in a local accumulator, then copy it to
  // the output once.  The batch and output-pixel loops elaborate statically;
  // only the row selection depends on inverse_row_idx.
  always_comb begin: INVERSE_ROW_ACCUMULATE_BLOCK
    logic [NBITS-1:0] acc [0:OUTPUT_PIXELS-1];
    int unsigned row_index;

    for (int unsigned pixel = 0; pixel < OUTPUT_PIXELS; pixel++)
      acc[pixel] = accumulator_in[pixel];

    for (int unsigned batch = 0; batch < ROWS_PER_CYCLE; batch++) begin
      row_index = int'(inverse_row_idx) + batch;
      if (row_index < HADAMARD_SIZE) begin
        for (int unsigned output_row = 0; output_row < CONV_OUTPUT_SIZE; output_row++) begin
          for (int unsigned output_column = 0; output_column < CONV_OUTPUT_SIZE; output_column++) begin
            if (A[row_index][output_row] == 1)
              acc[output_row*CONV_OUTPUT_SIZE + output_column] =
                  acc[output_row*CONV_OUTPUT_SIZE + output_column] +
                  inverse_partial[batch*CONV_OUTPUT_SIZE + output_column];
            else if (A[row_index][output_row] == -1)
              acc[output_row*CONV_OUTPUT_SIZE + output_column] =
                  acc[output_row*CONV_OUTPUT_SIZE + output_column] -
                  inverse_partial[batch*CONV_OUTPUT_SIZE + output_column];
          end
        end
      end
    end

    for (int unsigned pixel = 0; pixel < OUTPUT_PIXELS; pixel++)
      accumulator_out[pixel] = acc[pixel];
  end
endmodule

// -----------------------------------------------------------------------------
// boothdse: Booth radix-4 sobre o dado com linhas estreitas (hub frentes/chaveamento-cpsat/m1/gera_cse.py)
// -----------------------------------------------------------------------------
module MultipBooth4FeatureSE #(
    parameter int QUANT = 8,
    parameter int NBITS = 20,
    parameter int WEIGHT_NBITS = NBITS,
    parameter bit ROUND = 1'b0
) (
    input logic [NBITS-1:0] feature,
    input logic [WEIGHT_NBITS-1:0] weight,
    output logic signed [NBITS-1:0] product
);
  timeunit 1ns;
  timeprecision 1ps;
  // Gerado por rtl/conv4x4/data/trn16g/gen_variantes.py para NBITS = 16, WEIGHT_NBITS = 16, QUANT = 8,
  // ROUND = 1 (as larguras abaixo são fixas; outros parâmetros não são suportados).
  // Booth radix-4 sobre o dado: x_i = M_i ^ {17{neg_i}}, M_i = 0, W ou 2W (17 bits).
  logic [2*8:0] w_ext;
  logic signed [16:0] f17;
  logic [16:0] x [8-1:0];
  logic [8-1:0] neg;
  assign w_ext = (2*8 + 1)'($signed({feature, 1'b0}));
  assign f17 = 17'($signed(weight));
  for (genvar i = 0; i < 8; i++) begin: BOOTH_ROW
    logic [2:0] code;
    logic [16:0] m;
    assign code = w_ext[2*i+2 -: 3];
    assign neg[i] = code[2] & ~(code[1] & code[0]);
    always_comb begin
      unique case (code)
        3'b001, 3'b010, 3'b101, 3'b110: m = f17;
        3'b011, 3'b100:                 m = {f17[15:0], 1'b0};
        default:                        m = '0;
      endcase
    end
    assign x[i] = m ^ {17{neg[i]}};
  end
  logic [23:0] r0;
  assign r0 = {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, ~x[0][16], x[0][15], x[0][14], x[0][13], x[0][12], x[0][11], x[0][10], x[0][9], x[0][8], x[0][7], x[0][6], x[0][5], x[0][4], x[0][3], x[0][2], x[0][1], x[0][0]};
  logic [23:0] r1;
  assign r1 = {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, ~x[1][16], x[1][15], x[1][14], x[1][13], x[1][12], x[1][11], x[1][10], x[1][9], x[1][8], x[1][7], x[1][6], x[1][5], x[1][4], x[1][3], x[1][2], x[1][1], x[1][0], 1'b0, 1'b0};
  logic [23:0] r2;
  assign r2 = {1'b0, 1'b0, 1'b0, ~x[2][16], x[2][15], x[2][14], x[2][13], x[2][12], x[2][11], x[2][10], x[2][9], x[2][8], x[2][7], x[2][6], x[2][5], x[2][4], x[2][3], x[2][2], x[2][1], x[2][0], 1'b0, 1'b0, 1'b0, 1'b0};
  logic [23:0] r3;
  assign r3 = {1'b0, ~x[3][16], x[3][15], x[3][14], x[3][13], x[3][12], x[3][11], x[3][10], x[3][9], x[3][8], x[3][7], x[3][6], x[3][5], x[3][4], x[3][3], x[3][2], x[3][1], x[3][0], 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
  logic [23:0] r4;
  assign r4 = {x[4][15], x[4][14], x[4][13], x[4][12], x[4][11], x[4][10], x[4][9], x[4][8], x[4][7], x[4][6], x[4][5], x[4][4], x[4][3], x[4][2], x[4][1], x[4][0], 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
  logic [23:0] r5;
  assign r5 = {x[5][13], x[5][12], x[5][11], x[5][10], x[5][9], x[5][8], x[5][7], x[5][6], x[5][5], x[5][4], x[5][3], x[5][2], x[5][1], x[5][0], 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
  logic [23:0] r6;
  assign r6 = {x[6][11], x[6][10], x[6][9], x[6][8], x[6][7], x[6][6], x[6][5], x[6][4], x[6][3], x[6][2], x[6][1], x[6][0], 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
  logic [23:0] r7;
  assign r7 = {x[7][9], x[7][8], x[7][7], x[7][6], x[7][5], x[7][4], x[7][3], x[7][2], x[7][1], x[7][0], 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
  logic [23:0] r8;
  assign r8 = {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, neg[7], 1'b0, neg[6], 1'b0, neg[5], 1'b0, neg[4], 1'b0, neg[3], 1'b0, neg[2], 1'b0, neg[1], 1'b0, neg[0]};
  logic [23:0] r9;
  assign r9 = {1'b1, 1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
  logic [23:0] soma;
  assign soma = r0 + r1 + r2 + r3 + r4 + r5 + r6 + r7 + r8 + r9;
  assign product = NBITS'(soma[23:QUANT]);
endmodule
