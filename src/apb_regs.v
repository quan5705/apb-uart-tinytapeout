// apb_regs: single-clock APB-UART specification 1.1.
module apb_regs (
    input wire pclk, presetn, psel, penable, pwrite,
    input wire [11:0] paddr,
    input wire [3:0] pstrb,
    input wire [31:0] pwdata,
    output wire pready, pslverr,
    output reg [31:0] prdata,
    input wire tx_done, rx_busy, rx_complete,
    input wire [7:0] rx_shift,
    input wire rx_parity_bad, rx_frame_bad,
    output reg [7:0] tx_data,
    output reg [6:0] cfg,
    output reg [15:0] baud,
    output reg [2:0] ier,
    output reg rx_done, parity_err, frame_err, overrun,
    output wire soft_reset, start_tx, write_cfg, write_baud,
    output reg reset_hold
);
    localparam [11:0] TXDATA=12'h000, RXDATA=12'h004, CFG=12'h008,
                      CTRL=12'h00c, STAT=12'h010, BAUD=12'h014, IER=12'h018;
    reg [7:0] rx_data;
    // Gom pwdata[31:16] vào unused_pwdata; mọi trường thanh ghi ghi được đều nằm trong 16 bit thấp.
    wire unused_pwdata = &{1'b0, pwdata[31:16]};
    wire unused_pstrb = &{1'b0, pstrb[3:2]};
    wire access = presetn && !reset_hold && psel && penable;
    assign soft_reset = access && pwrite && paddr == CTRL && pstrb[1] && pwdata[8];
    wire start_cmd = pstrb[0] && pwdata[0];
    wire [15:0] baud_next = {pstrb[1] ? pwdata[15:8] : baud[15:8],
                             pstrb[0] ? pwdata[7:0] : baud[7:0]};
    reg error;
    wire write_ok = access && pwrite && !error;
    wire read_rx = access && !pwrite && paddr == RXDATA;
    assign write_baud = write_ok && paddr == BAUD && (|pstrb[1:0]);
    assign write_cfg = write_ok && paddr == CFG && pstrb[0];

    assign pready = 1'b1;
    assign pslverr = access && error;
    assign start_tx = write_ok && paddr == CTRL && start_cmd;
    always @* begin
        error = 1'b0;
        case (paddr)
            TXDATA: error = pwrite && pstrb[0] && !tx_done;
            RXDATA, STAT: error = pwrite;
            CTRL: error = pwrite && !soft_reset && start_cmd && !tx_done;
            CFG: error = pwrite && pstrb[0] && (!tx_done || rx_busy);
            BAUD: error = pwrite && (|pstrb[1:0]) &&
                          (!tx_done || rx_busy || baud_next[11:0] == 12'd0);
            IER: error = 1'b0;
            default: error = 1'b1;
        endcase
    end

    always @* begin
        prdata = 32'd0;
        if (access && !pwrite) begin
            case (paddr)
                TXDATA: prdata = {24'd0,tx_data};
                RXDATA: prdata = {24'd0,rx_data};
                CFG: prdata = {25'd0,cfg};
                STAT: prdata = {24'd0,overrun,frame_err,cfg[6:5],
                                rx_busy,parity_err,rx_done,tx_done};
                BAUD: prdata = {16'd0,baud};
                IER: prdata = {29'd0,ier};
                default: prdata = 32'd0;
            endcase
        end
    end

    always @(posedge pclk or negedge presetn) begin
        if (!presetn) reset_hold <= 1'b0;
        else reset_hold <= soft_reset;
    end

    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            tx_data <= 8'd0;
            rx_data <= 8'd0;
            cfg <= 7'd0;
            baud <= 16'h900d;
            ier <= 3'd0;
            rx_done <= 1'b0;
            parity_err <= 1'b0;
            frame_err <= 1'b0;
            overrun <= 1'b0;
        end else if (soft_reset) begin
            tx_data <= 8'd0;
            rx_data <= 8'd0;
            cfg <= 7'd0;
            baud <= 16'h900d;
            ier <= 3'd0;
            rx_done <= 1'b0;
            parity_err <= 1'b0;
            frame_err <= 1'b0;
            overrun <= 1'b0;
        end else begin
            if (write_cfg) cfg <= pwdata[6:0];
            if (write_baud) baud <= baud_next;
            if (write_ok && pstrb[0] && paddr == TXDATA) tx_data <= pwdata[7:0];
            if (write_ok && pstrb[0] && paddr == IER) ier <= pwdata[2:0];

            if (read_rx) begin
                rx_done <= 1'b0;
                parity_err <= 1'b0;
                frame_err <= 1'b0;
                overrun <= 1'b0;
            end
            // A simultaneous read consumes the old byte and frees its slot.
            if (rx_complete) begin
                if (rx_done && !read_rx) begin
                    overrun <= 1'b1;
                end else begin
                    rx_data <= rx_shift;
                    rx_done <= 1'b1;
                    parity_err <= rx_parity_bad;
                    frame_err <= rx_frame_bad;
                end
            end
        end
    end


endmodule
