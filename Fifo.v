module asyn_fifo(wr_clk,rd_clk,rst,wr_en,rd_en,wdata,rdata,valid,empty,full,underflow,overflow
    );
    
    parameter data_width=8;
    input wr_clk;
    input rd_clk;
    input rst;
    input wr_en;
    input rd_en;
    input [data_width -1:0] wdata;
    output reg [data_width -1:0] rdata;
    output full;
    output empty;
    output reg underflow;
    output reg overflow;
    output reg valid;
    
    parameter fifo_depth=8;
    parameter address_size=4;
    
    reg [address_size-1:0] wr_pointer;
    reg [address_size-1:0] rd_pointer;
    
    wire [address_size-1:0] wr_pntr_g;
    wire [address_size-1:0] rd_pntr_g;
    
    reg [address_size-1:0] wr_pntr_g_s1;
    reg [address_size-1:0] wr_pntr_g_s2;
    
    reg [address_size-1:0] rd_pntr_g_s1;
    reg [address_size-1:0] rd_pntr_g_s2;
    
    //declaring 2d array
    
    reg [data_width-1:0] mem [fifo_depth-1:0];//*
    
    //writing data into fifo
    
    always @(posedge wr_clk)begin
    if(rst) 
    wr_pointer<=0;
    else begin
        if(wr_en && !full)begin
          
          mem[wr_pointer]<=wdata;  //write operation
          wr_pointer<=wr_pointer+1;
        end
    end
    end
    
    
    
    
     //reading data into fifo
    
    always @(posedge rd_clk)begin
    if(rst) 
    rd_pointer<=0;
    else begin
        if(rd_en && !empty)begin
          rd_pointer<=rd_pointer+1;
          rdata<=mem[rd_pointer];  //read operation
          rd_pointer<=rd_pointer+1;
        end
    end
    end
    
    
    
    //wr_pointer and rd_pointer binary to gray value conversion
     
     assign wr_pntr_g = wr_pointer^(wr_pointer>>1);
     assign rd_pntr_g = rd_pointer^(rd_pointer>>1);
    
    //pass wr_pntr_g through two stage synchronizers wrt rd_clk
    
    always @(posedge rd_clk)begin
    if(rst)begin
         wr_pntr_g_s1<=0;    
         wr_pntr_g_s2<=0;    
    end
    else begin
         wr_pntr_g_s1<=wr_pntr_g;  //1st ff
         wr_pntr_g_s2<=wr_pntr_g_s1;  //2nd ff
    end
    
    end
    
    
    
     
    //pass rd_pntr_g through two stage synchronizers wrt wr_clk
    
    always @(posedge wr_clk)begin
    if(rst)begin
         rd_pntr_g_s1<=0;    
         rd_pntr_g_s2<=0;    
    end
    else begin
         rd_pntr_g_s1<=rd_pntr_g;  //1st ff
         rd_pntr_g_s2<=rd_pntr_g_s1;  //2nd ff
    end
    
    end
    
    
    //empty and full condition
    
    
    assign empty = (rd_pntr_g == wr_pntr_g_s2);
    assign full = (wr_pntr_g[address_size-1] != rd_pntr_g_s2[address_size-1])
                 &&(wr_pntr_g[address_size-2] != rd_pntr_g_s2[address_size-2])
                 &&(wr_pntr_g[address_size-3] == rd_pntr_g_s2[address_size-3]);
                 
                 
                 
    //overflow
    
    always @(posedge wr_clk)begin
    overflow = full && wr_en;
    end 
    
    
    //underflow
    
     always @(posedge rd_clk)begin
        underflow = empty && rd_en;
        valid<=(rd_en && !empty);
    end                
    endmodule