`timescale 1ns/1ps
module tb_round_robin;
    reg clk=0; always #5 clk=~clk;
    reg rst=1, done=0;
    reg [3:0] req=0;
    wire [3:0] grant;
    round_robin_arbiter dut(.clk(clk),.rst(rst),.req(req),.done(done),.grant(grant));
    integer ptr=0,i,n,idx,seed=32'h3aa27191;
    reg [3:0] locked=0, exp=0;
    integer cycles=0,completed=0;
    task automatic cycle(input [3:0] requests,input bit finish_transfer);
        integer k,j;
        begin
            @(negedge clk); req=requests;done=finish_transfer;
            exp=locked;
            if(exp==0) for(k=0;k<4;k=k+1) begin j=(ptr+k)%4;if(exp==0&&req[j]) exp[j]=1;end
            #1;
            if(grant!==exp) $fatal(1,"cycle=%0d req=%b grant=%b expected=%b",cycles,req,grant,exp);
            if((grant & (grant-1))!=0) $fatal(1,"Non-one-hot grant");
            @(posedge clk);
            if(exp!=0) begin
                if(done) begin
                    for(k=0;k<4;k=k+1) if(exp[k]) ptr=(k+1)%4;
                    locked=0;completed=completed+1;
                end else locked=exp;
            end
            cycles=cycles+1;
            #1;
        end
    endtask
    initial begin
        $dumpfile("build/arbiter.vcd");$dumpvars(0,tb_round_robin);
        repeat(2) @(negedge clk);rst=0;
        cycle(4'b0000,1); // done while idle ignored
        for(i=0;i<16;i=i+1) cycle(4'b1111,1); // 0,1,2,3 repeated
        for(i=0;i<8;i=i+1) cycle(4'b1010,1); // 1,3 repeated
        cycle(4'b0100,0); // lock requester 2
        cycle(4'b1111,0); // new contenders cannot preempt an owner
        cycle(4'b0100,1);
        cycle(4'b0000,0);
        for(n=0;n<300;n=n+1) begin
            // Random arrivals; keep owner asserted until done.
            cycle(($random(seed)&15)|locked, ($random(seed)&3)!=0);
        end
        if(locked!=0) cycle(locked,1);
        @(negedge clk);rst=1;req=4'b1111;done=0;#1;
        if(grant!==0) $fatal(1,"Grant not reset");
        @(negedge clk);rst=0;ptr=0;locked=0;
        cycle(4'b1111,1);
        $display("PASS: %0d checked cycles, %0d completed transactions",cycles,completed);
        $finish;
    end
    initial begin #200000; $fatal(1,"Global timeout"); end
endmodule
