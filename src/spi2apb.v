module spi2apb (
    input wire pclk, presetn, spi_cs_n, spi_sclk, spi_mosi,
    output wire spi_miso,
    output wire psel, penable,
    output reg pwrite,
    output reg [11:0] paddr,
    output wire [3:0] pstrb,
    output reg [31:0] pwdata,
    input wire [31:0] prdata,
    input wire pready, pslverr
);
    localparam [1:0] APB_IDLE=0, APB_SETUP=1, APB_ACCESS=2;
    reg cs_meta, cs_sync, sclk_meta, sclk_sync, sclk_prev, mosi_meta, mosi_sync;
    reg [5:0] bit_count;
    reg [7:0] command_bits;
    // Ghi nhận command_bits[7] không cần đọc; bit R/W đã được chốt từ command_bits[6] khi bit_count=7.
    wire unused_command_bit = &{1'b0, command_bits[7]};
    reg cmd_error, apb_error, miso_bit;
    reg [31:0] response;
    reg [1:0] bus_state;
    wire [4:0] response_index = 5'd31 - bit_count[4:0] + 5'd16;

    assign spi_miso = !cs_sync && miso_bit;
    assign psel = bus_state != APB_IDLE;
    assign penable = bus_state == APB_ACCESS;
    assign pstrb = pwrite ? 4'hf : 4'h0;

    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            cs_meta <= 1'b1;
            cs_sync <= 1'b1;
            sclk_meta <= 1'b0;
            sclk_sync <= 1'b0;
            sclk_prev <= 1'b0;
            mosi_meta <= 1'b0;
            mosi_sync <= 1'b0;
        end else begin
            cs_meta <= spi_cs_n;
            cs_sync <= cs_meta;
            sclk_meta <= spi_sclk;
            sclk_sync <= sclk_meta;
            sclk_prev <= sclk_sync;
            mosi_meta <= spi_mosi;
            mosi_sync <= mosi_meta;
        end
    end

    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            bit_count <= 6'd0;
            command_bits <= 8'd0;
            cmd_error <= 1'b0;
            apb_error <= 1'b0;
            miso_bit <= 1'b0;
            response <= 32'd0;
            bus_state <= APB_IDLE;
            pwrite <= 1'b0;
            paddr <= 12'd0;
            pwdata <= 32'd0;
        end else begin
            case (bus_state)
                APB_SETUP: bus_state <= APB_ACCESS;
                APB_ACCESS: if (pready) begin
                    bus_state <= APB_IDLE;
                    apb_error <= pslverr;
                    response <= pwrite ? 32'd0 : prdata;
                end
                default: bus_state <= APB_IDLE;
            endcase

            if (cs_sync) begin
                bit_count <= 6'd0;
                cmd_error <= 1'b0;
                apb_error <= 1'b0;
                response <= 32'd0;
                miso_bit <= 1'b0;
            end else if (sclk_sync && !sclk_prev && bit_count < 6'd56) begin
                bit_count <= bit_count + 6'd1;
                if (bit_count < 6'd8) command_bits <= {command_bits[6:0],mosi_sync};
                if (bit_count == 6'd7) begin
                    pwrite <= command_bits[6];
                    paddr <= {6'd0,command_bits[2:0],mosi_sync,2'b00};
                    cmd_error <= |command_bits[5:3];
                    if (!command_bits[6] && !(|command_bits[5:3]))
                        bus_state <= APB_SETUP;
                end
                if (bit_count >= 6'd16 && bit_count < 6'd48 && pwrite)
                    pwdata <= {pwdata[30:0],mosi_sync};
                if (bit_count == 6'd47 && pwrite && !cmd_error)
                    bus_state <= APB_SETUP;
            end else if (!sclk_sync && sclk_prev) begin
                if (bit_count >= 6'd16 && bit_count < 6'd48)
                    miso_bit <= !cmd_error && !pwrite && response[response_index];
                else if (bit_count == 6'd54) miso_bit <= cmd_error;
                else if (bit_count == 6'd55) miso_bit <= apb_error;
                else miso_bit <= 1'b0;
            end
        end
    end
endmodule
