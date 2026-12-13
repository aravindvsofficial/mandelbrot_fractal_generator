
# Mandelbrot Fractal Generator in Verilog (RTL Design + Testbench)

A hardware-based Mandelbrot Fractal Generator implemented in Verilog using a modular RTL architecture consisting of a Pixel Coordinate Generator, Mandelbrot Computation Core, and Color Look-Up Table (LUT). Uses Q4.28 fixed-point arithmetic to perform complex-number calculations and generate a 640 × 480 RGB fractal image. Demonstrates fixed-point arithmetic, FSM-based RTL design, sequential computation, and simulation-based image generation.

## 📁 Files Included

| File | Description |
|---|---|
| `design.v` | Generates pixel coordinates for the fractal |
| `testbench.v` | Testbench for complete design verification |
| `generated_fractal.png` | final Mandelbrot generated fractal |
| `output.ppm` | Generated Mandelbrot fractal points |

# RTL Design

A modular and synthesizable Mandelbrot fractal generator built using Verilog. The design uses a Pixel Coordinate Generator to traverse the complex plane, a Mandelbrot Core to perform iterative complex-number calculations using the equation:

**Z(n+1) = Z(n)² + C**

and a Color LUT to convert iteration counts into RGB pixel values.

The design uses Q4.28 fixed-point representation for arithmetic operations, with an escape threshold of 4.0 and a configurable maximum iteration count.

**View the full file:** `design.v`

# Testbench

A Verilog testbench that generates the system clock, applies reset, instantiates all RTL modules, and simulates the complete fractal generation process. The design processes a 640 × 480 pixel frame and writes the resulting 24-bit RGB data into a binary PPM image (`output.ppm`).

The generated image can be viewed using any image viewer that supports PPM format.

**View the full file:** `testbench.v`

# Conclusion

This project demonstrates the implementation of a Mandelbrot Fractal Generator using Verilog HDL and fixed-point arithmetic. By combining coordinate generation, iterative complex-number computation, escape detection, and RGB color mapping, the design provides practical experience with RTL architecture, signed arithmetic, sequential logic, and testbench development.

It also explores how mathematical algorithms can be translated into hardware-oriented digital designs, providing a foundation for further FPGA implementation and hardware optimization.
