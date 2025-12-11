module dot_product_4 (
    input clk,
    // Input vectors (4 elements each)
    input signed [7:0] a0, a1, a2, a3,
    input signed [7:0] b0, b1, b2, b3,
    // output dot product result
    output reg signed [19:0] result
);
    // -- PIPELINE STAGE 1: MULTIPLIER --
    reg signed [19:0] mul0, mul1, mul2, mul3;

    always @(posedge clk) begin
        mul0 <= a0 * b0;
        mul1 <= a1 * b1;
        mul2 <= a2 * b2;
        mul3 <= a3 * b3;
    end

    // -- PIPELINE STAGE 2: ADDER TREE --
    reg signed [19:0] sum0, sum1;
    always @(posedge clk) begin
        sum0 <= mul0 + mul1;
        sum1 <= mul2 + mul3;
    end

    // -- PIPELINE STAGE 3: FINAL ADDITION --

    always @(posedge clk) begin
        result <= sum0 + sum1;
    end
    
endmodule