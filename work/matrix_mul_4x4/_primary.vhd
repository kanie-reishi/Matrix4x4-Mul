library verilog;
use verilog.vl_types.all;
entity matrix_mul_4x4 is
    port(
        clk             : in     vl_logic;
        flat_A          : in     vl_logic_vector(127 downto 0);
        flat_B          : in     vl_logic_vector(127 downto 0);
        flat_C          : out    vl_logic_vector(319 downto 0)
    );
end matrix_mul_4x4;
