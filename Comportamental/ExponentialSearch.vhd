library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ExponentialSearch is
    port (
        clk, rst, data_av : in std_logic;
        data              : in std_logic_vector(8 downto 0);
        pos               : out std_logic_vector(7 downto 0);
        data_in           : in std_logic_vector(8 downto 0);
        address           : out std_logic_vector(8 downto 0);
        --habilitação de leitura e escrita
        ce                : out std_logic;
        wr                : out std_logic;
        done              : out std_logic
    );
end entity ExponentialSearch;

architecture behavioral of ExponentialSearch is
    type State is (S0, S1, S2, S3, S4, S5, S6, S7, S8, S9, S10, S11, S12, S13, S14);
    signal currentState          : State;
    signal startAddr, len, key   : std_logic_vector(8 downto 0);
    signal i                     : unsigned(8 downto 0);
    signal left, right, mid      : unsigned(7 downto 0);
    signal readIndex             : unsigned(8 downto 0);
begin
    -- A RAM recebe o endereço durante os estados de leitura assíncrona.
    -- O splitter do Logisim descarta o bit 8 de i antes do somador.
    readIndex <= ('0' & mid) when currentState = S11 else ('0' & i(7 downto 0));
    address <= std_logic_vector(unsigned(startAddr) + readIndex);
    ce <= '1' when currentState = S5 or currentState = S11 else '0';
    wr <= '0';
    done <= '1' when currentState = S14 else '0';

    process (clk, rst)
        variable sumBounds : unsigned(8 downto 0);
        variable dataDifference : signed(8 downto 0);
    begin
        if rst = '1' then
            currentState <= S0;
            startAddr    <= (others => '0');
            len          <= (others => '0');
            key          <= (others => '0');
            i            <= (others => '0');
            left         <= (others => '0');
            right        <= (others => '0');
            mid          <= (others => '0');
            pos          <= (others => '0');
        elsif rising_edge(clk) then
            case currentState is
                when S0 =>
                    if data_av = '1' then
                        startAddr    <= data;
                        currentState <= S1;
                    end if;

                when S1 =>
                    if data_av = '1' then
                        len          <= data;
                        currentState <= S2;
                    end if;

                when S2 =>
                    if data_av = '1' then
                        key          <= data;
                        currentState <= S3;
                    end if;

                when S3 =>
                    i   <= to_unsigned(1, i'length);
                    pos <= x"FF";
                    if unsigned(len) = 0 then
                        currentState <= S14;
                    else
                        currentState <= S4;
                    end if;

                when S4 =>
                    if i < unsigned(len) then
                        currentState <= S5;
                    else
                        currentState <= S7;
                    end if;

                when S5 =>
                    -- Bit de sinal da subtração de 9 bits da ULA.
                    dataDifference := signed(data_in) - signed(key);
                    if dataDifference(8) = '1' then
                        currentState <= S6;
                    else
                        currentState <= S7;
                    end if;

                when S6 =>
                    i            <= i(7 downto 0) & '0';
                    currentState <= S4;

                when S7 =>
                    left         <= i(8 downto 1);
                    right        <= unsigned(len(7 downto 0)) - to_unsigned(1, 8);
                    currentState <= S8;

                when S8 =>
                    if i < ('0' & right) then
                        right <= i(7 downto 0);
                    end if;
                    currentState <= S9;

                when S9 =>
                    if right < left then
                        currentState <= S14;
                    else
                        currentState <= S10;
                    end if;

                when S10 =>
                    sumBounds    := ('0' & left) + ('0' & right);
                    mid          <= sumBounds(8 downto 1);
                    currentState <= S11;

                when S11 =>
                    -- Usa o resultado de 9 bits da ULA do Logisim.
                    dataDifference := signed(data_in) - signed(key);
                    if dataDifference = 0 then
                        pos          <= std_logic_vector(mid);
                        currentState <= S14;
                    elsif dataDifference(8) = '1' then
                        currentState <= S12;
                    else
                        currentState <= S13;
                    end if;

                when S12 =>
                    left         <= mid + to_unsigned(1, left'length);
                    currentState <= S9;

                when S13 =>
                    if mid = 0 then
                        -- O intervalo fica vazio quando mid é zero.
                        currentState <= S14;
                    else
                        right        <= mid - to_unsigned(1, right'length);
                        currentState <= S9;
                    end if;

                when S14 =>
                    currentState <= S0;
            end case;
        end if;
    end process;
end architecture behavioral;
