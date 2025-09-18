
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

entity five_by_eight_memory_block is
  Port ( 
        clk : in std_logic; 
        SCI : in std_logic_vector(7 downto 0);
        New_Data : in std_logic;
        Enter: out std_logic;
        Word : out std_logic_vector(39 downto 0));
        
end five_by_eight_memory_block;

architecture Behavioral of five_by_eight_memory_block is

type five_by_eight_memory_block_type is
        array(0 to 4) of std_logic_vector(7 downto 0); --Queue that holds SCI Data 
signal five_by_eight_memory_block_file: five_by_eight_memory_block_type:= (others => ( others => '0'));
--initialize w_address to 4 to fix bug when using putty
signal w_address: unsigned (2 downto 0) := "100"; 
signal enter_sig: std_logic := '0';


begin


queue: Process (clk)

begin 
    
  if rising_edge(clk) then
        enter <= '0';
        enter_sig <= '0';
        if New_Data = '1' and SCI = "00001101" then --if enter key is pressed 
                enter <= '1';
                enter_sig <= '1';
           elsif New_Data = '1' then -- else store data 
                five_by_eight_memory_block_file(to_integer(w_address)) <= SCI;
                
          end if;
          
      enter <= enter_sig;
    end if;
 
 end process queue;
 
  Update: process(clk)
  
  begin 
  
  if rising_edge(clk) then
    -- always reset address if enter key is pressed
     if enter_sig = '1' then
        w_address <= "000";
     end if;
     --if new data comes in increment/reset address accordingly
    if new_data = '1' then
       if w_address = "100" then
          w_address <= "000";   
      else
        w_address <= w_address + 1;  
        end if;
    end if;
   
     
 end if;
 end process update;
 

            
Store_MEM: Process(clk, enter_sig)
begin 
    
if rising_edge(clk) then
        --store word when the enter key is pressed
        if enter_sig = '1' then 
          Word <= five_by_eight_memory_block_file(0) & five_by_eight_memory_block_file(1) & five_by_eight_memory_block_file(2) & five_by_eight_memory_block_file(3) & five_by_eight_memory_block_file(4);

        end if;  
end if;

end process Store_MEM;

end Behavioral;
