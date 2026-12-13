`timescale 1ns / 1ps

//////////////////////////////////////////////////
// TRANSACTION
//////////////////////////////////////////////////

class transaction;

    rand bit oper;

    logic rd, wr;
    logic full, empty;
    logic [7:0] w_data, r_data;

    constraint oper_ctrl {
        oper dist {1 :/ 50, 0 :/ 50};
    }

endclass

//////////////////////////////////////////////////
// GENERATOR
//////////////////////////////////////////////////

class generator;

    transaction tr;
    mailbox #(transaction) mbx;

    int count = 0;

    event next;
    event done;

    function new(mailbox #(transaction) mbx);
        this.mbx = mbx;
        tr = new();
    endfunction

    task run();

        repeat(count) begin

            assert(tr.randomize())
            else $fatal(1, "Randomization failed");

            mbx.put(tr);

            $display("[GEN] : OPER : %0d", tr.oper);

            @(next);

        end

        -> done;

    endtask

endclass

//////////////////////////////////////////////////
// DRIVER
//////////////////////////////////////////////////

class driver;

    virtual fifo_if fif;
    mailbox #(transaction) mbx;
    transaction tr;

    function new(mailbox #(transaction) mbx);
        this.mbx = mbx;
    endfunction

    task reset();

        fif.reset <= 1;
        fif.rd <= 0;
        fif.wr <= 0;
        fif.w_data <= 0;

        repeat(5) @(posedge fif.clk);

        fif.reset <= 0;

        $display("[DRV] : RESET DONE");

    endtask

    task write();

        @(posedge fif.clk);

        fif.wr <= 1;
        fif.rd <= 0;
        fif.w_data <= $urandom_range(10, 1);

        @(posedge fif.clk);

        fif.wr <= 0;

        $display("[DRV] : WRITE DATA : %0d", fif.w_data);

        @(posedge fif.clk);

    endtask

    task read();

        @(posedge fif.clk);

        fif.rd <= 1;
        fif.wr <= 0;

        @(posedge fif.clk);

        fif.rd <= 0;

        $display("[DRV] : READ DATA");

        @(posedge fif.clk);

    endtask

    task run();

        forever begin

            mbx.get(tr);

            if(tr.oper == 1)
                write();
            else
                read();

        end

    endtask

endclass

//////////////////////////////////////////////////
// MONITOR
//////////////////////////////////////////////////

class monitor;

    virtual fifo_if fif;
    mailbox #(transaction) mbx;
    transaction tr;

    function new(mailbox #(transaction) mbx);
        this.mbx = mbx;
    endfunction

    task run();

        forever begin

            tr = new();

            repeat(2) @(posedge fif.clk);

            tr.wr = fif.wr;
            tr.rd = fif.rd;
            tr.w_data = fif.w_data;
            tr.r_data = fif.r_data;
            tr.full = fif.full;
            tr.empty = fif.empty;

            @(posedge fif.clk);

            mbx.put(tr);

            $display("[MON] : WR:%b RD:%b DIN:%0d DOUT:%0d FULL:%b EMPTY:%b",
                      tr.wr, tr.rd, tr.w_data,
                      tr.r_data, tr.full, tr.empty);

        end

    endtask

endclass

//////////////////////////////////////////////////
// SCOREBOARD
//////////////////////////////////////////////////

class scoreboard;

    mailbox #(transaction) mbx;
    transaction tr;

    event next;

    logic [7:0] din[$];
    logic [7:0] temp;

    int err = 0;

    function new(mailbox #(transaction) mbx);
        this.mbx = mbx;
    endfunction

    task run();

        forever begin

            mbx.get(tr);

            // Check full and empty flags

            if(tr.full !== (din.size() == 8)) begin
                $error("[SCO] : FULL FLAG ERROR");
                err++;
            end

            if(tr.empty !== (din.size() == 0)) begin
                $error("[SCO] : EMPTY FLAG ERROR");
                err++;
            end

            // Write operation

            if(tr.wr == 1) begin

                if(din.size() < 8) begin

                    din.push_front(tr.w_data);

                    $display("[SCO] : DATA STORED : %0d",
                              tr.w_data);

                end
                else begin

                    $display("[SCO] : FIFO IS FULL");

                end

            end

            // Read operation

            if(tr.rd == 1) begin

                if(din.size() != 0) begin

                    temp = din.pop_back();

                    if(tr.r_data === temp)
                        $display("[SCO] : DATA MATCH");

                    else begin

                        $error("[SCO] : DATA MISMATCH");
                        err++;

                    end

                end
                else begin

                    $display("[SCO] : FIFO IS EMPTY");

                end

            end

            $display("[SCO] : QUEUE : %p", din);
            $display("--------------------------------");

            -> next;

        end

    endtask

endclass

//////////////////////////////////////////////////
// ENVIRONMENT
//////////////////////////////////////////////////

class environment;

    generator gen;
    driver drv;
    monitor mon;
    scoreboard sco;

    mailbox #(transaction) gdmbx;
    mailbox #(transaction) msmbx;

    event nextgs;

    virtual fifo_if fif;

    function new(virtual fifo_if fif);

        gdmbx = new();
        msmbx = new();

        gen = new(gdmbx);
        drv = new(gdmbx);

        mon = new(msmbx);
        sco = new(msmbx);

        this.fif = fif;

        drv.fif = this.fif;
        mon.fif = this.fif;

        gen.next = nextgs;
        sco.next = nextgs;

    endfunction

    task pre_test();
        drv.reset();
    endtask

    task test();

        fork

            gen.run();
            drv.run();
            mon.run();
            sco.run();

        join_any

        disable fork;

    endtask

    task post_test();

        $display("--------------------------------");
        $display("ERROR COUNT : %0d", sco.err);
        $display("--------------------------------");

        $finish();

    endtask

    task run();

        pre_test();
        test();
        post_test();

    endtask

endclass

//////////////////////////////////////////////////
// TOP MODULE
//////////////////////////////////////////////////

module fifo_tb;

    fifo_if fif();

    fifo dut (

        .clk    (fif.clk),
        .reset  (fif.reset),
        .rd     (fif.rd),
        .wr     (fif.wr),
        .full   (fif.full),
        .empty  (fif.empty),
        .w_data (fif.w_data),
        .r_data (fif.r_data)

    );

    initial fif.clk = 0;

    always #10 fif.clk = ~fif.clk;

    environment env;

    initial begin

        env = new(fif);
        env.gen.count = 100;
        env.run();

    end

    initial begin

        $dumpfile("dump.vcd");
        $dumpvars;

    end

    initial begin
        #100000;
        $fatal(1, "Simulation timeout");
    end

endmodule