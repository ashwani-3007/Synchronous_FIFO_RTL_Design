

module fifo_new(
       input clk,
		 input rst,
		 input wr_en,
		 input rd_en,
		 input [7:0] din,
		 output reg [7:0] dout,
		 output wire full,
		 output wire empty
);
		 reg [7:0] mem[0:15];
		 reg [3:0] wr_ptr;
		 reg [3:0] rd_ptr;
		 reg [4:0] count;
		 
		 wire do_write;
		 wire do_read;
		 
		 assign full=(count == 16);
		 assign empty=(count == 0);
		 
		 assign do_write= wr_en&&!full;
		 assign do_read= rd_en&&!empty;
		 
		 always @(posedge clk)
		 begin 
		 if (rst)
		 begin
		 wr_ptr <=0;
		 rd_ptr <=0;
		 count <=0;
		 dout <=0;
		 end
		 else
		 begin
		 if (do_write)
		 begin 
		 mem[wr_ptr] <= din;
		 wr_ptr <= wr_ptr + 1'b1;
		 end
		 if (do_read)
		 begin
		 dout <= mem[rd_ptr];
		 rd_ptr <= rd_ptr + 1'b1;
		 end 
		 
		 case ({do_write,do_read})
		 2'b10: count <= count + 1'b1;
		 2'b01: count <= count - 1'b1;
		 default: count <= count;
		 endcase
		 end
		 end 
		 
		 endmodule
		 