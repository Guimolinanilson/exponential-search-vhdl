-------------------------------------------------------------------------
-- General hexadecimal conversion functions
-------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;

package Util_pkg is
    function CharToStdLogicVector(digit : character) return std_logic_vector;
    function StringToStdLogicVector(value : string) return std_logic_vector;
end Util_pkg;

package body Util_pkg is
    function CharToStdLogicVector(digit : character) return std_logic_vector is
        variable binaryDigit : std_logic_vector(3 downto 0);
    begin
        case digit is
            when '0' => binaryDigit := "0000";
            when '1' => binaryDigit := "0001";
            when '2' => binaryDigit := "0010";
            when '3' => binaryDigit := "0011";
            when '4' => binaryDigit := "0100";
            when '5' => binaryDigit := "0101";
            when '6' => binaryDigit := "0110";
            when '7' => binaryDigit := "0111";
            when '8' => binaryDigit := "1000";
            when '9' => binaryDigit := "1001";
            when 'A' | 'a' => binaryDigit := "1010";
            when 'B' | 'b' => binaryDigit := "1011";
            when 'C' | 'c' => binaryDigit := "1100";
            when 'D' | 'd' => binaryDigit := "1101";
            when 'E' | 'e' => binaryDigit := "1110";
            when 'F' | 'f' => binaryDigit := "1111";
            when others => binaryDigit := "0000";
        end case;
        return binaryDigit;
    end CharToStdLogicVector;

    function StringToStdLogicVector(value : string) return std_logic_vector is
        variable binaryValue : std_logic_vector(value'length * 4 - 1 downto 0);
        variable vectorLength : integer;
        variable high, low : integer;
    begin
        vectorLength := value'length * 4;
        for i in value'range loop
            high := vectorLength - (4 * (i - 1)) - 1;
            low := high - 3;
            binaryValue(high downto low) := CharToStdLogicVector(value(i));
        end loop;
        return binaryValue;
    end StringToStdLogicVector;
end Util_pkg;
