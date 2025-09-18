----------------------------------------------------------------------------------
-- 
-- 
-- Create Date: 05/31/2022 02:45:45 PM
-- Design Name: 
-- Module Name: Check_Compare_Block - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.numeric_std.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;



entity Check_Compare_Block is
 Port (
 --check_en : in std_logic;
 clk : in std_logic;
 Guess_Word: in std_logic_vector(39 downto 0);
 Actual_Word : in std_logic_vector(39 downto 0);
 --Dictionary : in  std_logic_vector(39 downto 0);
 
correct_Word : out std_logic;
Letter1: out std_logic_vector(2 downto 0);
Letter2: out std_logic_vector(2 downto 0);
Letter3: out std_logic_vector(2 downto 0);
Letter4: out std_logic_vector(2 downto 0);
Letter5: out std_logic_vector(2 downto 0));
end Check_Compare_Block;


architecture Behavioral of Check_Compare_Block is

--signal Valid_Word_Sig: std_logic;
signal letter1_sig: std_logic_vector(2 downto 0);
signal letter2_sig: std_logic_vector(2 downto 0);
signal letter3_sig: std_logic_vector(2 downto 0);
signal letter4_sig: std_logic_vector(2 downto 0);
signal letter5_sig: std_logic_vector(2 downto 0);
signal guess1 : std_logic_vector(7 downto 0)  ;
signal guess2 : std_logic_vector(7 downto 0);
signal guess3 : std_logic_vector(7 downto 0) ;
signal guess4 : std_logic_vector(7 downto 0) ;
signal guess5 : std_logic_vector(7 downto 0) ;
signal answer1 : std_logic_vector(7 downto 0);
signal answer2 : std_logic_vector(7 downto 0) ;
signal answer3 : std_logic_vector(7 downto 0);
signal answer4 : std_logic_vector(7 downto 0);
signal answer5 : std_logic_vector(7 downto 0);


begin

process(guess_word, actual_word)
begin
 guess1 <= guess_word(39 downto 32) ;
 guess2 <= guess_word(31 downto 24);
 guess3 <= guess_word(23 downto 16);
 guess4 <= guess_word(15 downto 8);
 guess5 <= guess_word(7 downto 0);
 answer1 <= actual_word(39 downto 32);
 answer2 <= actual_word(31 downto 24);
 answer3 <= actual_word(23 downto 16);
 answer4 <= actual_word(15 downto 8);
 answer5 <= actual_word(7 downto 0);
end process;

--check if guess word is equal to answer word
correctword: Process (Actual_Word, Guess_Word)

begin 

    if Guess_Word =  Actual_Word then
        correct_Word <= '1';
    else
        correct_word <= '0';
    end if; 

end process correctword;

check_letter: Process(clk)
begin

-- check if any letters are in the right place
if rising_edge(clk) then
--if check_en = '1' then
letter1_sig <= "001";
letter2_sig <= "001";
letter3_sig <= "001";
letter4_sig <= "001";
letter5_sig <= "001";


if guess1 = answer1 then
    letter1_sig <= "100";
end if;
if guess2 = answer2 then
    letter2_sig <= "100";
end if;
if guess3 = answer3 then
    letter3_sig <= "100";
end if;
if guess4 = answer4 then
    letter4_sig <= "100";
end if;
if guess5 = answer5 then
    letter5_sig <= "100";
end if;

--check letter1 if not in the right place
if not(letter1_sig = "100") then
    if guess1 = answer2 and not(letter2_sig = "100") then
        letter1_sig <= "010";
    elsif guess1 = answer3 and not(letter3_sig = "100") then
        letter1_sig <= "010";
    elsif guess1 = answer4 and not(letter4_sig = "100") then
        letter1_sig <= "010";
    elsif guess1 = answer5 and not(letter5_sig = "100") then
        letter1_sig <= "010";
    end if;
end if;

--check letter2 if not already in right place
if not(letter2_sig = "100") then
    if guess2 = answer1 and not(letter1_sig = "100") then
        letter2_sig<= "010";
    elsif guess2 = answer3 and not(letter3_sig = "100") then
        letter2_sig<= "010";
    elsif guess2 = answer4 and not(letter4_sig = "100") then
        letter2_sig<= "010";
    elsif guess2 = answer5 and not(letter5_sig = "100") then
        letter2_sig<= "010";
    end if;
end if;


--check letter3 if not already in right place
if not(letter3_sig = "100") then
    if guess3 = answer1 and not(letter1_sig = "100") then
        letter3_sig <= "010";
    elsif guess3 = answer2 and not(letter2_sig = "100")then
        letter3_sig <= "010";
    elsif guess3 = answer4 and not(letter4_sig = "100") then
        letter3_sig <= "010";
    elsif guess3 = answer5 and not(letter5_sig = "100") then
        letter3_sig <= "010";
    end if;
end if;

--check letter4 if not already in right place
if not(letter4_sig = "100") then
    if guess4 = answer1 and not(letter1_sig = "100") then
        letter4_sig <= "010";
    elsif guess4 = answer2 and not(letter2_sig = "100") then
        letter4_sig <= "010";
    elsif guess4 = answer3 and not(letter3_sig = "100") then
        letter4_sig <= "010";
    elsif guess4 = answer5 and not(letter5_sig = "100") then
        letter4_sig <= "010";
    end if;
end if;

--check letter5 if not already in right place
if not(letter5_sig = "100") then
    if guess5 = answer1 and not(letter1_sig = "100") then
        letter5_sig <= "010";
    elsif guess5 = answer2 and not(letter2_sig = "100") then
        letter5_sig <= "010";
    elsif guess5 = answer3 and not(letter3_sig = "100") then
        letter5_sig <= "010";
    elsif guess5 = answer4 and not(letter4_sig = "100") then
        letter5_sig <= "010";
    end if;
--end if;
end if;
letter1 <= letter1_sig;
letter2 <= letter2_sig;
letter3 <= letter3_sig;
letter4 <= letter4_sig;
letter5 <= letter5_sig;

end if;


end process check_letter;

end Behavioral;

