// Structural integration. State and protocol logic live in the child modules.
module apb_uart_core (
    input wire pclk, presetn, psel, penable, pwrite,
    input wire [11:0] paddr,
    input wire [3:0] pstrb,
    input wire [31:0] pwdata,
    output wire pready, pslverr,
    output wire [31:0] prdata,
    input wire rx, cts_n,
    output wire tx, rts_n, irq,
    output wire tx_done, rx_done, parity_err
);
    wire [7:0] tx_data, rx_shift;
    wire [6:0] cfg;
    wire [15:0] baud;
    wire [2:0] ier;
    wire soft_reset, reset_hold, start_tx, write_cfg, write_baud;
    wire tick, rx_sync, cts_sync, rx_busy, rx_complete;
    wire rx_parity_bad, rx_frame_bad, frame_err, overrun;

    sync_2ff u_rx_sync (
        .pclk(pclk),
        .presetn(presetn),
        .din(rx),
        .dout(rx_sync)
    );
    sync_2ff u_cts_sync (
        .pclk(pclk),
        .presetn(presetn),
        .din(cts_n),
        .dout(cts_sync)
    );
    apb_regs u_apb_regs (
        .pclk(pclk),
        .presetn(presetn),
        .psel(psel),
        .penable(penable),
        .pwrite(pwrite),
        .paddr(paddr),
        .pstrb(pstrb),
        .pwdata(pwdata),
        .pready(pready),
        .pslverr(pslverr),
        .prdata(prdata),
        .tx_done(tx_done),
        .rx_busy(rx_busy),
        .rx_complete(rx_complete),
        .rx_shift(rx_shift),
        .rx_parity_bad(rx_parity_bad),
        .rx_frame_bad(rx_frame_bad),
        .tx_data(tx_data),
        .cfg(cfg),
        .baud(baud),
        .ier(ier),
        .rx_done(rx_done),
        .parity_err(parity_err),
        .frame_err(frame_err),
        .overrun(overrun),
        .soft_reset(soft_reset),
        .start_tx(start_tx),
        .write_cfg(write_cfg),
        .write_baud(write_baud),
        .reset_hold(reset_hold)
    );
    baud_timing u_baud_timing (
        .pclk(pclk),
        .presetn(presetn),
        .soft_reset(soft_reset),
        .write_baud(write_baud),
        .baud(baud),
        .tick(tick)
    );
    uart_tx u_uart_tx (
        .pclk(pclk),
        .presetn(presetn),
        .soft_reset(soft_reset),
        .tick(tick),
        .start_tx(start_tx),
        .cts_sync(cts_sync),
        .tx_data(tx_data),
        .cfg(cfg),
        .tx(tx),
        .tx_done(tx_done)
    );
    uart_rx u_uart_rx (
        .pclk(pclk),
        .presetn(presetn),
        .soft_reset(soft_reset),
        .tick(tick),
        .rx_sync(rx_sync),
        .write_cfg(write_cfg),
        .write_baud(write_baud),
        .cfg(cfg),
        .rx_busy(rx_busy),
        .rx_complete(rx_complete),
        .rx_shift(rx_shift),
        .rx_parity_bad(rx_parity_bad),
        .rx_frame_bad(rx_frame_bad)
    );
    irq_ctrl u_irq_ctrl (
        .pclk(pclk),
        .presetn(presetn),
        .soft_reset(soft_reset),
        .ier(ier),
        .tx_done(tx_done),
        .rx_done(rx_done),
        .parity_err(parity_err),
        .frame_err(frame_err),
        .overrun(overrun),
        .irq(irq)
    );
    rts_ctrl u_rts_ctrl (
        .pclk(pclk),
        .presetn(presetn),
        .reset_hold(reset_hold),
        .rx_dis(cfg[6]),
        .rx_done(rx_done),
        .rts_n(rts_n)
    );
endmodule
