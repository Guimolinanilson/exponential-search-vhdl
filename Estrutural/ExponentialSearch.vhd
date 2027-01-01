-------------------------------------------------------------------------
-- Processador estrutural: conecta o caminho do control and datapath.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use work.ExponentialSearch_pkg.all;

entity ExponentialSearch is
    port (
        clk      : in  std_logic;
        rst      : in  std_logic;
        data_av  : in  std_logic;
        data     : in  std_logic_vector(8 downto 0);
        done     : out std_logic;
        pos      : out std_logic_vector(7 downto 0);

        -- Interface de memória externa somente leitura
        address  : out std_logic_vector(8 downto 0);
        data_in  : in  std_logic_vector(8 downto 0);
        ce       : out std_logic;
        wr       : out std_logic
    );
end ExponentialSearch;

architecture structural of ExponentialSearch is
    signal cmd : Command;
    signal sts : Status;
begin

    CONTROL_PATH: entity work.ControlPath(behavioral)
        port map (
            clk => clk,
            rst => rst,
            data_av => data_av,
            sts => sts,
            cmd => cmd,
            done => done,
            ce => ce,
            wr => wr
        );

    DATA_PATH: entity work.DataPath(structural_behavioral)
        port map (
            clk => clk,
            rst => rst,
            data => data,
            cmd => cmd,
            sts => sts,
            data_in => data_in,
            address => address,
            pos => pos
        );

end structural;
