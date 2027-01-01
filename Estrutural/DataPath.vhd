-------------------------------------------------------------------------
-- Oito registradores habilitados e dois somadores explicitamente instanciados.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use work.ExponentialSearch_pkg.all;

entity DataPath is
    port (
        clk      : in  std_logic;
        rst      : in  std_logic;
        data     : in  std_logic_vector(8 downto 0);

        cmd      : in  Command;
        sts      : out Status;

        -- Interface de memória externa somente leitura; CE/WR provêm do ControlPath.
        data_in  : in  std_logic_vector(8 downto 0);
        address  : out std_logic_vector(8 downto 0);
        pos      : out std_logic_vector(7 downto 0)
    );
end DataPath;

architecture structural_behavioral of DataPath is

    constant ONE_9 : std_logic_vector(8 downto 0) := "000000001";

    signal startAddr_q, len_q, key_q, i_q : std_logic_vector(8 downto 0);
    signal left_q, right_q, mid_q, pos_q  : std_logic_vector(7 downto 0);

    signal i_d : std_logic_vector(8 downto 0);
    signal left_d, right_d, mid_d, pos_d : std_logic_vector(7 downto 0);

    signal operand_a, operand_b, b_effective : std_logic_vector(8 downto 0);
    signal alu_result, index_offset : std_logic_vector(8 downto 0);
    signal alu_carry : std_logic;

begin

    -- Os registradores de parâmetros capturam o barramento de entrada compartilhado de forma independente.
    REG_START_ADDR: entity work.RegisterNbits(behavioral)
        generic map (WIDTH => 9, INIT_VALUE => 0)
        port map (clk => clk, rst => rst, ce => cmd.wrAddr,
                  d => data, q => startAddr_q);

    REG_LEN: entity work.RegisterNbits(behavioral)
        generic map (WIDTH => 9, INIT_VALUE => 0)
        port map (clk => clk, rst => rst, ce => cmd.wrLen,
                  d => data, q => len_q);

    REG_KEY: entity work.RegisterNbits(behavioral)
        generic map (WIDTH => 9, INIT_VALUE => 0)
        port map (clk => clk, rst => rst, ce => cmd.wrKey,
                  d => data, q => key_q);

    REG_I: entity work.RegisterNbits(behavioral)
        generic map (WIDTH => 9, INIT_VALUE => 0)
        port map (clk => clk, rst => rst, ce => cmd.wrI,
                  d => i_d, q => i_q);

    REG_LEFT: entity work.RegisterNbits(behavioral)
        generic map (WIDTH => 8, INIT_VALUE => 0)
        port map (clk => clk, rst => rst, ce => cmd.wrLeft,
                  d => left_d, q => left_q);

    REG_RIGHT: entity work.RegisterNbits(behavioral)
        generic map (WIDTH => 8, INIT_VALUE => 0)
        port map (clk => clk, rst => rst, ce => cmd.wrRight,
                  d => right_d, q => right_q);

    REG_MID: entity work.RegisterNbits(behavioral)
        generic map (WIDTH => 8, INIT_VALUE => 0)
        port map (clk => clk, rst => rst, ce => cmd.wrMid,
                  d => mid_d, q => mid_q);

    REG_POS: entity work.RegisterNbits(behavioral)
        generic map (WIDTH => 8, INIT_VALUE => 0)
        port map (clk => clk, rst => rst, ce => cmd.wrPos,
                  d => pos_d, q => pos_q);

    -- Multiplexadores de entrada de registrador e deslocamentos.
    i_d <= ONE_9 when cmd.selI = '0' else
           i_q(7 downto 0) & '0';

    left_d <= i_q(8 downto 1) when cmd.selLeft = '0' else
              alu_result(7 downto 0);

    right_d <= alu_result(7 downto 0) when cmd.selRight = '0' else
               i_q(7 downto 0);

    mid_d <= alu_result(8 downto 1);

    pos_d <= mid_q when cmd.selPos = '0' else
             (others => '1');

    pos <= pos_q;

    -- Multiplexadores de operandos aritméticos compartilhados.
    with cmd.selA select
        operand_a <= i_q          when "000",
                     data_in      when "001",
                     len_q        when "010",
                     '0' & right_q when "011",
                     '0' & mid_q  when "100",
                     (others => '0') when others;

    with cmd.selB select
        operand_b <= len_q        when "000",
                     key_q        when "001",
                     ONE_9        when "010",
                     '0' & left_q when "011",
                     '0' & right_q when "100",
                     (others => '0') when others;

    -- A - B é implementado como A + não(B) + 1.
    b_effective <= not operand_b when cmd.sub = '1' else operand_b;

    ALU_ADDER: entity work.Adder_nbits(structural)
        generic map (N => 9)
        port map (
            A => operand_a, B => b_effective, CarryIn => cmd.sub,
            Sum => alu_result, CarryOut => alu_carry
        );

    -- As flags são combinacionais, correspondendo ao circuito aritmético original. 
    -- Durante a subtração, a negação do carry (not(carry)) indica um empréstimo em operações sem sinal.
    sts.menorU <= not alu_carry;
    sts.menorS <= alu_result(8);
    sts.igual  <= '1' when alu_result = "000000000" else '0';

    -- O deslocamento de memória é um índice de 8 bits, com extensão de zeros para a formação do endereço.
    index_offset <= '0' & i_q(7 downto 0) when cmd.selIdx = '0' else
                    '0' & mid_q;

    ADDRESS_ADDER: entity work.Adder_nbits(structural)
        generic map (N => 9)
        port map (
            A => startAddr_q, B => index_offset, CarryIn => '0',
            Sum => address, CarryOut => open
        );

end structural_behavioral;
