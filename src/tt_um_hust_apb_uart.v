module tt_um_hust_apb_uart (
    input wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input wire [7:0] uio_in,
    output wire [7:0] uio_out, uio_oe,
    input wire ena, clk, rst_n
);
    wire psel, penable, pwrite, pready, pslverr;
    wire [11:0] paddr;
    wire [3:0] pstrb;
    wire [31:0] prdata, pwdata;
    // Gom ui_in[7:5], uio_in và ena vào unused_inputs; các chân này không tham gia chế độ UART hiện tại.
    wire unused_inputs = &{1'b0, ui_in[7:5], uio_in, ena};
    assign uio_out = 8'd0;
    assign uio_oe = 8'd0;
    assign uo_out[7] = 1'b0;

    spi2apb bridge (
        clk, rst_n, ui_in[2], ui_in[3], ui_in[4], uo_out[2],
        psel, penable, pwrite, paddr, pstrb, pwdata, prdata, pready, pslverr
    );
    apb_uart_core core (
        clk, rst_n, psel, penable, pwrite, paddr, pstrb, pwdata,
        pready, pslverr, prdata, ui_in[0], ui_in[1], uo_out[0], uo_out[1],
        uo_out[6], uo_out[3], uo_out[4], uo_out[5]
    );
endmodule
