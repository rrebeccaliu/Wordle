----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/24/2022 04:11:55 PM
-- Design Name: 
-- Module Name: SerialRx - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity SerialRx is
  Port ( clk : in std_logic;
         RsRx : in std_logic;
         rx_data : out std_logic_vector (7 downto 0);
         rx_done_tick : out std_logic);
end SerialRx;

architecture Behavioral of SerialRx is
signal N2, N : std_logic; -- N2 => hal
signal shift_en : std_logic;
signal bitcount_en : std_logic;
signal bitcount_rst : std_logic;
signal bitcount : integer:= 0;
signal store : std_logic;
signal shift_reg: std_logic_vector(9 downto 0) := "0000000000";
signal word_reg: std_logic_vector(39 downto 0);
type state_type is (swait, data, shift, data2, transfer, done);
signal curr_state, next_state : state_type;
constant baud_rate : integer := 1042; -- number of clock cycles for 9.6k baud rat,
signal baud_count : integer := 0;
signal baud_count_rst : std_logic;
signal half_baud : std_logic;
signal half_baud_rate : integer := 521;
signal input_sync : std_logic;
signal input_out : std_logic;

begin
stateUpdate: process(clk)
begin
    if rising_edge(clk) then
        curr_state <= next_state;
    end if;
end process;


baud_counter: process(clk)
begin
-- baud counter

    if rising_edge(clk) then
        N <= '0';
        N2 <= '0';
        if baud_count_rst = '1' then
            baud_count <= 0;
        else
            baud_count <= baud_count +1;
        end if;
        if half_baud = '1' then
            if baud_count = half_baud_rate then
                N2 <= '1';
            end if;
       end if;
       if baud_count = baud_rate then
                N <= '1';
                baud_count <= 0;
       end if;
    end if;
 end process;
 
bit_count: process(clk)
begin
-- bit counter
if rising_edge(clk) then
    --reseting bitcount
    if bitcount_rst = '1' then 
        bitcount <= 0;
     --incrementing bitcount
    elsif bitcount_en = '1' then
        bitcount <= bitcount + 1;
    end if;
end if;
end process;

synchronizer: process(clk)
begin
    if rising_edge(clk) then
         input_sync <= RsRx;
         input_out <= input_sync;
    end if;
 end process;
 
stateLogic : process(curr_state,N2, input_out, N, bitcount)
begin
    next_state <= curr_state;
    --setting default values for signals
    shift_en <= '0';
    bitcount_en <= '0';
    store <= '0';
    rx_done_tick <= '0';
    half_baud <= '0';
    bitcount_rst <= '0';
    baud_count_rst <= '1';
    --implementing next state logic
    case curr_state is
        when swait =>
            if input_out = '0' then
                next_state <= data;
            end if;
        when data =>
        baud_count_rst <= '0';
        half_baud <= '1';
            if N2 = '1' then
                next_state <= shift;
            end if;
        when shift =>
            shift_en <= '1';
            bitcount_en <= '1';
            next_state <= data2;
        when data2 =>
            baud_count_rst <= '0';
            if bitcount = 10 then
                next_state <= transfer;
            elsif N = '1' then
                next_state <= shift;
            end if;
        when transfer =>
            store <= '1';
            next_state <= done;
            bitcount_rst <= '1';
        when done =>
            rx_done_tick <= '1';
            next_state <= swait;
        end case;
end process;    

Datapath: process(clk)
begin
if rising_edge(clk) then
    -- check if data still needs to be shifted out of the shift register
    if shift_en = '1' then
        shift_reg <= input_out & shift_reg(9 downto 1);
    end if;
    -- checking if new data needs to be stored into shift register
    if store = '1' then
        rx_data <= shift_reg(8 downto 1);
    end if;
end if;
end process;


end Behavioral;
