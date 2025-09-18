----------------------------------------------------------------------------------
-- Engineer: Rebecca Liu
-- 
-- Create Date: 06/03/2022 01:26:07 PM

-- Module Name: wordleshell - Behavioral

----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;					-- needed for the BUFG component
use UNISIM.Vcomponents.ALL;
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity wordleshell is

    Port ( Clk : in  STD_LOGIC;					-- 100 MHz board clock
           RsRx_port  : in  STD_LOGIC;				-- Rx input
		   RsTx_port  : out  STD_LOGIC			-- Tx output
);	-- data ready
end wordleshell;

architecture structural of wordleshell is
constant CLOCK_DIVIDER_VALUE: integer := 5;
signal clkdiv: integer := 0;			-- the clock divider counter
signal clk_en: std_logic := '0';		-- terminal count
signal clk10: std_logic;				-- 10 MHz clock signal

COMPONENT SerialRx
	PORT(
		Clk : IN std_logic;
		RsRx : IN std_logic;   
		rx_data :  out std_logic_vector(7 downto 0);
		rx_done_tick : out std_logic  );
	END COMPONENT;
	
   signal rx_data : std_logic_vector(7 downto 0);
   signal rx_done_tick : std_logic;

component five_by_eight_memory_block is
  Port ( 
clk : in std_logic; 
SCI : in std_logic_vector(7 downto 0);
New_Data : in std_logic;
Enter: out std_logic;
Word : out std_logic_vector(39 downto 0));
end component;   
--5by8 signals
signal word : std_logic_vector(39 downto 0);
signal enter: std_logic := '0';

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
        Wait_sig: out std_logic;
       -- check_sig: out std_logic;
        transmit : out std_logic;
        TX_Data : out std_logic_vector(7 downto 0)
        ); 
       
end component;
--FSM signals

signal wait_sig: std_logic;
signal Valid_Word_Sig :  std_logic := '1';
--signal check_sig : std_logic  := '0';
signal Transmit : std_logic ;
signal TX_Data_port :  std_logic_vector(7 downto 0);
signal TX_Data :  std_logic_vector(7 downto 0);

component Check_Compare_Block is
 Port (
 clk : in std_logic;
 Guess_Word: in std_logic_vector(39 downto 0);
 Actual_Word : in std_logic_vector(39 downto 0);
-- check_en : in std_logic;
Correct_Word : out std_logic;
Letter1: out std_logic_vector(2 downto 0);
Letter2: out std_logic_vector(2 downto 0);
Letter3: out std_logic_vector(2 downto 0);
Letter4: out std_logic_vector(2 downto 0);
Letter5: out std_logic_vector(2 downto 0));
--Reading_out : out STD_LOGIC_VECTOR(2 DOWNTO 0));
end component;

component SerialTx is
    Port ( Clk : in  STD_LOGIC;
           tx_data : in  STD_LOGIC_VECTOR (7 downto 0);
           tx_start : in  STD_LOGIC;
          -- tx_load_done : out std_logic;
           tx : out  STD_LOGIC;					    -- to RS-232 interface
           tx_done_tick : out  STD_LOGIC);
           
end component;
signal tx_start : std_logic;
signal tx_done_tick: std_logic;
signal Actual_Word :  std_logic_vector(39 downto 0) :=  "0111001101101000011000010111001001101011";--shark;


--outputs
signal Correct_Word :  std_logic;
signal Letter1:  std_logic_vector(2 downto 0);
signal Letter2:  std_logic_vector(2 downto 0);
signal Letter3:  std_logic_vector(2 downto 0);
signal Letter4:  std_logic_vector(2 downto 0);
signal Letter5:  std_logic_vector(2 downto 0);

begin

Slow_clock_buffer: BUFG
      port map (I => clk_en,
                O => clk10 );

-- Divide the 100 MHz clock down to 20 MHz, then toggling the 
-- clk_en signal at 20 MHz gives a 10 MHz clock with 50% duty cycle
Clock_divider: process(clk)
begin
	if rising_edge(clk) then
	   	if clkdiv = CLOCK_DIVIDER_VALUE-1 then 
	   		clk_en <= NOT(clk_en);		
			clkdiv <= 0;
		else
			clkdiv <= clkdiv + 1;
		end if;
	end if;
end process Clock_divider;

tx_multiplexer: process(wait_sig, rx_data, tx_data, transmit, rx_done_tick)
begin
if wait_sig = '1' then 
    tx_data_port <= rx_data;
    tx_start <= rx_done_tick;
else
     tx_data_port <= tx_data;
     tx_start <= transmit;
end if;
end process tx_multiplexer;

receiver: SerialRx PORT MAP (
          clk => clk10,
          RsRx => RsRx_port,
          rx_data => rx_data,
          rx_done_tick => rx_done_tick
        );
mem_block: five_by_eight_memory_block port map(
        clk => clk10,
        SCI => rx_data,
        New_Data => rx_done_tick,
        enter => enter,
        word => word); 

 check_compare: check_compare_block PORT MAP (
          clk => clk10,
          Actual_word => actual_word,
          guess_word => word,
          letter1 => letter1,
          letter2 => letter2,
          letter3 => letter3,
          letter4 => letter4,
          letter5 => letter5,
          Correct_word => correct_word
        );

 FSM: Current_FSM
    port map (
    clk => clk10, 
    Enter_Word => enter,
    Correct_Sig => correct_word,
    Valid_Word_Sig => Valid_Word_Sig,
    Letter_1 => Letter1,
    Letter_2 => Letter2,
    Letter_3 => Letter3,
    Letter_4 => Letter4,
    Letter_5 => Letter5,
    TX_Load_Done => tx_done_tick,
    Transmit => Transmit,
    TX_Data => TX_Data,
    wait_sig => wait_sig);
    --check_sig => check_sig);
    
 transmitter: SerialTx port map(
            clk => clk10,
            tx_data => tx_data_port,
            tx_start => tx_start,
            tx => RsTx_port,
            tx_done_tick => tx_done_tick);

end structural;
