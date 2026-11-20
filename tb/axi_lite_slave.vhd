-- ======================================================================
--  DexterLab™
--  Copyright (c) DexterLab
--  Released as free example code for educational and non-commercial use.
--  No warranty is provided. Use at your own risk.
--  © 2026 DexterLab
-- ======================================================================
--  File: axi_lite_slave.vhd
--  Author: Dexter
--  Date: 2026-10-23
--  Version: 1.0
-- ======================================================================

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity axi_lite_slave is
    port (
        clk      : in  std_logic;
        resetn   : in  std_logic;

        interrupts : out std_logic_vector(7 downto 0);

        awvalid  : in  std_logic;
        awready  : out std_logic;
        awaddr   : in  std_logic_vector(31 downto 0);
        awprot   : in std_logic_vector(2 downto 0);

        wvalid   : in  std_logic;
        wready   : out std_logic;
        wdata    : in  std_logic_vector(31 downto 0);
        wstrb    : in  std_logic_vector(3 downto 0);

        bvalid   : out std_logic;
        bready   : in  std_logic;
        bresp    : out std_logic_vector(1 downto 0);

        arvalid  : in  std_logic;
        arready  : out std_logic;
        araddr   : in  std_logic_vector(31 downto 0);
        arprot   : in std_logic_vector(2 downto 0);

        rvalid   : out std_logic;
        rready   : in  std_logic;
        rdata    : out std_logic_vector(31 downto 0);
        rresp    : out std_logic_vector(1 downto 0)
    );
end entity;

architecture rtl of axi_lite_slave is

    --------------------------------------------------------------------
    -- REGISTRI 0WS
    --------------------------------------------------------------------
    signal s_reg0, s_reg1, s_reg2, s_reg3 : std_logic_vector(31 downto 0) := (others => '0');
    signal s_reg4, s_reg5, s_reg6, s_reg7 : std_logic_vector(31 downto 0) := (others => '0');

    --------------------------------------------------------------------
    -- RAM
    --------------------------------------------------------------------
    signal s_ram_cs    : std_logic := '0';
    signal s_ram_we    : std_logic := '0';
    signal s_ram_addr  : unsigned(9 downto 0) := (others => '0');
    signal s_ram_wstrb : std_logic_vector(3 downto 0) := (others => '0');
    signal s_ram_din   : std_logic_vector(31 downto 0) := (others => '0');
    signal s_ram_dout  : std_logic_vector(31 downto 0);

    signal s_ram_read_valid : std_logic := '0';
    signal s_ram_ready      : std_logic := '0';
    signal s_ram_cmd_addr   : unsigned(9 downto 0) := (others => '0');

    --------------------------------------------------------------------
    -- WRITE STATE
    --------------------------------------------------------------------
    signal s_wr_active : std_logic := '0';
    signal s_wr_addr   : unsigned(31 downto 0) := (others => '0');
    signal s_bvalid    : std_logic := '0';
    signal s_bresp     : std_logic_vector(1 downto 0) := "00";

    --------------------------------------------------------------------
    -- READ STATE
    --------------------------------------------------------------------
    signal s_rd_active : std_logic := '0';
    signal s_rd_addr   : unsigned(31 downto 0) := (others => '0');
    signal s_rresp_reg : std_logic_vector(1 downto 0) := "00";

    --------------------------------------------------------------------
    -- REGISTRI 0WS (combinatori)
    --------------------------------------------------------------------
    signal s_reg_ready_comb : std_logic;
    signal s_reg_data_comb  : std_logic_vector(31 downto 0);

    --------------------------------------------------------------------
    -- RAM CONTROL
    --------------------------------------------------------------------
    signal s_ram_cs_next    : std_logic;
    signal s_ram_we_next    : std_logic;
    signal s_ram_addr_next  : unsigned(9 downto 0);
    signal s_ram_wstrb_next : std_logic_vector(3 downto 0);
    signal s_ram_din_next   : std_logic_vector(31 downto 0);

    signal s_rvalid_ram : std_logic;

    --------------------------------------------------------------------
    -- FIFO SIGNALS
    --------------------------------------------------------------------
    signal fifo_in_data   : std_logic_vector(31 downto 0) := (others => '0');
    signal fifo_in_valid  : std_logic := '0';
    signal fifo_in_ready  : std_logic;

    signal fifo_out_data  : std_logic_vector(31 downto 0);
    signal fifo_out_valid : std_logic;
    signal fifo_out_ready : std_logic;

    --------------------------------------------------------------------
    -- READ OUTPUT REG/MUX
    --------------------------------------------------------------------
    signal s_rvalid : std_logic := '0';
    signal s_rdata  : std_logic_vector(31 downto 0) := (others => '0');
    signal s_rresp  : std_logic_vector(1 downto 0) := "00";

begin

    interrupts <= (others => '0');

    --------------------------------------------------------------------
    -- READY costanti
    --------------------------------------------------------------------
    awready <= '1';
    wready  <= '1';
    arready <= '1';

    bvalid  <= s_bvalid;
    bresp   <= s_bresp;

    rvalid  <= s_rvalid;
    rdata   <= s_rdata;
    rresp   <= s_rresp;

    --------------------------------------------------------------------
    -- RAM
    --------------------------------------------------------------------
    u_ram : entity work.ram_sync_wstrb
        generic map (
            g_depth    => 2048,
            g_aw       => 10,
            g_cde_file => "ram_init.cde"
        )
        port map (
            clk   => clk,
            cs    => s_ram_cs,
            we    => s_ram_we,
            addr  => std_logic_vector(s_ram_addr),
            wstrb => s_ram_wstrb,
            din   => s_ram_din,
            dout  => s_ram_dout
        );

    --------------------------------------------------------------------
    -- FIFO
    --------------------------------------------------------------------
    u_fifo : entity work.gen_fifo
        generic map (
            gen_width => 32,
            gen_depth => 256
        )
        port map (
            clk          => clk,
            rstn         => resetn,
            s_in_tdata   => fifo_in_data,
            s_in_tvalid  => fifo_in_valid,
            s_in_tready  => fifo_in_ready,
            m_out_tdata  => fifo_out_data,
            m_out_tvalid => fifo_out_valid,
            m_out_tready => fifo_out_ready
        );

    --------------------------------------------------------------------
    -- FIFO READ HANDSHAKE (0WS)
    --------------------------------------------------------------------
    fifo_out_ready <= rready
                      when (s_rd_active = '1' and s_rd_addr = x"00003100")
                      else '0';

    --------------------------------------------------------------------
    -- WRITE CHANNEL (AXI-Lite)
    --------------------------------------------------------------------
    process(clk, resetn)
    begin
        if resetn = '0' then
            s_wr_active   <= '0';
            s_wr_addr     <= (others => '0');
            s_bvalid      <= '0';
            s_bresp       <= "00";
            fifo_in_valid <= '0';
            fifo_in_data  <= (others => '0');

        elsif rising_edge(clk) then

            fifo_in_valid <= '0';

            ----------------------------------------------------------------
            -- WRITE ADDRESS HANDSHAKE
            ----------------------------------------------------------------
            if s_wr_active = '0' then
                if awvalid = '1' then
                    s_wr_active <= '1';
                    s_wr_addr   <= unsigned(awaddr);
                    s_bvalid    <= '0';

                    if (unsigned(awaddr) < x"00000020") or
                       (unsigned(awaddr) >= x"00001000" and unsigned(awaddr) <= x"00002FFF") or
                       (unsigned(awaddr) = x"00003000") then
                        s_bresp <= "00";
                    else
                        s_bresp <= "11";
                    end if;
                end if;

            ----------------------------------------------------------------
            -- WRITE DATA HANDSHAKE (single beat)
            ----------------------------------------------------------------
            else
                if wvalid = '1' then

                    -- FIFO WRITE @ 0x00003000
                    if s_wr_addr = x"00003000" then

                        if fifo_in_ready = '0' then
                            s_bresp <= "10"; -- FIFO FULL → SLVERR
                        else
                            fifo_in_data  <= wdata;
                            fifo_in_valid <= '1';
                            s_bresp       <= "00";
                        end if;

                        s_wr_active <= '0';
                        s_bvalid    <= '1';

                    else
                        -- REGISTRI
                        if s_wr_addr < x"00000020" then
                            case s_wr_addr(4 downto 2) is
                                when "000" => s_reg0 <= wdata;
                                when "001" => s_reg1 <= wdata;
                                when "010" => s_reg2 <= wdata;
                                when "011" => s_reg3 <= wdata;
                                when "100" => s_reg4 <= wdata;
                                when "101" => s_reg5 <= wdata;
                                when "110" => s_reg6 <= wdata;
                                when "111" => s_reg7 <= wdata;
                                when others => null;
                            end case;
                        end if;

                        s_wr_active <= '0';
                        s_bvalid    <= '1';
                    end if;
                end if;
            end if;

            ----------------------------------------------------------------
            -- WRITE RESPONSE HANDSHAKE
            ----------------------------------------------------------------
            if s_bvalid = '1' and bready = '1' then
                s_bvalid <= '0';
                s_bresp  <= "00";
            end if;

        end if;
    end process;

    --------------------------------------------------------------------
    -- READ CHANNEL (AXI-Lite)
    --------------------------------------------------------------------
    process(clk, resetn)
        variable v_valid : std_logic;
    begin
        if resetn = '0' then
            s_rd_active <= '0';
            s_rd_addr   <= (others => '0');
            s_rresp_reg <= "00";

        elsif rising_edge(clk) then

            ----------------------------------------------------------------
            -- READ ADDRESS HANDSHAKE
            ----------------------------------------------------------------
            if s_rd_active = '0' then
                if arvalid = '1' then
                    s_rd_active <= '1';
                    s_rd_addr   <= unsigned(araddr);

                    if (unsigned(araddr) < x"00000020") or
                       (unsigned(araddr) >= x"00001000" and unsigned(araddr) <= x"00002FFF") or
                       (unsigned(araddr) = x"00003100") then
                        s_rresp_reg <= "00";
					elsif (unsigned(araddr) = x"00004000") then
                        s_rresp_reg <= "01";
					elsif (unsigned(araddr) = x"00004004") then
                        s_rresp_reg <= "10";
					else
                        s_rresp_reg <= "11";
                    end if;
                end if;

            ----------------------------------------------------------------
            -- READ DATA HANDSHAKE (single beat)
            ----------------------------------------------------------------
            else
                v_valid := '0';
                if s_rd_addr < x"00000020" then
                    v_valid := s_reg_ready_comb;
                elsif s_rd_addr >= x"00001000" and s_rd_addr <= x"00002FFF" then
                    v_valid := s_rvalid_ram;
                elsif s_rd_addr = x"00003100" then
                    v_valid := fifo_out_valid;
                else
                    v_valid := '1';
                end if;

                if rready = '1' and v_valid = '1' then

                    if s_rd_addr = x"00003100" then
                        if fifo_out_valid = '0' then
                            s_rresp_reg <= "10";
                        else
                            s_rresp_reg <= "00";
                        end if;
                        s_rd_active <= '0';
					else
                        s_rd_active <= '0';
                        s_rresp_reg <= "00";
                    end if;
                end if;
            end if;

        end if;
    end process;

    --------------------------------------------------------------------
    -- REGISTRI READ COMBINATORIO
    --------------------------------------------------------------------
    reg_read_comb_proc : process(s_rd_addr, s_reg0, s_reg1, s_reg2, s_reg3,
                                 s_reg4, s_reg5, s_reg6, s_reg7)
    begin
        s_reg_ready_comb <= '1';
        case s_rd_addr(4 downto 2) is
            when "000" => s_reg_data_comb <= s_reg0;
            when "001" => s_reg_data_comb <= s_reg1;
            when "010" => s_reg_data_comb <= s_reg2;
            when "011" => s_reg_data_comb <= s_reg3;
            when "100" => s_reg_data_comb <= s_reg4;
            when "101" => s_reg_data_comb <= s_reg5;
            when "110" => s_reg_data_comb <= s_reg6;
            when "111" => s_reg_data_comb <= s_reg7;
            when others =>
                s_reg_ready_comb <= '0';
                s_reg_data_comb  <= (others => '0');
        end case;
    end process;

    --------------------------------------------------------------------
    -- RAM CONTROL (AXI-Lite)
    --------------------------------------------------------------------
    process(
        s_wr_active,
        wvalid,
        s_wr_addr,
        wdata,
        wstrb,
        s_rd_active,
        s_rd_addr,
        s_ram_addr
    )
        variable v_cs    : std_logic;
        variable v_we    : std_logic;
        variable v_addr  : unsigned(9 downto 0);
        variable v_wstrb : std_logic_vector(3 downto 0);
        variable v_din   : std_logic_vector(31 downto 0);
    begin
        v_cs    := '0';
        v_we    := '0';
        v_addr  := s_ram_addr;
        v_din   := (others => '0');
        v_wstrb := (others => '0');

        if s_wr_active = '1' and wvalid = '1' and
           s_wr_addr >= x"00001000" and s_wr_addr <= x"00002FFF" then

            v_cs    := '1';
            v_we    := '1';
            v_addr  := unsigned(s_wr_addr(11 downto 2));
            v_wstrb := wstrb;
            v_din   := wdata;

        elsif s_rd_active = '1' and
              s_rd_addr >= x"00001000" and s_rd_addr <= x"00002FFF" then

            v_cs   := '1';
            v_we   := '0';
            v_addr := unsigned(s_rd_addr(11 downto 2));
        end if;

        s_ram_cs_next    <= v_cs;
        s_ram_we_next    <= v_we;
        s_ram_addr_next  <= v_addr;
        s_ram_wstrb_next <= v_wstrb;
        s_ram_din_next   <= v_din;
    end process;

    --------------------------------------------------------------------
    -- RAM PROCESS
    --------------------------------------------------------------------
    process(clk, resetn)
    begin
        if resetn = '0' then
            s_ram_cs         <= '0';
            s_ram_we         <= '0';
            s_ram_addr       <= (others => '0');
            s_ram_din        <= (others => '0');
            s_ram_read_valid <= '0';
            s_ram_ready      <= '0';
            s_ram_cmd_addr   <= (others => '0');
            s_ram_wstrb      <= (others => '0');

        elsif rising_edge(clk) then
            s_ram_cs    <= s_ram_cs_next;
            s_ram_we    <= s_ram_we_next;
            s_ram_addr  <= s_ram_addr_next;
            s_ram_din   <= s_ram_din_next;
            s_ram_wstrb <= s_ram_wstrb_next;

            if s_ram_cs_next = '1' and s_ram_we_next = '0' then
                s_ram_cmd_addr <= s_ram_addr_next;
            end if;

            s_ram_read_valid <= s_ram_cs_next and (not s_ram_we_next);
            s_ram_ready      <= s_ram_read_valid;
        end if;
    end process;

    --------------------------------------------------------------------
    -- VALID RAM
    --------------------------------------------------------------------
    s_rvalid_ram <= s_ram_ready and s_rd_active;

	--------------------------------------------------------------------
	-- MUX FINALE (AXI-Lite) — versione corretta
	--------------------------------------------------------------------
	process(
		s_rd_active,
		s_rd_addr,
		s_reg_data_comb,
		s_reg_ready_comb,
		s_ram_dout,
		s_rvalid_ram,
		fifo_out_valid,
		fifo_out_data,
		s_rresp_reg
	)
	begin
		s_rdata  <= (others => '0');
		s_rvalid <= '0';
		s_rresp  <= "00";

		if s_rd_active = '1' then

			-- REGISTRI
			if s_rd_addr < x"00000020" then
				s_rdata  <= s_reg_data_comb;
				s_rvalid <= s_reg_ready_comb;
				s_rresp  <= s_rresp_reg;

			-- RAM
			elsif s_rd_addr >= x"00001000" and s_rd_addr <= x"00002FFF" then
				s_rdata  <= s_ram_dout;
				s_rvalid <= s_rvalid_ram;
				s_rresp  <= s_rresp_reg;

			-- FIFO @ 0x00003100
			elsif s_rd_addr = x"00003100" then
				s_rdata  <= fifo_out_data;
				s_rvalid <= fifo_out_valid;  -- ⭐ niente '1' forzato
				s_rresp  <= s_rresp_reg;     -- SLVERR/OKAY deciso nel processo sequenziale

			-- 0x4000, 0x4004, 0x4008 → risposte immediate
			elsif s_rd_addr = x"00004000"
			      or s_rd_addr = x"00004004"
			      or s_rd_addr = x"00004008" then

				s_rdata  <= (others => '0');
				s_rvalid <= '1';
				s_rresp  <= s_rresp_reg;

			-- 0x400C → TIMEOUT: nessuna risposta
			elsif s_rd_addr = x"0000400C" then
				s_rdata  <= (others => '0');
				s_rvalid <= '0';       -- mai 1
				s_rresp  <= "00";      -- irrilevante, il master va in timeout

			-- indirizzo illegale
			else
				s_rdata  <= (others => '0');
				s_rvalid <= '1';      -- se vuoi DECERR immediato
				s_rresp  <= "11";     -- DECERR
			end if;

		end if;
	end process;


end architecture;
