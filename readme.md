4x4 Matrix Multiplication (Verilog)

Thiết kế phần cứng nhân ma trận 4x4 sử dụng kiến trúc song song và module dot_product_4 pipeline 3-stage.

1. Giới thiệu

Dự án cài đặt phần cứng tính tích hai ma trận 4x4, mỗi phần tử là số nguyên có dấu 8-bit.
Mỗi phần tử của ma trận kết quả C được tính bằng module dot_product_4, với pipeline 3 stage giúp tăng throughput và giảm critical path.

Cấu trúc tổng thể gồm:

Module top: matrix_mul_4x4

Submodule: dot_product_4 (pipeline 3-stage)

Hỗ trợ flatten/unflatten ma trận 4x4 để truyền dữ liệu dạng bus.

2. Kiến trúc hệ thống
2.1 Dữ liệu vào và ra

flat_A: 128-bit, chứa 16 phần tử của ma trận A, mỗi phần tử 8-bit.

flat_B: 128-bit, chứa 16 phần tử ma trận B.

flat_C: 320-bit, chứa 16 phần tử 20-bit của ma trận C (do kết quả dot product có thể lên đến ~17 bit nên dùng 20-bit).

2.2 Unflatten & Flatten

matrix_mul_4x4 ánh xạ flat vector thành mảng 2D:

A[i][j] = flat_A[(i*4+j)*8 +: 8]

B[i][j] = flat_B[(i*4+j)*8 +: 8]

C[i][j] ghi lại vào flat_C[(i*4+j)*20 +: 20]

2.3 Dot Product Pipeline

Mỗi phần tử C[i][j] = A[i][0]*B[0][j] + A[i][1]*B[1][j] + A[i][2]*B[2][j] + A[i][3]*B[3][j]

Module dot_product_4 có 3 stage pipeline:

Stage 1: nhân từng cặp phần tử (4 multipliers)

Stage 2: cộng theo cây 2-level hoặc pairwise

Stage 3: thanh ghi hóa kết quả cuối cùng đưa ra ngoài

Do pipeline, độ trễ từ input đến output = 3 clock cycles, nhưng throughput = 1 phần tử mỗi clock sau khi pipeline lấp đầy.

Trong matrix_mul_4x4, có tổng cộng 16 module dot_product_4 chạy song song cho 16 phần tử của ma trận kết quả.

3. Mô tả file

matrix_mul_4x4.v: Module top thực hiện ánh xạ dữ liệu và gọi 16 dot_product_4.

dot_product_4.v: Module tính dot product 4 phần tử, pipeline 3-stage.

tb_matrix_mul_4x4.v: Testbench kiểm thử toàn hệ thống.

4. Timing & Latency

Latency mỗi phần tử: 3 chu kỳ clock

Ma trận 4x4: cũng 3 chu kỳ clock (vì các phần tử chạy song song)

Throughput: 1 ma trận mỗi clock sau khi pipeline được lấp đầy, nếu bạn stream liên tục.

5. Mô phỏng

Testbench bao gồm:

Tạo các bộ ma trận A, B ngẫu nhiên

4 Test Cases
![Simulation Result](./images/ResultSim.png)
6. Khả năng mở rộng

Thiết kế có thể mở rộng sang NxN bằng generate theo công thức tổng quát.
Phần dot_product có thể tăng số phần tử hoặc tăng số stage pipeline tùy theo yêu cầu timing.