// Synchronize one asynchronous input. Both stages use pclk.
module sync_2ff (
    input wire pclk, presetn, din,
    output reg dout
);
    reg meta;
    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            meta <= 1'b1;
            dout <= 1'b1;
        end else begin
            meta <= din;
            dout <= meta;
        end
    end
endmodule
