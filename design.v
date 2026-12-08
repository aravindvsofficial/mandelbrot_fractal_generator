`timescale 1ns/1ps

module pixel_gen #(
    parameter WIDTH  = 160,
    parameter HEIGHT = 120
)(
    input  wire               clk,
    input  wire               rst_n,
    input  wire signed [31:0] start_re,
    input  wire signed [31:0] start_im,
    input  wire signed [31:0] step_size,
    input  wire               core_ready,
    output reg                coord_valid,
    output reg  signed [31:0] c_re,
    output reg  signed [31:0] c_im,
    output reg                frame_done
);
    reg [15:0] x;
    reg [15:0] y;

    wire step_en = coord_valid && core_ready && !frame_done;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            x           <= 16'd0;
            y           <= 16'd0;
            c_re        <= start_re;
            c_im        <= start_im;
            coord_valid <= 1'b0;
            frame_done  <= 1'b0;
        end else begin
            if (!frame_done) begin
                coord_valid <= 1'b1;
            end

            if (step_en) begin
                if (x == WIDTH - 1) begin
                    x    <= 16'd0;
                    c_re <= start_re;

                    if (y == HEIGHT - 1) begin
                        y           <= 16'd0;
                        coord_valid <= 1'b0;
                        frame_done  <= 1'b1;
                    end else begin
                        y    <= y + 16'd1;
                        c_im <= c_im - step_size;
                    end
                end else begin
                    x    <= x + 16'd1;
                    c_re <= c_re + step_size;
                end
            end
        end
    end
endmodule

module mandelbrot_core #(
    parameter MAX_ITER = 64
)(
    input  wire               clk,
    input  wire               rst_n,
    input  wire               coord_valid,
    input  wire signed [31:0] c_re,
    input  wire signed [31:0] c_im,
    output wire               core_ready,
    output reg                pixel_valid,
    output reg  [7:0]         iter_out
);
    localparam IDLE = 1'b0;
    localparam BUSY = 1'b1;

    reg state;
    reg signed [31:0] c_re_reg, c_im_reg;
    reg signed [31:0] z_re, z_im;
    reg [7:0]         iter;

    assign core_ready = (state == IDLE);

    wire signed [63:0] z_re_sq_full = z_re * z_re;
    wire signed [63:0] z_im_sq_full = z_im * z_im;
    wire signed [63:0] z_re_im_full = z_re * z_im;

    wire signed [31:0] z_re_sq = z_re_sq_full[59:28];
    wire signed [31:0] z_im_sq = z_im_sq_full[59:28];
    wire signed [31:0] two_z_re_im = z_re_im_full[58:27];

    wire signed [31:0] mag_sq = z_re_sq + z_im_sq;
    wire escaped = (mag_sq > 32'sh4000_0000) || (z_re_sq < 0) || (z_im_sq < 0);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= IDLE;
            pixel_valid <= 1'b0;
            iter_out    <= 8'd0;
            c_re_reg    <= 32'd0;
            c_im_reg    <= 32'd0;
            z_re        <= 32'd0;
            z_im        <= 32'd0;
            iter        <= 8'd0;
        end else begin
            pixel_valid <= 1'b0; 

            case (state)
                IDLE: begin
                    if (coord_valid) begin
                        c_re_reg <= c_re;
                        c_im_reg <= c_im;
                        z_re     <= 32'd0;
                        z_im     <= 32'd0;
                        iter     <= 8'd0;
                        state    <= BUSY;
                    end
                end

                BUSY: begin
                    if (escaped || (iter == MAX_ITER - 1)) begin
                        iter_out    <= iter;
                        pixel_valid <= 1'b1;
                        state       <= IDLE;
                    end else begin
                        z_re <= z_re_sq - z_im_sq + c_re_reg;
                        z_im <= two_z_re_im + c_im_reg;
                        iter <= iter + 8'd1;
                    end
                end
            endcase
        end
    end
endmodule

module color_lut #(
    parameter MAX_ITER = 64
)(
    input  wire       clk,
    input  wire       rst_n,
    input  wire       valid_in,
    input  wire [7:0] iter,
    output reg        pixel_valid,
    output reg  [7:0] r,
    output reg  [7:0] g,
    output reg  [7:0] b
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pixel_valid <= 1'b0;
            r <= 8'd0; g <= 8'd0; b <= 8'd0;
        end else begin
            pixel_valid <= valid_in;
            if (iter == MAX_ITER - 1) begin
                r <= 8'd0;
                g <= 8'd0;
                b <= 8'd0;
            end else begin
                r <= iter << 3;
                g <= iter << 2;
                b <= 8'd64 + (iter << 2);
            end
        end
    end
endmodule
