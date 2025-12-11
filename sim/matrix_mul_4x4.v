module matrix_mul_4x4 (
    input clk,
    // Input matrices flattened (4x4 elements each)
    input [127:0] flat_A,
    input [127:0] flat_B,
    // Output matrix flattened (4x4 elements)
    output [319:0] flat_C
);
    // Unflatten input matrices
    wire signed [7:0] A[0:3][0:3];
    wire signed [7:0] B[0:3][0:3];
    wire signed [19:0] C[0:3][0:3];

    genvar i, j;
    generate
        // Unpacking A & B
        for (i = 0; i < 4; i=i+1) begin
            for(j=0; j<4; j=j+1) begin
                assign A[i][j] = flat_A[(i*4+j)*8 +: 8];
                assign B[i][j] = flat_B[(i*4+j)*8 +: 8];
                // Packing C output
                assign flat_C[(i*4+j)*20 +: 20] = C[i][j];
            end
        end

        // Instantiate 16 dot_product_4 modules for each element of C
        // C[i][j] = Row i of A dot Column j of B
        for(i = 0; i < 4; i=i+1) begin
            for(j = 0; j < 4; j=j+1) begin
                dot_product_4 dp (
                    .clk(clk),
                    .a0(A[i][0]), .a1(A[i][1]), .a2(A[i][2]), .a3(A[i][3]),
                    .b0(B[0][j]), .b1(B[1][j]), .b2(B[2][j]), .b3(B[3][j]),
                    .result(C[i][j])
                );
            end
        end
    endgenerate
endmodule