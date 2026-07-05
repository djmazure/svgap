library ieee;
use ieee.std_logic_1164.all;

entity top is
  port (
    clk_a : in std_logic;
    clk_b : in std_logic;
    rst_n : in std_logic;
    din   : in std_logic;
    dout  : out std_logic
  );
end entity;

architecture rtl of top is
  signal src_reg : std_logic;
begin
  process(clk_a)
  begin
    if rising_edge(clk_a) then
      src_reg <= din;
    end if;
  end process;

  sync_inst : entity work.SyncSignal
    generic map (
      G_STAGES => 2,
      G_INIT => '0'
    )
    port map (
      Clk => clk_b,
      Rst_N => rst_n,
      DataIn => src_reg,
      DataOut => dout
    );
end architecture;
