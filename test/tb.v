`timescale 1ns/1ps
`default_nettype none
module tb;
    reg clk, rst_n, ena;
    reg [7:0] ui_in, uio_in;
    wire [7:0] uo_out, uio_out, uio_oe;
    reg tb_complete;
    integer tb_errors;
    reg [7:0] received, status;
    reg [31:0] baud_value;
`ifdef GL_TEST
    wire VPWR = 1'b1;
    wire VGND = 1'b0;
`endif
    tt_um_hust_apb_uart user_project (
`ifdef GL_TEST
        .VPWR(VPWR), .VGND(VGND),
`endif
        .clk(clk), .rst_n(rst_n), .ena(ena),
        .ui_in(ui_in), .uo_out(uo_out), .uio_in(uio_in),
        .uio_out(uio_out), .uio_oe(uio_oe)
    );

    // Đảo clk mỗi 20 ns để tạo clock hệ thống 25 MHz.
    initial clk = 1'b0;
    always #20 clk = ~clk;

    // Đổi MOSI khi SCLK thấp rồi lấy mẫu MISO trước cạnh lên.
    // Chừa 8 chu kỳ clk mỗi nửa bit để bộ đồng bộ SPI có thời gian lấy mẫu.
    task spi_byte;
        input [7:0] send_data;
        output [7:0] read_data;
        integer bit_index;
        begin
            read_data = 8'd0;
            for (bit_index = 7; bit_index >= 0; bit_index = bit_index - 1) begin
                ui_in[4] = send_data[bit_index];
                repeat (8) @(negedge clk);
                read_data[bit_index] = uo_out[2];
                ui_in[3] = 1'b1;
                repeat (8) @(negedge clk);
                ui_in[3] = 1'b0;
            end
        end
    endtask

    // Reset DUT, kiểm tra mức nhàn rỗi rồi đọc BAUD qua SPI.
    // Chỉ kiểm tra tích hợp wrapper; regression đầy đủ nằm trong Code/tb.
    initial begin
        tb_complete = 1'b0;
        tb_errors = 0;
        rst_n = 1'b0;
        ena = 1'b1;
        ui_in = 8'h07;
        uio_in = 8'd0;
        repeat (10) @(negedge clk);
        rst_n = 1'b1;
        repeat (10) @(negedge clk);
        if (uo_out !== 8'h09 || uio_out !== 8'h00 || uio_oe !== 8'h00) begin
            tb_errors = tb_errors + 1;
            $display("FAIL reset idle: uo_out=%h uio_out=%h uio_oe=%h", uo_out, uio_out, uio_oe);
        end
        ui_in[2] = 1'b0;
        repeat (8) @(negedge clk);
        spi_byte(8'h05, received);
        spi_byte(8'h00, received);
        spi_byte(8'h00, received); baud_value[31:24] = received;
        spi_byte(8'h00, received); baud_value[23:16] = received;
        spi_byte(8'h00, received); baud_value[15:8] = received;
        spi_byte(8'h00, received); baud_value[7:0] = received;
        spi_byte(8'h00, status);
        ui_in[2] = 1'b1;
        repeat (8) @(negedge clk);
        if (baud_value !== 32'h0000900d || status !== 8'h00) begin
            tb_errors = tb_errors + 1;
            $display("FAIL SPI BAUD: data=%h status=%h", baud_value, status);
        end
        if (tb_errors == 0) $display("PASS UART wrapper integration: reset and SPI BAUD read");
        tb_complete = 1'b1;
    end
endmodule
`default_nettype wire
