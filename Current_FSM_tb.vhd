----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 06/02/2022 09:21:34 AM
-- Design Name: 
-- Module Name: State_Machine_Wordle_tb - testbench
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

entity Current_FSM_tb is
end Current_FSM_tb;

architecture testbench of Current_FSM_tb is

component Current_FSM is 
 Port ( 
-- Inputs to controller 
        clk : in std_logic;
        Enter_Word: in std_logic;
        Correct_Sig : in std_logic;
        Valid_Word_Sig : in std_logic;
        TX_Load_Done : in std_logic;
        Letter_1 : in std_logic_vector(2 downto 0);
        Letter_2 : in std_logic_vector(2 downto 0);
        Letter_3 : in std_logic_vector(2 downto 0);
        Letter_4 : in std_logic_vector(2 downto 0);
        Letter_5 : in std_logic_vector(2 downto 0);
        
--Outputs to controller 
        transmit : out std_logic;
        TX_Data : out std_logic_vector(7 downto 0)
        ); -- Outputs a #
       
end component;

signal clk : std_logic  := '0';
signal Enter_Word : std_logic  := '0';
signal Correct_Sig : std_logic  := '0';
signal Valid_Word_Sig : std_logic := '0';
signal Reset_Word : std_logic := '0';
signal Letter_1 : std_logic_vector(2 downto 0);
signal Letter_2 : std_logic_vector(2 downto 0);
signal Letter_3 : std_logic_vector(2 downto 0);
signal Letter_4 : std_logic_vector(2 downto 0);
signal Letter_5 : std_logic_vector(2 downto 0);
signal TX_Load_Done : std_logic := '1';
signal Transmit : std_logic := '0';
signal TX_Data :  std_logic_vector(7 downto 0);


constant clk_period : time := 1000ns; 

begin 

--Port Map 

uut: Current_FSM
    port map (
    clk => clk, 
    Enter_Word => Enter_Word,
    Correct_Sig => Correct_Sig,
    Valid_Word_Sig => Valid_Word_Sig,
    Letter_1 => Letter_1,
    Letter_2 => Letter_2,
    Letter_3 => Letter_3,
    Letter_4 => Letter_4,
    Letter_5 => Letter_5,
    TX_Load_Done => TX_Load_Done,
    Transmit => Transmit,
    TX_Data => TX_Data);

    
clkgen_proc: process
    begin
    clk <= not(clk);
    wait for clk_period/2;
end process clkgen_proc;
--
stimulus_proc: process
begin

    Enter_Word <= '1';
    Correct_Sig <= '0';
    Valid_Word_Sig <= '1';
    Letter_1 <= "001";
    Letter_2 <= "100";
    Letter_3 <= "010";
    Letter_4 <= "010";
    Letter_5 <= "010";
    Reset_Word <= '0';
    wait for 1*clk_period;
    

    
   
    

end process stimulus_proc;
end testbench;
