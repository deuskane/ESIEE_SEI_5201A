-------------------------------------------------------------------------------
-- Title      : top_safety_dff
-- Project    : ESIEE SEI-5201A
-------------------------------------------------------------------------------
-- Description: Safety wrapper with input/output pipelining around safety_dff.
-------------------------------------------------------------------------------
-- Copyright (c) 2026
-------------------------------------------------------------------------------
-- Revisions  :
-- Date        Version  Author  Description
-- 2026-09-19  1.0      mrosiere Created
-- 2026-11-25  1.1      mrosiere Header : Project field, revision block
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

library asylum;
use     asylum.safety_pkg.all;

entity top_safety_dff is
    generic (
        WIDTH             : natural   := 32;
        SAFETY_ALGO       : string    := "USE_NONE";
        SELF_REFRESH      : boolean   := false
    );
    port (
        clk_i             : in  std_logic;
        arst_b_i          : in  std_logic;
        we_i              : in  std_logic;

        data_i            : in  std_logic_vector(WIDTH - 1 downto 0);
        data_o            : out std_logic_vector(WIDTH - 1 downto 0);

        error_detected_o  : out std_logic;
        error_corrected_o : out std_logic
    );
end entity top_safety_dff;

architecture rtl of top_safety_dff is
    signal we_i_r        : std_logic;
    signal data_i_r      : std_logic_vector(WIDTH - 1 downto 0);
    signal data_o_r      : std_logic_vector(WIDTH - 1 downto 0);
    signal err_det_r     : std_logic;
    signal err_cor_r     : std_logic;

    function to_safety_algo(val : string) return safety_algo_t is
    begin
        if val = "USE_NONE"
        then
            return USE_NONE;
        elsif val = "USE_PARITY_ODD"
        then
            return USE_PARITY_ODD;
        elsif val = "USE_PARITY_EVEN" 
        then
            return USE_PARITY_EVEN;
        elsif val = "USE_TMR" 
        then
            return USE_TMR;
        elsif val = "USE_ECC" 
        then
            return USE_ECC;
        else
            return USE_NONE;
        end if;
    end function;
    
begin

    process (clk_i, arst_b_i)
    begin
        if arst_b_i = '0' then
            we_i_r   <= '0';
            data_i_r <= (others => '0');
        elsif rising_edge(clk_i) then
            we_i_r   <= we_i;
            data_i_r <= data_i;
        end if;
    end process;

    safety_dff_inst : safety_dff
        generic map (
            WIDTH        => WIDTH,
            SAFETY_ALGO  => to_safety_algo(SAFETY_ALGO),
            SELF_REFRESH => SELF_REFRESH
        )
        port map (
            clk_i            => clk_i,
            arst_b_i         => arst_b_i,
            we_i             => we_i_r,
            data_i           => data_i_r,
            data_o           => data_o_r,
            error_detected_o => err_det_r,
            error_corrected_o=> err_cor_r
        );

    process (clk_i, arst_b_i)
    begin
        if arst_b_i = '0' then
            data_o            <= (others => '0');
            error_detected_o  <= '0';
            error_corrected_o <= '0';
        elsif rising_edge(clk_i) then
            data_o            <= data_o_r;
            error_detected_o  <= err_det_r;
            error_corrected_o <= err_cor_r;
        end if;
    end process;

end architecture rtl;
