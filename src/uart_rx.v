// uart_rx: single-clock APB-UART specification 1.1.
module uart_rx (
    input wire pclk, presetn, soft_reset, tick, rx_sync, write_cfg, write_baud,
    input wire [6:0] cfg,
    output wire rx_busy, rx_complete,
    output reg [7:0] rx_shift,
    output reg rx_parity_bad,
    output wire rx_frame_bad
);
    localparam [2:0] IDLE=0, START=2, DATA=3, PARITY=4, STOP=5;
    reg [2:0] rx_state, rx_idx;
    reg [3:0] rx_phase;
    reg rx_prev, rx_parity, rx_stop_bad, rx_second_stop;
    // Ghi nhận cfg[5] (tx_dis) không dùng trong RX; cfg[6] (rx_dis) điều khiển việc tắt RX.
    wire unused_cfg = &{1'b0, cfg[5]};
    wire [2:0] last_bit = 3'd4 + {1'b0,cfg[1:0]};
    wire rx_sample = tick && rx_phase == 4'd7;
    assign rx_busy = rx_state != IDLE && rx_state != START;
    assign rx_complete = rx_sample && rx_state == STOP && (!cfg[2] || rx_second_stop);
    assign rx_frame_bad = rx_stop_bad || !rx_sync;
    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            rx_prev <= 1'b1;
            rx_state <= IDLE;
            rx_phase <= 4'd0;
            rx_idx <= 3'd0;
            rx_shift <= 8'd0;
            rx_parity <= 1'b0;
            rx_parity_bad <= 1'b0;
            rx_stop_bad <= 1'b0;
            rx_second_stop <= 1'b0;
        end else if (soft_reset) begin
            rx_prev <= 1'b1;
            rx_state <= IDLE;
            rx_phase <= 4'd0;
            rx_idx <= 3'd0;
            rx_shift <= 8'd0;
            rx_parity <= 1'b0;
            rx_parity_bad <= 1'b0;
            rx_stop_bad <= 1'b0;
            rx_second_stop <= 1'b0;
        end else if (write_cfg || write_baud) begin
            rx_state <= IDLE;
            rx_prev <= rx_sync;
        end else if (tick) begin
            rx_prev <= rx_sync;
            if (rx_state == IDLE) begin
                if (!cfg[6] && rx_prev && !rx_sync) begin
                    rx_state <= START;
                    rx_phase <= 4'd0;
                    rx_idx <= 3'd0;
                    rx_shift <= 8'd0;
                    rx_parity <= !cfg[4];
                    rx_parity_bad <= 1'b0;
                    rx_stop_bad <= 1'b0;
                    rx_second_stop <= 1'b0;
                end
            end else begin
                rx_phase <= rx_phase + 4'd1;
                if (rx_sample) begin
                    case (rx_state)
                        START: rx_state <= rx_sync ? IDLE : DATA;
                        DATA: begin
                            rx_shift[rx_idx] <= rx_sync;
                            rx_parity <= rx_parity ^ rx_sync;
                            if (rx_idx == last_bit) rx_state <= cfg[3] ? PARITY : STOP;
                            else rx_idx <= rx_idx + 3'd1;
                        end
                        PARITY: begin
                            rx_parity_bad <= rx_sync != rx_parity;
                            rx_state <= STOP;
                        end
                        STOP: begin
                            rx_stop_bad <= rx_stop_bad || !rx_sync;
                            if (rx_complete) rx_state <= IDLE;
                            else rx_second_stop <= 1'b1;
                        end
                        default: rx_state <= IDLE;
                    endcase
                end
            end
        end
    end
endmodule
