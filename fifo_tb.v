`timescale 1ns/1ps

module fifo_tb;
 
    reg clk;
	 reg rst;
	 reg wr_en;
	 reg rd_en;
	 reg [7:0] din;
	  
	 wire [7:0] dout;
	 wire full;
	 wire empty;
	 
	 integer i;
	 integer errors;
	 
	 //FIFO instantion 
	    fifo uut(
		         .clk(clk),
					.rst(rst),
					.wr_en(wr_en),
					.rd_en(rd_en),
					.din(din),
					.dout(dout),
					.full(full),
					.empty(empty)
			);
				 
	// Clock generation 
	always #5 clk =~clk;
	
	// Write task
	task write_data;
	input [7:0] data;
	begin
	@(negedge clk);
	wr_en = 1;
	rd_en = 0;
	din = data;
	
	@(posedge clk);
	#1;
	end 
	endtask
	
	// Read and compare task
	task read_check;
	input [7:0] expected;
	begin
	@(negedge clk);
	wr_en = 0;
	rd_en = 1;
	
	@(posedge clk);
	#1;
	
	if (dout !== expected) begin
	$display("FAIL:Expected%d, Got%d",expected,dout);
	errors = errors + 1;
	end 
	end 
	endtask
	
	initial begin
	
	// Initialize 
	clk = 0;
	rst = 1;
	wr_en = 0;
	rd_en = 0;
	din = 0;
	errors = 0;
	
	//Reset
	#20;
	rst = 0;
	
	// TSET 1:FIFO WRITE
	$display("TSET 1:FIFO WRITE");
	
	for (i = 1;i<= 16;i = i + 1)
	write_data(i);
	
	@(negedge clk);
	wr_en = 0;
	#1;
	
	if (full === 1'b1)
	$display("PASS: FIFO FULL");
	else begin
	$display("FAIL: FIFO FULL");
	errors = errors + 1;
	end
	
	// TEST 2: OVERFLOW PROTECTION
	$display("TEST 2:OVERFLOW");
	
	@(negedge clk);
	wr_en = 1;
	din= 8'hFF;
	
	@(posedge clk);
	#1;
	
	if (full === 1'b1)
	$display("PASS:Overflow blocked");
	else begin
	$display("FAIL:Overflow protection");
	errors = errors + 1;
	end 
	
	//TEST 3:FIFO READ 
	$display("TSET 3:FIFO READ");
	
	for (i = 1;i<= 16;i = i + 1)
	read_check(i);
	
	@(negedge clk);
	rd_en = 0;
	#1;
	
	if (empty === 1'b1)
	$display("PASS: FIFO EMPTY");
	else begin
	$display("FAIL: FIFO EMPTY");
	errors = errors + 1;
	end
	
	////TEST 4: UNDERFLOW PROTECTION 
	$display("TSET 4:UNDERFLOW");
	
	
	@(negedge clk);
	rd_en = 1;
	#1;
	
	@(posedge clk);
	
	if (empty === 1'b1)
	$display("PASS: Underflow blocked");
	else begin
	$display("FAIL: Underflow protection");
	errors = errors + 1;
	end
	
	// TEST 5:SIMULTANEOUS READ AND WRITE
	
	@(negedge clk);
	rst = 1;
	wr_en = 0;
	rd_en = 0;
	
	@(posedge clk);
    #1;
	 
	 @(negedge clk);
	 rst = 0;
	 
	 //First write known data
	 
	 wr_en = 1;
	 rd_en = 1;
	 din = 8'h55;
	 
	 @(posedge clk);
	 #1;
	 
	 // Simultaneous read and write 
	 @(negedge clk);
	 wr_en = 1;
	 rd_en = 1;
	 din = 8'hA5;
	 
	 @(posedge clk);
	 #1;
	 
	 if (dout === 8'h55)
	 $display("PASS: Simultaneous read");
	 else begin 
	 $display("FAIL: Simultaneous read, dout=%h",dout);
	 errors = errors + 1;
	 end
	 
	 // Read newly written data
	 @(negedge clk);
	 wr_en = 0;
	 rd_en = 1;
	 
	 @(posedge clk);
	 #1;
	 
	 if (dout === 8'hA5)
	 $display("PASS: Simultaneous write");
	 else begin
	 $display("FAIL: Simultaneous write, dout=%h",dout);
	 errors = errors + 1;
	 end 
	 
	 @(negedge clk);
	 rd_en = 0;
	
    
    // FINAL RESULT
    if (errors == 0)
    $display("ALL TESTS PASSED");
    else
    $dispaly("TEST FAILED: %d errors",errors);

    #20;
    $finish;
     
    end 
	 
 endmodule 