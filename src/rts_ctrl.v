// Active-low receive readiness, including the reset recovery interval.
module rts_ctrl (
    input wire pclk, presetn, reset_hold, rx_dis, rx_done,
    output wire rts_n
);
    // SI-09: keep RTS high through the first post-reset clock sample.
    reg reset_pending;
    always @(posedge pclk or negedge presetn) begin
        if (!presetn) reset_pending <= 1'b1;
        else reset_pending <= 1'b0;
    end

    assign rts_n = !presetn || reset_pending || reset_hold || rx_dis || rx_done;
endmodule
