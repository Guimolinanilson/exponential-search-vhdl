-------------------------------------------------------------------------
-- Parameterizable ripple-carry adder based on the class example.
-- Combinational: Sum and CarryOut represent A + B + CarryIn.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity Adder_nbits is
    generic (
        N : positive := 8
    );
    port (
        A        : in  std_logic_vector(N - 1 downto 0);
        B        : in  std_logic_vector(N - 1 downto 0);
        CarryIn  : in  std_logic;
        Sum      : out std_logic_vector(N - 1 downto 0);
        CarryOut : out std_logic
    );
end Adder_nbits;

architecture structural of Adder_nbits is
    signal Carry : std_logic_vector(N downto 0);
begin

    Carry(0) <= CarryIn;
    CarryOut <= Carry(N);

    ADDER_BIT: for i in 0 to N - 1 generate
        FA: entity work.FullAdder(arch1)
            port map (
                A  => A(i),
                B  => B(i),
                Ci => Carry(i),
                S  => Sum(i),
                Co => Carry(i + 1)
            );
    end generate;

end structural;
