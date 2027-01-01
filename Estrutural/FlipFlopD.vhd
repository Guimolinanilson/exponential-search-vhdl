-------------------------------------------------------------------------
-- Design unit: FlipFlopD
-- Description: Flip-Flop D with write enable
--------------------------------------------------------------------------

library IEEE;                        
use IEEE.std_logic_1164.all;


entity FlipFlopD is
    port (
        clk, rst    : in std_logic;
        ce          : in std_logic;
        d           : in std_logic;        
        q           : out std_logic
    );
end FlipFlopD;


architecture behavioral of FlipFlopD is
begin    
    
    process (clk,rst)
    begin
    
        if rst = '1' then
            q <= '0';
        
        elsif rising_edge(clk) then
            if ce = '1' then
                q <= d;
            end if;
        end if;    
    
    end process;
    
end behavioral;
