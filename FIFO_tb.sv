module FIFO_tb(FIFO_if.TB fifoif);
    import shared_package::*;
    import FIFO_transaction_pkg::*;
    FIFO_transaction obj;
    initial begin
        error_count =0;
        correct_count=0;
        fifoif.data_in=0;
        fifoif.wr_en=0;
        fifoif.rd_en=0;
        obj = new();
        // FIFO 1
        fifoif.rst_n=0;
        repeat (5) begin
            @(negedge fifoif.clk);
            ->etr;
        end
        fifoif.rst_n=1;
        // FIFO 2
        repeat (1000) begin
            @(negedge fifoif.clk);
            obj.randomize();
            fifoif.data_in=obj.data_in;
            fifoif.rst_n=obj.rst_n;
            fifoif.wr_en=obj.wr_en;
            fifoif.rd_en=obj.rd_en;
            ->etr;
        end
       test_finished=1; 
    end
endmodule
