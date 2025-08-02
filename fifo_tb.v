`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 01.08.2025 20:14:00
// Design Name:   tb_asyn_fifo
// Module Name:   tb_asyn_fifo
// Project Name:
// Target Devices:
// Tool Versions:
// Description:   Testbench for the user-provided asynchronous FIFO.
//
// Dependencies:  asyn_fifo.v
//
// Revision:
// Revision 1.00 - File Created
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////

module tb_asyn_fifo;
parameter data_width   = 8;
    parameter fifo_depth   = 8;
    parameter WR_CLK_PERIOD = 10; // 100 MHz
    parameter RD_CLK_PERIOD = 12; // ~83.3 MHz

  
    // DUT Inputs
    reg                   wr_clk;
    reg                   rd_clk;
    reg                   rst;
    reg                   wr_en;
    reg                   rd_en;
    reg  [data_width-1:0] wdata;

    // DUT Outputs
    wire [data_width-1:0] rdata;
    wire                  full;
    wire                  empty;
    wire                  overflow;
    wire                  underflow;
    wire                  valid;

    // Internal testbench variables
    integer i;
    integer errors = 0;

 
    // Instantiate the DUT
    
    asyn_fifo dut (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .wdata(wdata),
        .rdata(rdata),
        .full(full),
        .empty(empty),
        .overflow(overflow),
        .underflow(underflow),
        .valid(valid)
    );

  
    // Clock Generation
  
    always #(WR_CLK_PERIOD/2) wr_clk = ~wr_clk;
    always #(RD_CLK_PERIOD/2) rd_clk = ~rd_clk;

   
    // Test Sequence
 
    initial begin
        // 1. Initialize and Reset
        $display(" Starting FIFO Test ");
        wr_clk = 0;
        rd_clk = 0;
        rst    = 1;
        wr_en  = 0;
        rd_en  = 0;
        wdata  = 0;

        # (2 * WR_CLK_PERIOD);
        rst = 0;
        $display("[%0t] Reset released.", $time);
        @(posedge wr_clk);

        //  OVERFLOW TEST
        $display("\n Test Case 1: Overflow Conditin");
        $display("Step 1.1: Filling the FIFO...");
        wr_en = 1;
        repeat (fifo_depth) begin
            wdata = $random;
            @(posedge wr_clk);
        end
        wr_en = 0;
        # (3 * RD_CLK_PERIOD); // Wait for full flag to propagate
        
        $display("Step 1.2: Attempting to write to the full FIFO...");
        wr_en = 1;
        @(posedge wr_clk);
        wr_en = 0;
        #5; // Settle
        if (overflow === 1'b1) begin
            $display("SUCCESS: Overflow flag was set.");
        end else begin
            $display("ERROR: Overflow flag was not set.");
            errors = errors + 1;
        end

        //  UNDERFLOW TEST
        $display("\n Underflow Condition ---");
        $display("Step 2.1: Reading all data from the FIFO...");
        rd_en = 1;
        repeat (fifo_depth) begin
            @(posedge rd_clk);
        end
        rd_en = 0;
        # (3 * WR_CLK_PERIOD); // Wait for empty flag to peropagate
        
        $display(" Attempting to read from the empty FIFO");
        rd_en = 1;
        @(posedge rd_clk);
        rd_en = 0;
        #5; // Settle
        if (underflow === 1'b1) begin
            $display("SUCCESS: Underflow flag was set.");
        end else begin
            $display("ERROR: Underflow flag was not set.");
            errors = errors + 1;
        end

        // --- NORMAL OPERATION TEST 
        $display("\n--- Test Case 3: Simultaneous Read and Write ---");
        // Reset the error flags for this test by toggling reset
        rst = 1;
        # (2 * WR_CLK_PERIOD);
        rst = 0;
        @(posedge wr_clk);

        $display("Performing 20 simultaneous read/write operations...");
        wr_en = 1;
        rd_en = 1;
        repeat (20) begin
            wdata = $random;
            @(posedge wr_clk);
        end
        wr_en = 0;
        rd_en = 0;
        $display("Finished simultaneous operations.");


        // Final check
     
        if (errors == 0) begin
            $display(" All tests passed! ");
        end else begin
            $display(" Test Failed with %0d errors", errors);
        end
       
        $finish;
    end
    
    // Optional: Monitor key signals
    initial begin
        $monitor("[%0t] wr_en=%b, rd_en=%b, full=%b, empty=%b, overflow=%b, underflow=%b, wdata=%h, rdata=%h",
                 $time, wr_en, rd_en, full, empty, overflow, underflow, wdata, rdata);
    end

endmodule