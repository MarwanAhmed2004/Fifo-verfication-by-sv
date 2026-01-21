package FIFO_transaction_pkg;
    class FIFO_transaction;
        parameter FIFO_WIDTH = 16;
        parameter FIFO_DEPTH = 8;
        rand bit [FIFO_WIDTH-1:0] data_in;
        rand bit  rst_n, wr_en, rd_en;
        logic [FIFO_WIDTH-1:0] data_out;
        bit clk;
        logic wr_ack, overflow;
        logic full, empty, almostfull, almostempty, underflow;
        int RD_EN_ON_DIST , WR_EN_ON_DIST;
    function new(int WR_DIST = 70 , RD_DIST = 30);
        WR_EN_ON_DIST = WR_DIST;
        RD_EN_ON_DIST = RD_DIST;
    endfunction 
    constraint c1  { wr_en dist {1:=WR_EN_ON_DIST ,0:=(100-WR_EN_ON_DIST)};
                    rd_en dist {1:=RD_EN_ON_DIST ,0:=(100-RD_EN_ON_DIST)}; 
                }
    constraint c2 { rst_n dist {0:=10 ,1:=90}; }               
    endclass
endpackage
