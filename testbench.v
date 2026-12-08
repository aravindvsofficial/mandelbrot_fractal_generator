`timescale 1ns/1ps

module tb_pixel_gen;
    localparam WIDTH    = 640;
    localparam HEIGHT   = 480;
    localparam MAX_ITER = 128;

    reg clk = 0;
    reg rst_n = 0;

    wire signed [31:0] start_re  = -32'sd671088640; // -2.5
    wire signed [31:0] start_im  =  32'sd335544320; // +1.25
    wire signed [31:0] step_size =  32'sd5592405;   // ~0.020833

    wire               core_ready;
    wire               coord_valid;
    wire signed [31:0] c_re;
    wire signed [31:0] c_im;
    wire               frame_done;

    wire       iter_valid;
    wire [7:0] iter_count;
    wire       pixel_valid;
    wire [7:0] r, g, b;

    always #5 clk = ~clk;

    pixel_gen #(.WIDTH(WIDTH), .HEIGHT(HEIGHT)) u_gen (
        .clk(clk), .rst_n(rst_n),
        .start_re(start_re), .start_im(start_im), .step_size(step_size),
        .core_ready(core_ready), .coord_valid(coord_valid),
        .c_re(c_re), .c_im(c_im), .frame_done(frame_done)
    );

    mandelbrot_core #(.MAX_ITER(MAX_ITER)) u_core (
        .clk(clk), .rst_n(rst_n),
        .coord_valid(coord_valid), .c_re(c_re), .c_im(c_im),
        .core_ready(core_ready), .pixel_valid(iter_valid), .iter_out(iter_count)
    );

    color_lut #(.MAX_ITER(MAX_ITER)) u_color (
        .clk(clk), .rst_n(rst_n),
        .valid_in(iter_valid), .iter(iter_count),
        .pixel_valid(pixel_valid), .r(r), .g(g), .b(b)
    );

    integer file;
    integer pixel_count = 0;

    initial begin
        file = $fopen("output.ppm", "w");
        $fwrite(file, "P3\n%0d %0d\n255\n", WIDTH, HEIGHT);
        #20 rst_n = 1;
    end

    always @(posedge clk) begin
        if (rst_n && pixel_valid) begin
            $fwrite(file, "%0d %0d %0d\n", r, g, b);
            pixel_count <= pixel_count + 1;

            if ((pixel_count % WIDTH) % 2 == 0 && (pixel_count / WIDTH) % 4 == 0) begin
                if (r == 0 && g == 0 && b == 0)
                    $write("@"); // Inside the Mandelbrot set
                else if (r > 128)
                    $write("+"); // Close to the boundary
                else if (r > 32)
                    $write("."); // Medium escape speed
                else
                    $write(" "); // Escaped immediately
            end
            if ((pixel_count % WIDTH) == WIDTH - 1 && (pixel_count / WIDTH) % 4 == 0) begin
                $write("\n");
            end
        end

        if (pixel_count == WIDTH * HEIGHT) begin
            $display("Success! Rendered %0d Mandelbrot pixels", pixel_count);
            $fclose(file);
            $finish;
        end
    end
endmodule
