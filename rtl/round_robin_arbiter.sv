`timescale 1ns/1ps
// Four-requester rotating-priority arbiter with transaction ownership lock.
module round_robin_arbiter(
    input  wire clk,
    input  wire rst,
    input  wire [3:0] req,
    input  wire done,
    output reg [3:0] grant
);
    reg [1:0] priority_ptr;
    reg [3:0] owner;
    integer offset, idx;
    always @* begin
        grant=4'b0; idx=0;
        if(!rst) begin
            if(owner!=0) grant=owner;
            else begin
                for(offset=0;offset<4;offset=offset+1) begin
                    idx=(priority_ptr+offset)%4;
                    if(grant==0 && req[idx]) grant[idx]=1'b1;
                end
            end
        end
    end
    always @(posedge clk or posedge rst) begin
        if(rst) begin priority_ptr<=0;owner<=0;end
        else if(grant!=0) begin
            if(done) begin
                case(grant)
                    4'b0001: priority_ptr<=2'd1;
                    4'b0010: priority_ptr<=2'd2;
                    4'b0100: priority_ptr<=2'd3;
                    4'b1000: priority_ptr<=2'd0;
                    default: priority_ptr<=priority_ptr;
                endcase
                owner<=0;
            end else owner<=grant;
        end
    end
endmodule
