// baud_timing: single-clock APB-UART specification 1.1.
module baud_timing (
    input wire pclk, presetn, soft_reset, write_baud,
    input wire [15:0] baud,
    output wire tick
);
    reg [11:0] baud_count;
    reg [3:0] baud_acc;
    wire [4:0] baud_sum = {1'b0,baud_acc} + {1'b0,baud[15:12]};
    wire [11:0] baud_limit = baud_sum[4] ? baud[11:0] : baud[11:0]-12'd1;
    assign tick = baud_count == baud_limit;
    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            baud_count <= 12'd0;
            baud_acc <= 4'd0;
        end else if (soft_reset || write_baud) begin
            baud_count <= 12'd0;
            baud_acc <= 4'd0;
        end else if (tick) begin
            baud_count <= 12'd0;
            baud_acc <= baud_sum[3:0];
        end else begin
            baud_count <= baud_count + 12'd1;
        end
    end


endmodule
