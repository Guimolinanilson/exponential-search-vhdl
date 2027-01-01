-------------------------------------------------------------------------
-- Interface compartilhada entre ControlPath e DataPath.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

package ExponentialSearch_pkg is

    -- ControlPath -> DataPath
    type Command is record
        -- Habilitações de escrita em registradores
        wrAddr      : std_logic;
        wrLen       : std_logic;
        wrKey       : std_logic;
        wrI         : std_logic;
        wrMid       : std_logic;
        wrLeft      : std_logic;
        wrRight     : std_logic;
        wrPos       : std_logic;

        -- Seleções de multiplexador de um bit
        selI        : std_logic;
        selLeft     : std_logic;
        selRight    : std_logic;
        selPos      : std_logic;
        selIdx      : std_logic;

        -- Unidade aritmética compartilhada
        selA        : std_logic_vector(2 downto 0);
        selB        : std_logic_vector(2 downto 0);
        sub         : std_logic;
    end record;

    -- DataPath -> ControlPath
    type Status is record
        menorU      : std_logic;
        menorS      : std_logic;
        igual       : std_logic;
    end record;

    -- Todos os sinais de controle não especificados no diagrama de estados da parte 1 são zero. 
    -- A lógica combinacional de saída pode partir desse conjunto e sobrescrever os campos exigidos pelo estado atual e pelas entradas.
    constant COMMAND_DEFAULT : Command := (
        wrAddr      => '0',
        wrLen       => '0',
        wrKey       => '0',
        wrI         => '0',
        wrMid       => '0',
        wrLeft      => '0',
        wrRight     => '0',
        wrPos       => '0',
        selI        => '0',
        selLeft     => '0',
        selRight    => '0',
        selPos      => '0',
        selIdx      => '0',
        selA        => "000",
        selB        => "000",
        sub         => '0'
    );

end ExponentialSearch_pkg;

