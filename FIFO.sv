////////////////////////////////////////////////////////////////////////////////
// Author: Kareem Waseem
// Course: Digital Verification using SV & UVM
//
// Description: FIFO Design 
// 
////////////////////////////////////////////////////////////////////////////////
module FIFO(FIFO_if.DUT fifoif);

 
localparam max_fifo_addr = $clog2(fifoif.FIFO_DEPTH);

reg [fifoif.FIFO_WIDTH-1:0] mem [fifoif.FIFO_DEPTH-1:0];

reg [max_fifo_addr-1:0] wr_ptr, rd_ptr;
reg [max_fifo_addr:0] count;

always @(posedge fifoif.clk or negedge fifoif.rst_n) begin
	if (!fifoif.rst_n) begin
		wr_ptr <= 0;
		fifoif.wr_ack <= 0; // reset wr_ack
		fifoif.overflow <= 0; // reset overflow
	end
	else if (fifoif.wr_en && count < fifoif.FIFO_DEPTH) begin
		mem[wr_ptr] <= fifoif.data_in;
		fifoif.wr_ack <= 1;
		wr_ptr <= wr_ptr + 1;
	end
	else begin 
		fifoif.wr_ack <= 0; 
		if (fifoif.full && fifoif.wr_en && ~fifoif.rd_en) // add & and add condition to not enable overflow when read data at full and write read enables are high
			fifoif.overflow <= 1;
		else 
			fifoif.overflow <= 0;
	end
end

always @(posedge fifoif.clk or negedge fifoif.rst_n) begin
	if (!fifoif.rst_n) begin
		rd_ptr <= 0;
		fifoif.underflow <= 0; // reset underflow
	end
	else if (fifoif.rd_en && count != 0) begin
		fifoif.data_out <= mem[rd_ptr];
		rd_ptr <= rd_ptr + 1;
	end
	else begin
		if (fifoif.empty && fifoif.rd_en && ~fifoif.wr_en) // add condition to not enable underflow when write data at empty and write read enables are high
			fifoif.underflow <= 1; // seq out
		 else 
			fifoif.underflow <= 0; //seq out
		
	end
end

always @(posedge fifoif.clk or negedge fifoif.rst_n) begin
	if (!fifoif.rst_n) begin
		count <= 0; 
	end
	else begin
		if	( ({fifoif.wr_en, fifoif.rd_en} == 2'b11) && (fifoif.full) ) // go to to read and write after read
				count <= count - 1;
		else if	( ({fifoif.wr_en, fifoif.rd_en} == 2'b11) && (fifoif.empty) )  // go to write and read after write
				count <= count + 1;
		else if	( ({fifoif.wr_en, fifoif.rd_en} == 2'b10) && !fifoif.full) 
			count <= count + 1;
		else if ( ({fifoif.wr_en, fifoif.rd_en} == 2'b01) && !fifoif.empty)
			count <= count - 1;
	end
end

assign fifoif.full = (count == fifoif.FIFO_DEPTH)? 1 : 0;
assign fifoif.empty = (count == 0)? 1 : 0;
assign fifoif.almostfull = (count == fifoif.FIFO_DEPTH-1)? 1 : 0; // -1 not -2
assign fifoif.almostempty = (count == 1)? 1 : 0;

// Assertions and Coverage
// FIFO 5
assert property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n) (fifoif.wr_en&&fifoif.rd_en&&fifoif.empty) |=> (!fifoif.empty));
cover property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n) (fifoif.wr_en&&fifoif.rd_en&&fifoif.empty) |=> (!fifoif.empty));
// FIFO 6
assert property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n) (fifoif.wr_en&&fifoif.rd_en&&fifoif.full) |=> (!fifoif.full));
cover property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n) (fifoif.wr_en&&fifoif.rd_en&&fifoif.full) |=> (!fifoif.full));

// internal signals reset assertion

always_comb begin
	// FIFO 7
	if (fifoif.rst_n==0) begin 
		assert final (~(wr_ptr&&rd_ptr&&(&count)));
		cover final  (~(wr_ptr&&rd_ptr&&(&count)));
end	
end

// FIFO 8
assert property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n) (fifoif.wr_en&&~fifoif.full) |=> fifoif.wr_ack);
cover property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n) (fifoif.wr_en&&~fifoif.full) |=> fifoif.wr_ack);
// FIFO 9
assert property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n) (fifoif.wr_en&&~fifoif.rd_en&&fifoif.full) |=> fifoif.overflow);
cover property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n) (fifoif.wr_en&&~fifoif.rd_en&&fifoif.full) |=> fifoif.overflow);
// FIFO 10
assert property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n) (fifoif.rd_en&&~fifoif.wr_en&&fifoif.empty) |=> fifoif.underflow);
cover property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n) (fifoif.rd_en&&~fifoif.wr_en&&fifoif.empty) |=> fifoif.underflow);
// FIFO 11
assert property (@(posedge fifoif.clk) (count==0) |-> fifoif.empty);
cover property (@(posedge fifoif.clk)  (count==0) |-> fifoif.empty);
// FIFO 12
assert property (@(posedge fifoif.clk) (count==fifoif.FIFO_DEPTH) |-> fifoif.full);
cover property (@(posedge fifoif.clk)  (count==fifoif.FIFO_DEPTH) |-> fifoif.full);
// FIFO 13
assert property (@(posedge fifoif.clk) (count==fifoif.FIFO_DEPTH-1) |-> fifoif.almostfull);
cover property (@(posedge fifoif.clk)  (count==fifoif.FIFO_DEPTH-1) |-> fifoif.almostfull);
// FIFO 14
assert property (@(posedge fifoif.clk) (count==1) |-> fifoif.almostempty);
cover property (@(posedge fifoif.clk)  (count==1) |-> fifoif.almostempty);
// FIFO 15
assert property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n) (wr_ptr==7 && fifoif.wr_en && count <= 7 |=> wr_ptr==0));
cover property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n)  (wr_ptr==7 && fifoif.wr_en && count <= 7 |=> wr_ptr==0));
// FIFO 16
assert property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n) (rd_ptr==7 && fifoif.rd_en && count > 0  |=>  rd_ptr ==0));
cover property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n)  (rd_ptr==7 && fifoif.rd_en && count > 0 |=> rd_ptr ==0));
// FIFO 17
assert property (@(posedge fifoif.clk) (($past(count)==8)  && $fell(fifoif.rst_n) |-> count ==0));
cover property  (@(posedge fifoif.clk)  (($past(count)==8) && $fell(fifoif.rst_n) |-> count ==0));
// FIFO 18
assert property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n) (count<=fifoif.FIFO_DEPTH)&&(wr_ptr<=fifoif.FIFO_DEPTH)&&(rd_ptr<=fifoif.FIFO_DEPTH));
cover property (@(posedge fifoif.clk) disable iff(~fifoif.rst_n) (count<=fifoif.FIFO_DEPTH)&&(wr_ptr<=fifoif.FIFO_DEPTH)&&(rd_ptr<=fifoif.FIFO_DEPTH));

endmodule