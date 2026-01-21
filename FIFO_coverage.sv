package FIFO_coverage_pkg;
    import FIFO_transaction_pkg::*;
    class FIFO_coverage;
        FIFO_transaction F_cvg_txn=new();
        covergroup covgrp;
            wr : coverpoint F_cvg_txn.wr_en;
            rd : coverpoint F_cvg_txn.rd_en;
            Wr_Ack : coverpoint F_cvg_txn.wr_ack;
            OverFlow : coverpoint F_cvg_txn.overflow;
            Full : coverpoint F_cvg_txn.full;
            Empty : coverpoint F_cvg_txn.empty;
            Almostfull : coverpoint F_cvg_txn.almostfull;
            Almostempty : coverpoint F_cvg_txn.almostempty;
            Underflow : coverpoint F_cvg_txn.underflow; 
            // FIFO 3
            cr1 : cross wr, rd ,Wr_Ack ;
            cr2 : cross wr, rd ,OverFlow;
            cr3 : cross wr, rd ,Full;
            cr4 : cross wr, rd ,Empty;
            cr5 : cross wr, rd ,Almostfull;
            cr6 : cross wr, rd ,Almostempty;
            cr7 : cross wr, rd ,Underflow;            
        endgroup
        function new();
            covgrp=new();   
        endfunction
        function void sample_data(input FIFO_transaction F_txn);
            F_cvg_txn=F_txn;
            covgrp.sample();
        endfunction
    endclass
endpackage
