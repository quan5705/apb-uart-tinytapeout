// Level interrupt, registered with one pclk of latency.
module irq_ctrl (
    input wire pclk, presetn, soft_reset,
    input wire [2:0] ier,
    input wire tx_done, rx_done, parity_err, frame_err, overrun,
    output reg irq
);
    always @(posedge pclk or negedge presetn) begin
        if (!presetn) irq <= 1'b0;
        else if (soft_reset) irq <= 1'b0;
        else irq <= (ier[0] && tx_done) || (ier[1] && rx_done) ||
                    (ier[2] && (parity_err || frame_err || overrun));
    end
endmodule
