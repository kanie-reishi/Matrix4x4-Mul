`timescale 1ns / 1ps

module tb_matrix_mul;

    // --- 1. Parameters & Signals ---
    reg clk;
    
    // Input Flattened (Dây nối vào DUT)
    reg [127:0] flat_A;
    reg [127:0] flat_B;
    
    // Output Flattened (Dây lấy ra từ DUT)
    wire [319:0] flat_C; // 16 phần tử * 20 bit

    // Mảng 2 chiều dùng trong Testbench để dễ gán giá trị
    // (Testbench hỗ trợ mảng 2 chiều tốt hơn synthesis)
    reg signed [7:0] matrix_A [0:3][0:3];
    reg signed [7:0] matrix_B [0:3][0:3];
    
    // Biến hỗ trợ vòng lặp
    integer i, j;

    // --- 2. Instantiate DUT (Device Under Test) ---
    matrix_mul_4x4 DUT (
        .clk(clk),
        .flat_A(flat_A),
        .flat_B(flat_B),
        .flat_C(flat_C)
    );

    // --- 3. Clock Generation (100MHz) ---
    always #5 clk = ~clk;

    // --- 4. Main Test Scenario ---
    initial begin
        // Init
        clk = 0;
        flat_A = 0;
        flat_B = 0;
        
        $display("==================================================");
        $display("STARTING MATRIX MULTIPLICATION TEST (PIPELINED)");
        $display("==================================================");
        
        // --- TEST CASE 1: Ma trận đơn vị (Identity Matrix) ---
        // A = Random, B = Identity. Kết quả C phải bằng A.
        $display("\n[T=0] TEST CASE 1: A x Identity Matrix");
        
        // Tạo dữ liệu
        generate_identity_B();
        generate_random_A();
        
        // Đẩy vào DUT
        pack_input_data();
        
        // Chờ 3 chu kỳ (Pipeline Latency) + 1 chút để ổn định
        @(posedge clk); // Input vào Stage 1
        @(posedge clk); // Stage 2
        @(posedge clk); // Stage 3
        @(posedge clk); // Output ready
        
        // Hiển thị kết quả
        #1; // Delay nhỏ để tránh race condition khi display
        display_results("TEST 1 RESULT (Expect C == A)");

        // --- TEST CASE 2: Ma trận toàn số 1 (All Ones) ---
        // A = Random, B = All 1s. C[i][j] = Tổng hàng i của A.
        $display("\n[T=...] TEST CASE 2: A x All-Ones Matrix");
        
        generate_random_A();
        for(i=0; i<4; i=i+1)
            for(j=0; j<4; j=j+1)
                matrix_B[i][j] = 1;
                
        pack_input_data();
        
        // Đợi 3 chu kỳ tiếp theo
        repeat(3) @(posedge clk);
        #1;
        display_results("TEST 2 RESULT (Expect Sum of Rows)");

        // --- TEST CASE 3: Signed Numbers (Số âm) ---
        $display("\n[T=...] TEST CASE 3: Negative Numbers");
        // Ma trận chéo với số âm
        for(i=0; i<4; i=i+1) begin
            for(j=0; j<4; j=j+1) begin
                matrix_A[i][j] = (i==j) ? -2 : 0; // Đường chéo là -2
                matrix_B[i][j] = (i==j) ?  5 : 0; // Đường chéo là 5
            end
        end
        pack_input_data();
        
        repeat(3) @(posedge clk);
        #1;
        display_results("TEST 3 RESULT (Expect Diagonal = -10)");

        // -- TEST CASE 4: Random Matrices ---
        $display("\n[T=...] TEST CASE 4: Random Matrices");

        generate_random_A();
        generate_random_B();

        pack_input_data();

        repeat(3) @(posedge clk);

        #1;
        display_results("TEST 4 RESULT (Random Matrices)");

        $display("\n==================================================");
        $display("SIMULATION FINISHED");
        $stop;
    end

    // --- 5. Helper Tasks (Hàm hỗ trợ cho gọn code) ---

    // Task: Gán ma trận đơn vị cho B
    task generate_identity_B;
        begin
            for(i=0; i<4; i=i+1) begin
                for(j=0; j<4; j=j+1) begin
                    matrix_B[i][j] = (i==j) ? 1 : 0;
                end
            end
        end
    endtask

    // Task: Gán ngẫu nhiên cho A
    task generate_random_A;
        begin
            for(i=0; i<4; i=i+1) begin
                for(j=0; j<4; j=j+1) begin
                    matrix_A[i][j] = $random % 10; // Random từ -9 đến 9
                end
            end
        end
    endtask
    // Task: Gán ngẫu nhiên cho B
    task generate_random_B;
        begin
            for(i=0; i<4; i=i+1) begin
                for(j=0; j<4; j=j+1) begin
                    matrix_B[i][j] = $random % 10; // Random từ -9 đến 9
                end
            end
        end
    endtask
    // Task: Đóng gói mảng 2D thành vector 128-bit (Row-major)
    task pack_input_data;
        begin
            for(i=0; i<4; i=i+1) begin
                for(j=0; j<4; j=j+1) begin
                    flat_A[(i*4+j)*8 +: 8] = matrix_A[i][j];
                    flat_B[(i*4+j)*8 +: 8] = matrix_B[i][j];
                end
            end
        end
    endtask

    // Task: Hiển thị ma trận ra màn hình Console
    task display_results(input [100*8:1] title);
        reg signed [19:0] val_C;
        begin
            $display("%s", title);
            $display("Matrix A:                         Matrix B:                         Matrix C (Output):");
            
            for(i=0; i<4; i=i+1) begin
                // In hàng i của A
                $write("[ ");
                for(j=0; j<4; j=j+1) $write("%3d ", matrix_A[i][j]);
                $write("]   x   ");
                
                // In hàng i của B
                $write("[ ");
                for(j=0; j<4; j=j+1) $write("%3d ", matrix_B[i][j]);
                $write("]   =   ");
                
                // In hàng i của C (Phải unpack từ flat_C)
                $write("[ ");
                for(j=0; j<4; j=j+1) begin
                    val_C = flat_C[(i*4+j)*20 +: 20];
                    $write("%5d ", val_C);
                end
                $write("]\n");
            end
        end
    endtask

endmodule