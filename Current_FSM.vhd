----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/26/2022 03:55:48 PM
-- Design Name: 
-- Module Name: State Machine Wordle - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:S
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Current_FSM is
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
      --  check_sig : out std_logic;
        wait_sig : out std_logic;
        transmit : out std_logic;
        TX_Data : out std_logic_vector(7 downto 0)
        ); 
       
       
 
end Current_FSM;

architecture Behavioral of Current_FSM is

type state_type is (Wait_State, Wait2_state, Check_State, Valid_Word_State, Error_State, First_Letter_State, First_Letter_RP_RL, First_Letter_WP_RL, First_Letter_WP_WL, Second_Letter_State, 
Second_Letter_RP_RL, Second_Letter_WP_RL, Second_Letter_WP_WL, Third_Letter_State, Third_Letter_RP_RL, Third_Letter_WP_RL, Third_Letter_WP_WL, Fourth_Letter_State,
Fourth_Letter_RP_RL, Fourth_Letter_WP_RL, Fourth_Letter_WP_WL, Fifth_Letter_State, Fifth_Letter_RP_RL, Fifth_Letter_WP_RL, Fifth_Letter_WP_WL, new_line1, new_line2, Lose_State,
Win_State, lost, won); 

signal current_state : state_type := Wait_State;
signal next_state : state_type;
signal tc_count: integer := 0;
--signal tc_count: integer := 3; --testing
signal tc_count_en: std_logic:= '0';
signal tc_count_rst: std_logic := '0';
signal Tc_Guess: std_logic  := '0';

begin

--

tc_counter: process(clk, tc_count)

begin

if rising_edge(clk) then
    if tc_count_rst = '1' then
        tc_count <= 0;
     --  tc_guess <= '0';
    elsif tc_count_en = '1' then
        tc_count <= tc_count + 1;
    end if;
    
end if;
 if tc_count = 5 then
        tc_guess <= '1';
 else
    tc_guess <= '0';
    end if;
end process tc_counter;
            
State_Update: process (clk)

begin

        if rising_edge(clk) then 
            current_state <= next_state;
        end if;
        
end process State_Update;


Next_State_Logic: process (current_state, Enter_Word, TC_guess, Valid_Word_Sig,Correct_Sig, tx_load_done, letter_1, letter_2, letter_3, letter_4, letter_5)

begin

next_state <= current_state;

    case (current_state) is 
    
    when Wait_State => if Enter_Word = '1' then 
        next_state <= wait2_state;
        end if;
        
    when wait2_state => if tx_load_done = '1' then 
        next_state <= Valid_Word_State;
    end if;
        
       
    when Valid_Word_State => if Valid_Word_Sig = '1' then
        next_state <= Check_State;
        
        else 
            next_state <= Error_State;
        end if;
        
    when Error_State => 
        if TX_Load_Done = '1' then
        next_state <= new_line1;
        end if; 
        
    when Check_State => if Correct_Sig = '0' then
        next_state <= First_Letter_State;
        
        elsif Correct_Sig = '1' then
        next_state <= Win_State;
        
        end if;
        
        when Win_state =>
        next_state <= won;
        
        when won => if TX_Load_Done = '1' then  
        next_state <= new_line1;
        end if;
        --tc_count_rst<= '1';
        
       when lose_state =>
        next_state <= lost;
        
     when lost => if TX_Load_Done = '1' then  
      next_state  <= new_line1;
      end if;
      
      when new_line1 => next_state <= new_line2;
      
      when new_line2 => if TX_Load_Done = '1' then  
        next_state <= Wait_State;
        end if;
        
---------------------------------------------------------------------------------------------------------------------        
    when First_Letter_State => if Letter_1 = "100" then ---First State 
        next_state <= First_Letter_RP_RL;
        
        elsif Letter_1 = "010" then 
        next_state <= First_Letter_WP_RL;
        
        elsif Letter_1 = "001" then 
        next_state <= First_Letter_WP_WL;
        
        end if;
        
    when First_Letter_RP_RL => if TX_Load_Done = '1' then  
        next_state  <= Second_Letter_State;
        
        end if;
        
    when First_Letter_WP_RL =>  if TX_Load_Done = '1' then  
        next_state  <= Second_Letter_State;
        
         end if;
        
    when First_Letter_WP_WL =>  if TX_Load_Done = '1' then  
        next_state  <= Second_Letter_State;    
        
         end if;    
---------------------------------------------------------------------------------------------------------------------
      when Second_Letter_State => if Letter_2 = "100" then 
        next_state <= Second_Letter_RP_RL;
        
        elsif Letter_2 = "010" then 
        next_state <= Second_Letter_WP_RL;
        
        elsif Letter_2 = "001" then 
        next_state <= Second_Letter_WP_WL;
        
        end if;
        
     when Second_Letter_RP_RL => if TX_Load_Done = '1' then
        next_state  <= Third_Letter_State;
        
        end if;
        
     when Second_Letter_WP_RL => if TX_Load_Done = '1' then 
        next_state  <= Third_Letter_State;
        
        end if;
        
     when Second_Letter_WP_WL => if TX_Load_Done = '1' then
        next_state  <= Third_Letter_State;     
        
        end if;   
---------------------------------------------------------------------------------------------------------------------
        
      when Third_Letter_State => if Letter_3 = "100" then 
        next_state <= Third_Letter_RP_RL;
        
        elsif Letter_3 = "010" then 
        next_state <= Third_Letter_WP_RL;
        
        elsif Letter_3 = "001" then 
        next_state <= Third_Letter_WP_WL;
        
        end if;
        
     when Third_Letter_RP_RL => if TX_Load_Done = '1' then  
        next_state  <= Fourth_Letter_State;
        end if;
        
     when Third_Letter_WP_RL => if TX_Load_Done = '1' then  
        next_state  <= Fourth_Letter_State;
        end if;
        
     when Third_Letter_WP_WL => if TX_Load_Done = '1' then 
        next_state  <= Fourth_Letter_State;  
        end if;      
---------------------------------------------------------------------------------------------------------------------
        
      when Fourth_Letter_State => if Letter_4 = "100" then 
        next_state <= Fourth_Letter_RP_RL;
        
        elsif Letter_4 = "010" then 
        next_state <= Fourth_Letter_WP_RL;
        
        elsif Letter_4 = "001" then 
        next_state <= Fourth_Letter_WP_WL;
        
        end if;
        
     when Fourth_Letter_RP_RL => if TX_Load_Done = '1' then  
        next_state  <= Fifth_Letter_State;
        end if;
        
     when Fourth_Letter_WP_RL => if TX_Load_Done = '1' then  
        next_state  <= Fifth_Letter_State;
        end if;
        
     when Fourth_Letter_WP_WL => if TX_Load_Done = '1' then
        next_state  <= Fifth_Letter_State;  
        end if;      
---------------------------------------------------------------------------------------------------------------------
        
      when Fifth_Letter_State => if Letter_5 = "100" then 
        next_state <= Fifth_Letter_RP_RL;
        
        elsif Letter_5 = "010" then 
        next_state <= Fifth_Letter_WP_RL;
        
        elsif Letter_5 = "001" then 
        next_state <= Fifth_Letter_WP_WL;
        
        end if;
       -- tc_count_en <= '1';
        
     when Fifth_Letter_RP_RL => if TC_Guess = '1' then   
        if TX_Load_Done = '1' then 
            
            next_state  <= Lose_State;
        end if;
        
        elsif TX_Load_Done = '1' then  
        next_state  <= new_line1;
        
        end if;
        
      when Fifth_Letter_WP_RL => if TC_Guess = '1' then  
      if TX_Load_Done = '1' then 
        next_state  <= Lose_State;
        end if;
        elsif TX_Load_Done = '1' then   
        next_state  <= new_line1; 
        
        end if;
        
      when Fifth_Letter_WP_WL => if TC_Guess = '1' then  
      if TX_Load_Done = '1' then 
        next_state  <= Lose_State;
       end if;
        elsif TX_Load_Done = '1' then   
        next_state  <=new_line1;   
        end if;
      
--      when others => next_state <= wait_state;
  
      end case;
end process Next_State_Logic;

Output_Logic: process(current_state)

begin
wait_sig <= '0';
--check_sig <= '0';
tc_count_rst <= '0';
tc_count_en <= '0';
transmit <= '0';
tx_data <= "11111111";

case (current_state)is

when Error_State => 
Transmit <= '1';
tx_data <= "01000101"; --E in binary

--when check_state => check_sig <= '1';

When First_Letter_RP_RL =>
Transmit <= '1';
tx_data <= "00101010";   -- transmit *                        
When First_Letter_WP_RL => 
Transmit <= '1';
tx_data <= "00100011"; --transmit #
                           
When First_Letter_WP_WL => 
Transmit <= '1';
tx_data <= "00100001"; --- tranmist !
                           
-------------------------------------------------------------------------------------------------------------------------------------

When Second_Letter_RP_RL => 
Transmit <= '1';
tx_data <= "00101010";                           
When Second_Letter_WP_RL => 
Transmit <= '1';
tx_data <= "00100011";
                           
When Second_Letter_WP_WL => 
Transmit <= '1';
tx_data <= "00100001";
                           
                           
-----------------------------------------------------------------------------------------------------------------------------------------

When Third_Letter_RP_RL => 
Transmit <= '1';
tx_data <= "00101010";                           
When Third_Letter_WP_RL => 
Transmit <= '1';
tx_data <= "00100011";
                           
When Third_Letter_WP_WL => 
Transmit <= '1';
tx_data <= "00100001";
                           
-----------------------------------------------------------------------------------------------------------------------------------------

When Fourth_Letter_RP_RL => 
Transmit <= '1';
tx_data <= "00101010";
                           
When Fourth_Letter_WP_RL => 
Transmit <= '1';
tx_data <= "00100011";
                           
When Fourth_Letter_WP_WL => 
Transmit <= '1';
tx_data <= "00100001";
                           
-----------------------------------------------------------------------------------------------------------------------------------------
When fifth_letter_state=>
tc_count_en <= '1';


When Fifth_Letter_RP_RL => 
Transmit <= '1';
--TX_Data <= "00011010";
tx_data <= "00101010";
                           
When Fifth_Letter_WP_RL => 
Transmit <= '1';
tx_data <= "00100011";
           
When Fifth_Letter_WP_WL => 
Transmit <= '1';
tx_data <= "00100001";
                           
-----------------------------------------------------------------------------------------------------------------------------------------
when wait_state => wait_sig <= '1';

when wait2_state => wait_sig <= '1';

 when lost=>
                   tc_count_rst<= '1';
                   transmit <= '1';
                   TX_data <= "01001100"; --transmit L

when won =>
                  tc_count_rst<= '1';
                  transmit <= '1';
                  TX_data <= "01010111"; -- transmit W

when new_line2 =>
    transmit <= '1';
    tx_data <= "00001101";
    
when others =>
    wait_sig <= '0';
  --  check_sig <= '0';
    tc_count_rst <= '0';
    tc_count_en <= '0';
    transmit <= '0';
    tx_data <= "11111111";

end case; 



end process Output_Logic;

end Behavioral;
