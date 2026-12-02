module apb_uart (
    input wire pclk, presetn, psel, penable, pwrite,
    input wire [11:0] paddr,
    input wire [3:0] pstrb,
    input wire [31:0] pwdata,
    output wire pready, pslverr,
    output wire [31:0] prdata,
    input wire rx, cts_n,
    output wire tx, rts_n, irq
);
    wire tx_done, rx_done, parity_err;
    // Gom các cờ không đưa ra cổng APB vào unused_status; CPU đọc chúng qua thanh ghi STAT.
    wire unused_status = &{1'b0, tx_done, rx_done, parity_err};
    apb_uart_core core (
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
        .rx(rx),
        .cts_n(cts_n),
        .tx(tx),
        .rts_n(rts_n),
        .irq(irq),
        .tx_done(tx_done),
        .rx_done(rx_done),
        .parity_err(parity_err)
    );
endmodule

