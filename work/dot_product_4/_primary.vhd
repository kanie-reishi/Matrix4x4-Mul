library verilog;
use verilog.vl_types.all;
entity dot_product_4 is
    port(
        clk             : in     vl_logic;
        a0              : in     vl_logic_vector(7 downto 0);
        a1              : in     vl_logic_vector(7 downto 0);
        a2              : in     vl_logic_vector(7 downto 0);
        a3              : in     vl_logic_vector(7 downto 0);
        b0              : in     vl_logic_vector(7 downto 0);
        b1              : in     vl_logic_vector(7 downto 0);
        b2              : in     vl_logic_vector(7 downto 0);
        b3              : in     vl_logic_vector(7 downto 0);
        result          : out    vl_logic_vector(19 downto 0)
    );
end dot_product_4;
