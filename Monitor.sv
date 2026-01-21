module monitor(FIFO_if.mn fifoif);
    import FIFO_coverage_pkg::*;
    import FIFO_scoreboard_pkg::*;
    import FIFO_transaction_pkg::*;
    import shared_package::*;
    FIFO_coverage obj_cov;
    FIFO_scoreboard obj_scb;
    FIFO_transaction obj_trans;
    initial begin
        obj_cov=new();
        obj_scb=new();
        obj_trans=new();
        forever begin
            @etr;
            obj_trans.wr_en=fifoif.wr_en; 
            obj_trans.rd_en=fifoif.rd_en;
            obj_trans.data_in=fifoif.data_in;
            obj_trans.overflow=fifoif.overflow;
            obj_trans.full=fifoif.full;
            obj_trans.wr_ack=fifoif.wr_ack;
            obj_trans.empty=fifoif.empty;
            obj_trans.almostfull=fifoif.almostfull;
            obj_trans.almostempty=fifoif.almostempty;
            obj_trans.underflow=fifoif.underflow;
            obj_trans.data_out=fifoif.data_out;
            obj_trans.rst_n=fifoif.rst_n;
            obj_trans.clk=fifoif.clk;
            fork
                begin
                    obj_cov.sample_data(obj_trans);
                end
                begin
                    obj_scb.check_data(obj_trans);
                end
            join
            if (test_finished) begin
                    $display("correct count = %d , error count = %d ",correct_count,error_count );
                    $stop;
                end 
        end
    end
endmodule