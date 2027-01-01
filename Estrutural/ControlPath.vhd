-------------------------------------------------------------------------
-- Controle ExponentialSearch: registrador de estado, próximo estado e lógica de saída.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use work.ExponentialSearch_pkg.all;

entity ControlPath is
    port (
        clk         : in  std_logic;
        rst         : in  std_logic;
        data_av     : in  std_logic;

        -- Interface com DataPath
        sts         : in  Status;
        cmd         : out Command;

        -- Interface de conclusão e de memória externa
        done        : out std_logic;
        ce          : out std_logic;
        wr          : out std_logic
    );
end ControlPath;

architecture behavioral of ControlPath is

    type State is (
        S0, S1, S2, S3, S4, S5, S6, S7,
        S8, S9, S10, S11, S12, S13, S14
    );
    signal currentState, nextState : State;

begin

    -- 1. Registrador de estado: reset assíncrono e borda de subida do clock.
    STATE_MEMORY: process(clk, rst)
    begin
        if rst = '1' then
            currentState <= S0;
        elsif rising_edge(clk) then
            currentState <= nextState;
        end if;
    end process;

    -- 2. Lógica combinacional de próximo estado.
    NEXT_STATE_LOGIC: process(currentState, data_av, sts)
    begin
        nextState <= currentState;

        case currentState is
            when S0 =>
                if data_av = '1' then
                    nextState <= S1;
                end if;

            when S1 =>
                if data_av = '1' then
                    nextState <= S2;
                end if;

            when S2 =>
                if data_av = '1' then
                    nextState <= S3;
                end if;

            when S3 =>
                if sts.menorU = '1' then
                    nextState <= S14;
                else
                    nextState <= S4;
                end if;

            when S4 =>
                if sts.menorU = '1' then
                    nextState <= S5;
                else
                    nextState <= S7;
                end if;

            when S5 =>
                if sts.menorS = '1' then
                    nextState <= S6;
                else
                    nextState <= S7;
                end if;

            when S6 =>
                nextState <= S4;

            when S7 =>
                nextState <= S8;

            when S8 =>
                nextState <= S9;

            when S9 =>
                if sts.menorU = '1' then
                    nextState <= S14;
                else
                    nextState <= S10;
                end if;

            when S10 =>
                nextState <= S11;

            when S11 =>
                if sts.igual = '1' then
                    nextState <= S14;
                elsif sts.menorS = '1' then
                    nextState <= S12;
                else
                    nextState <= S13;
                end if;

            when S12 =>
                nextState <= S9;

            when S13 =>
                if sts.menorU = '1' then
                    nextState <= S14;
                else
                    nextState <= S9;
                end if;

            when S14 =>
                nextState <= S0;
        end case;
    end process;

    -- 3. Lógica de saída combinacional. 
    -- Todo sinal de controle que não estiver explicitamente habilitado em um estado é igual a zero.
    OUTPUT_LOGIC: process(currentState, data_av, sts)
    begin
        cmd  <= COMMAND_DEFAULT;
        done <= '0';
        ce   <= '0';
        wr   <= '0';  --A busca apenas lê a memória; wr = 1 realizaria uma escrita.

        case currentState is
            when S0 =>
                cmd.wrAddr <= data_av;

            when S1 =>
                cmd.wrLen <= data_av;

            when S2 =>
                cmd.wrKey <= data_av;

            when S3 =>
                -- i <- 1, pos <- todos os bits iguais a um, comparar com o comprimento - 1.
                cmd.selA   <= "010";
                cmd.selB   <= "010";
                cmd.sub    <= '1';
                cmd.wrI    <= '1';
                cmd.selPos <= '1';
                cmd.wrPos  <= '1';

            when S4 =>
                -- Compara i - len.
                cmd.sub <= '1';

            when S5 =>
                -- Compara mem[startAddr + i] - key.
                ce       <= '1';
                cmd.selA <= "001";
                cmd.selB <= "001";
                cmd.sub  <= '1';

            when S6 =>
                -- i <- 2*i.
                cmd.selI <= '1';
                cmd.wrI  <= '1';

            when S7 =>
                -- left <- i/2, right <- len - 1.
                cmd.wrLeft  <= '1';
                cmd.wrRight <= '1';
                cmd.selA    <= "010";
                cmd.selB    <= "010";
                cmd.sub     <= '1';

            when S8 =>
                -- If i < right, right <- i.
                cmd.selB     <= "100";
                cmd.sub      <= '1';
                cmd.selRight <= '1';
                cmd.wrRight  <= sts.menorU;

            when S9 =>
                -- Compara right - left.
                cmd.selA <= "011";
                cmd.selB <= "011";
                cmd.sub  <= '1';

            when S10 =>
                -- mid <- (left + right)/2; O deslocamento está em DataPath.
                cmd.selA  <= "011";
                cmd.selB  <= "011";
                cmd.wrMid <= '1';

            when S11 =>
                -- Compara mem[startAddr + mid] - key.
                -- If equal, pos <- mid.
                ce         <= '1';
                cmd.selIdx <= '1';
                cmd.selA   <= "001";
                cmd.selB   <= "001";
                cmd.sub    <= '1';
                cmd.wrPos  <= sts.igual;

            when S12 =>
                -- left <- mid + 1.
                cmd.selA    <= "100";
                cmd.selB    <= "010";
                cmd.selLeft <= '1';
                cmd.wrLeft  <= '1';

            when S13 =>
                -- right <- mid - 1 apenas quando a subtração não envolve empréstimo.
                cmd.selA <= "100";
                cmd.selB <= "010";
                cmd.sub  <= '1';
                if sts.menorU = '0' then
                    cmd.wrRight <= '1';
                end if;

            when S14 =>
                done <= '1';
        end case;
    end process;

end behavioral;
