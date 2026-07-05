--------------------------------------------------------------------------------
-- File       : sync_signal.vhd
-- Project    : vhdl-ethernet
-- Purpose    : Multi-stage signal synchroniser for clock domain crossing.
--
-- Description: Passes a single-bit signal through a chain of flip-flops to
--              mitigate metastability when crossing clock domains. NOT suitable
--              for multi-bit buses — use an async FIFO or handshake for those.
--
-- Standard   : VHDL-2019 (IEEE 1076-2019)
-- Licence    : CERN-OHL-S-2.0
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity SyncSignal is
  generic (
    G_STAGES : positive := 2;  -- Number of synchroniser stages (min 2)
    G_INIT   : std_logic := '0' -- Initial/reset value
  );
  port (
    Clk    : in  std_logic;    -- Destination clock domain
    Rst_N  : in  std_logic;    -- Synchronous reset (active low)
    DataIn : in  std_logic;    -- Asynchronous input
    DataOut: out std_logic     -- Synchronised output
  );
end entity SyncSignal;

architecture Rtl of SyncSignal is

  signal ShiftReg : std_logic_vector(G_STAGES - 1 downto 0)
                    := (others => G_INIT);

  attribute ASYNC_REG : string;
  attribute ASYNC_REG of ShiftReg : signal is "TRUE";

begin

  P_Sync : process (Clk)
  begin
    if rising_edge(Clk) then
      if Rst_N = '0' then
        ShiftReg <= (others => G_INIT);
      else
        ShiftReg <= ShiftReg(G_STAGES - 2 downto 0) & DataIn;
      end if;
    end if;
  end process P_Sync;

  DataOut <= ShiftReg(G_STAGES - 1);

end architecture Rtl;
