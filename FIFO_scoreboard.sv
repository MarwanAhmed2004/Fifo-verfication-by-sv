package FIFO_scoreboard_pkg;
    import FIFO_transaction_pkg::*;
    import shared_package::*;
    class FIFO_scoreboard;
        parameter FIFO_WIDTH = 16;
        logic [FIFO_WIDTH-1:0] data_out_ref;
        logic full_ref, empty_ref, almostfull_ref, almostempty_ref;
        logic wr_ack_ref, overflow_ref , underflow_ref;   
        bit [FIFO_WIDTH-1:0] que [$];
        // FIFO 19
        task check_data (input FIFO_transaction in1);
            reference_model(in1);
            if (data_out_ref != in1.data_out || empty_ref!=in1.empty || full_ref!=in1.full
            || almostempty_ref!=in1.almostempty || almostempty_ref!=in1.almostempty || underflow_ref != in1.underflow || overflow_ref != in1.overflow
            || wr_ack_ref != in1.wr_ack) begin
                $display("error data_out = %h , data_out_ref= %h
                almustfull = %h , almustfull_ref = %h , almustempty = %h ,almustempty_ref = %h ,
                empty = %h ,empty_ref = %h , full = %h ,full_ref = %h , overflow_ref = %d ,overflow = %d , underflow_ref=%d underflow=%d ,
                wr_ack_ref =%d , wr_ack =%d at time = %d .",
                in1.data_out,data_out_ref,in1.almostfull,almostfull_ref,in1.almostempty,almostempty_ref,in1.empty,empty_ref,in1.full,full_ref,
                overflow_ref, in1.overflow, underflow_ref ,in1.underflow ,wr_ack_ref, in1.wr_ack,$time);
                error_count=error_count+1;
            end else begin
                correct_count=correct_count+1;
            end
            
        endtask
        // FIFO 20
        task reference_model(input FIFO_transaction in2);
            if (!in2.rst_n) begin
                que.delete();
                empty_ref <= 1'b1;
                full_ref <=1'b0;
                almostempty_ref <=1'b0;
                almostfull_ref <=1'b0;
                overflow_ref <= 0;
                underflow_ref <= 0;
                wr_ack_ref <=0;
            end
            else begin         
            if (in2.rd_en&&in2.wr_en&&full_ref) begin
                data_out_ref <= que.pop_front(); 
            end
            else if (in2.rd_en&&in2.wr_en&&empty_ref) begin
                que.push_back(in2.data_in);
            end
            else if (in2.rd_en&&in2.wr_en&&~full_ref&&~empty_ref) begin
                data_out_ref <= que.pop_front();
                que.push_back(in2.data_in);
            end
            else if (in2.rd_en && ~empty_ref) begin
                data_out_ref <= que.pop_front();
            end
            else if (in2.wr_en && ~full_ref) begin
                que.push_back(in2.data_in);
            end
            if (que.size == 0) begin
                empty_ref <= 1'b1;
            end 
            else begin
                empty_ref <= 1'b0 ;
            end
            if (que.size == 8) begin
                full_ref <=1'b1;
            end 
            else begin
                full_ref <=1'b0;
            end
            if (que.size == 1) begin
                almostempty_ref <= 1;
            end else begin
                almostempty_ref <= 0;
            end
            if (que.size == 7) begin
                almostfull_ref <=1;
            end else begin
                almostfull_ref <= 0;
            end
            if (full_ref && in2.wr_en && ~in2.rd_en) begin
                overflow_ref <= 1;
            end else begin
                overflow_ref <= 0;
            end
            if (empty_ref && in2.rd_en && ~in2.wr_en) begin
                underflow_ref <= 1;
            end else begin
                underflow_ref <= 0;
            end
            if (~full_ref && in2.wr_en) begin
                wr_ack_ref <=1;
            end else begin
                wr_ack_ref <=0;
            end    
        end
        endtask
    endclass   
endpackage