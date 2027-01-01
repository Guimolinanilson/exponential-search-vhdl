library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library estrutural_lib;
library comportamental_lib;

entity ExponentialSearch_tb is
end entity;

architecture simulation of ExponentialSearch_tb is
    constant T_CLK : time := 10 ns;
    signal clk, rst, data_av : std_logic := '0';
    signal data : std_logic_vector(8 downto 0) := (others => '0');

    signal address_str, address_comp : std_logic_vector(8 downto 0);
    signal data_str, data_comp       : std_logic_vector(8 downto 0);
    signal word_str, word_comp       : std_logic_vector(11 downto 0);
    signal pos_str, pos_comp         : std_logic_vector(7 downto 0);
    signal ce_str, wr_str, done_str  : std_logic;
    signal ce_comp, wr_comp, done_comp : std_logic;
    signal teste : integer := 0;
    signal terminado : boolean := false;
begin
    PROCESSADOR_ESTRUTURAL: entity estrutural_lib.ExponentialSearch(structural)
        port map (clk => clk, rst => rst, data_av => data_av, data => data,
                  address => address_str, data_in => data_str,
                  ce => ce_str, wr => wr_str, pos => pos_str, done => done_str);

    PROCESSADOR_COMPORTAMENTAL: entity comportamental_lib.ExponentialSearch(behavioral)
        port map (clk => clk, rst => rst, data_av => data_av, data => data,
                  address => address_comp, data_in => data_comp,
                  ce => ce_comp, wr => wr_comp, pos => pos_comp, done => done_comp);

    RAM1: entity work.Memory(BlockRAM)
        generic map (DATA_WIDTH => 12, ADDR_WIDTH => 5,
                     imageFileName => "Memoria/image.txt")
        port map (clk => clk, ce => ce_str, wr => wr_str,
                  address => address_str(4 downto 0),
                  data_in => (others => '0'), data_out => word_str);

    RAM2: entity work.Memory(BlockRAM)
        generic map (DATA_WIDTH => 12, ADDR_WIDTH => 5,
                     imageFileName => "Memoria/image.txt")
        port map (clk => clk, ce => ce_comp, wr => wr_comp,
                  address => address_comp(4 downto 0),
                  data_in => (others => '0'), data_out => word_comp);

    data_str  <= word_str(8 downto 0);
    data_comp <= word_comp(8 downto 0);

    CLOCK: process
    begin
        while not terminado loop
            clk <= '0'; wait for T_CLK / 2;
            clk <= '1'; wait for T_CLK / 2;
        end loop;
        clk <= '0';
        wait;
    end process;

    ESTIMULOS: process
        procedure buscar(constant id : in integer;
                         constant chave : in natural;
                         constant esperado : in integer) is
            variable concluiu : boolean := false;
            variable ciclos : integer := 0;
        begin
            wait until falling_edge(clk);
            teste <= id;
            rst <= '1';
            data_av <= '0';
            wait until falling_edge(clk);
            rst <= '0';
            data_av <= '1';
            data <= std_logic_vector(to_unsigned(0, 9));
            wait until falling_edge(clk);
            data <= std_logic_vector(to_unsigned(11, 9));
            wait until falling_edge(clk);
            data <= std_logic_vector(to_unsigned(chave, 9));
            wait until falling_edge(clk);
            data_av <= '0';

            for n in 1 to 100 loop
                wait until rising_edge(clk);
                wait for 1 ns;
                ciclos := n;
                assert done_str = done_comp
                    report "Teste " & integer'image(id) & ": done diferente" severity failure;
                assert pos_str = pos_comp
                    report "Teste " & integer'image(id) & ": pos diferente" severity failure;
                assert ce_str = ce_comp and wr_str = wr_comp
                    report "Teste " & integer'image(id) & ": controle da RAM diferente" severity failure;
                assert wr_str = '0' and wr_comp = '0'
                    report "Teste " & integer'image(id) & ": escrita indevida na RAM" severity failure;
                if ce_str = '1' then
                    assert address_str = address_comp
                        report "Teste " & integer'image(id) & ": enderecos diferentes" severity failure;
                    assert unsigned(address_str) <= 10
                        report "Teste " & integer'image(id) & ": leitura fora do vetor" severity failure;
                    assert data_str = data_comp
                        report "Teste " & integer'image(id) & ": valores lidos diferentes" severity failure;
                end if;
                if done_str = '1' then
                    assert to_integer(unsigned(pos_str)) = esperado
                        report "Teste " & integer'image(id) & ": pos incorreto" severity failure;
                    concluiu := true;
                    exit;
                end if;
            end loop;
            assert concluiu
                report "Teste " & integer'image(id) & ": timeout de 100 ciclos" severity failure;
            wait until rising_edge(clk);
            wait for 1 ns;
            assert done_str = '0' and done_comp = '0'
                report "Teste " & integer'image(id) & ": done durou mais de um ciclo" severity failure;
            report "PASSOU teste " & integer'image(id) &
                   " | pos=" & integer'image(esperado) &
                   " | ciclos=" & integer'image(ciclos) severity note;
        end procedure;
    begin
        buscar(1, 3, 5);
        buscar(2, 8, 255);
        buscar(3, 171, 10);
        report "TODOS OS 3 TESTES PASSARAM NAS DUAS ARCHITECTURES" severity note;
        terminado <= true;
        wait;
    end process;
end architecture;
