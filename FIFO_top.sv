module top();
    bit clk=1;
    initial begin
        forever begin
            #5 clk = ~clk;
        end
    end
    FIFO_if fifoif(clk);
    //FIFO DUT (fifoif);
    FIFO_bef DUT (fifoif);
    FIFO_tb TB (fifoif);
    monitor mn(fifoif);
    // FIFO 4
    always_comb begin
	    if (fifoif.rst_n==0) begin 
		    assert final (~(fifoif.wr_ack&&fifoif.overflow&&fifoif.almostfull&&fifoif.almostempty&&fifoif.underflow)&&fifoif.empty);
		    cover final  (~(fifoif.wr_ack&&fifoif.overflow&&fifoif.almostfull&&fifoif.almostempty&&fifoif.underflow)&&fifoif.empty);
        end	
    end
endmodule