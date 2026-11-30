// Active-low receive readiness, including the reset recovery interval.
module rts_ctrl (
    input wire presetn, reset_hold, rx_dis, rx_done,
    output wire rts_n
);
    assign rts_n = !presetn || reset_hold || rx_dis || rx_done;
endmodule
