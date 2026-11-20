-- ======================================================================
--  DexterLab™
--  Copyright (c) DexterLab
--  Released as free example code for educational and non-commercial use.
--  No warranty is provided. Use at your own risk.
--  © 2026 DexterLab
-- ======================================================================
--  File: cmd_axi_lite.vhd
--  Author: Dexter
--  Date: 2026-11-04
--  Version: 1.0
-- ======================================================================

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.cmd_cfg.all;
use work.cmd_eval_pkg.all;
use work.cmd_cmd_pkg.all;
use work.cmd_math_pkg.all;

entity cmd_axi_lite is
    port (
        clk     : in  std_logic;
        resetn  : in  std_logic;

        valid    : in  std_logic;
        ready    : out std_logic;

        cmd      : in  t_cmd_out;
        rsp_in   : in  t_rsp_out;
        rsp_out  : out t_rsp_in;

        awaddr   : out std_logic_vector(C_ADDR_WIDTH-1 downto 0);
        awprot   : out std_logic_vector(2 downto 0);
        awvalid  : out std_logic;
        awready  : in  std_logic;

        wdata    : out std_logic_vector(C_DATA_WIDTH-1 downto 0);
        wstrb    : out std_logic_vector((C_DATA_WIDTH/8)-1 downto 0);
        wvalid   : out std_logic;
        wready   : in  std_logic;

        bresp    : in  std_logic_vector(1 downto 0);
        bvalid   : in  std_logic;
        bready   : out std_logic;

        araddr   : out std_logic_vector(C_ADDR_WIDTH-1 downto 0);
        arprot   : out std_logic_vector(2 downto 0);
        arvalid  : out std_logic;
        arready  : in  std_logic;

        rdata    : in  std_logic_vector(C_DATA_WIDTH-1 downto 0);
        rresp    : in  std_logic_vector(1 downto 0);
        rvalid   : in  std_logic;
        rready   : out std_logic
    );
end entity cmd_axi_lite;

architecture rtl of cmd_axi_lite is

    --------------------------------------------------------------------
    -- FSM
    --------------------------------------------------------------------
    type t_state is (
        idle,
        wr_aw,
        wr_w,
        wr_resp,
        rd_ar,
        rd_r,
        rd_resp
    );
    signal state_current : t_state := idle;
    signal state_next    : t_state := idle;

    type t_burst_kind is (BK_SINGLE, BK_INCR, BK_WRAP, BK_FIFO);
    signal s_burst_kind : t_burst_kind := BK_SINGLE;

    signal s_cmd_id_cur : std_logic_vector(C_ID_WIDTH-1 downto 0) := (others => '0');
    signal s_addr_cur   : std_logic_vector(C_ADDR_WIDTH-1 downto 0) := (others => '0');
    signal s_addr_start : std_logic_vector(C_ADDR_WIDTH-1 downto 0) := (others => '0');

    signal s_data_cur   : std_logic_vector(C_DATA_WIDTH-1 downto 0) := (others => '0');

    signal s_burst_len_cur : integer range 1 to 256 := 1;

    signal s_count_beat : integer range 0 to 256 := 0;

    signal s_wvalid_reg : std_logic := '0';
    signal s_wdata_cur  : std_logic_vector(C_DATA_WIDTH-1 downto 0) := (others => '0');
    signal s_wstrb_cur  : std_logic_vector((C_DATA_WIDTH/8)-1 downto 0) := (others => '0');
    signal s_w_index    : integer range 0 to 255 := 0;

    signal s_rd_valid : std_logic := '0';
    signal s_rd_last  : std_logic := '0';
    signal s_rd_data  : std_logic_vector(C_DATA_WIDTH-1 downto 0) := (others => '0');
    signal s_rd_id    : std_logic_vector(C_ID_WIDTH-1 downto 0) := (others => '0');
    signal s_r_index  : integer range 0 to 255 := 0;

    signal s_wr_valid : std_logic := '0';
    signal s_wr_last  : std_logic := '0';
    signal s_wr_data  : std_logic_vector(C_DATA_WIDTH-1 downto 0) := (others => '0');
    signal s_wr_id    : std_logic_vector(C_ID_WIDTH-1 downto 0) := (others => '0');

    signal s_err_valid : std_logic := '0';
    signal s_err_code  : std_logic_vector(7 downto 0) := (others => '0');
    signal s_err_addr  : std_logic_vector(31 downto 0) := (others => '0');
    signal s_err_beat  : std_logic_vector(7 downto 0) := (others => '0');
    signal s_err_id    : std_logic_vector(C_ID_WIDTH-1 downto 0) := (others => '0');
    signal s_err_r_index : integer range 0 to 255;
    signal s_err_w_index : integer range 0 to 255;

    signal s_rready : std_logic := '0';
    signal s_bready : std_logic := '0';

    signal s_cmd_is_write : std_logic := '0';

    signal s_ready : std_logic := '0';

    signal s_timeout_cnt : integer range 0 to C_MAX_AXI_TIMEOUT := 0;
	signal s_timeout     : std_logic := '0';
	signal s_timeout_reg : std_logic := '0';

    signal s_4k_check_ok    : std_logic := '1';
    signal s_burst_check_ok : std_logic := '1';

    signal s_beat_done : std_logic := '0';
    signal s_cmd_done  : std_logic := '0';

    signal s_wrap_size     : integer range 0 to 4096 := 0;
    signal s_wrap_base     : std_logic_vector(C_ADDR_WIDTH-1 downto 0) := (others => '0');
    signal s_start_offset  : integer range 0 to 4096 := 0;

    -- impulso di log WRITE
    signal s_wr_log_pulse : std_logic := '0';

	signal s_last_beat : std_logic := '0';

	signal s_addr_prev : std_logic_vector(C_ADDR_WIDTH-1 downto 0);

begin

    --------------------------------------------------------------------
    -- Boundary check
    --------------------------------------------------------------------
    boundary_check_proc : process(cmd)
        variable start_addr      : unsigned(C_ADDR_WIDTH-1 downto 0);
        variable end_addr        : unsigned(C_ADDR_WIDTH-1 downto 0);
        variable next_4k         : unsigned(C_ADDR_WIDTH-1 downto 0);
        variable burst_len_live  : integer;
        variable beat_bytes      : integer;
    begin
        s_4k_check_ok <= '1';

        if cmd.cmd_burst = '0' or cmd.cmd_fifo = '1' then
            s_4k_check_ok <= '1';
        else
            if cmd.cmd_len < 1 then
                burst_len_live := 1;
            elsif cmd.cmd_len > 256 then
                burst_len_live := 256;
            else
                burst_len_live := cmd.cmd_len;
            end if;

            beat_bytes := C_DATA_WIDTH / 8;

            start_addr := unsigned(cmd.cmd_addr);
            end_addr   := start_addr + to_unsigned(burst_len_live * beat_bytes, C_ADDR_WIDTH);
            next_4k    := next_4k_boundary(cmd.cmd_addr);

            if end_addr > next_4k then
                s_4k_check_ok <= '0';
            else
                s_4k_check_ok <= '1';
            end if;
        end if;
    end process;

    --------------------------------------------------------------------
    -- Burst semantic check
    --------------------------------------------------------------------
    burst_check_proc : process(cmd)
        variable burst_len_live : integer;
        variable beat_bytes     : integer;
        variable addr_int       : integer;
    begin
        s_burst_check_ok <= '1';

        if cmd.cmd_len < 1 then
            burst_len_live := 1;
        elsif cmd.cmd_len > 256 then
            burst_len_live := 256;
        else
            burst_len_live := cmd.cmd_len;
        end if;

        beat_bytes := C_DATA_WIDTH / 8;
        addr_int   := to_integer(unsigned(cmd.cmd_addr));

        if cmd.cmd_burst = '0' then
            s_burst_check_ok <= '1';
        elsif cmd.cmd_fifo = '1' then
            s_burst_check_ok <= '1';
        elsif (addr_int mod beat_bytes) /= 0 then
            s_burst_check_ok <= '0';
        elsif cmd.cmd_wrap = '1' then
            if not (burst_len_live = 2 or
                    burst_len_live = 4 or
                    burst_len_live = 8 or
                    burst_len_live = 16 or
                    burst_len_live = 32 or
                    burst_len_live = 64 or
                    burst_len_live = 128 or
                    burst_len_live = 256) then
                s_burst_check_ok <= '0';
            else
                s_burst_check_ok <= '1';
            end if;
        else
            s_burst_check_ok <= '1';
        end if;
    end process;

    --------------------------------------------------------------------
    -- Registro di stato + impulso log WRITE
    --------------------------------------------------------------------
    fsm_sync_state_proc : process(clk, resetn)
    begin
        if resetn = '0' then
            state_current   <= idle;
            s_wr_log_pulse  <= '0';

        elsif rising_edge(clk) then

            -- default
            s_wr_log_pulse <= '0';

            -- impulso generato nel ciclo SUCCESSIVO alla transizione wr_w → wr_resp
            if state_current /= wr_resp and state_next = wr_resp then
                s_wr_log_pulse <= '1';
            end if;

            state_current <= state_next;
        end if;
    end process;

    --------------------------------------------------------------------
    -- Timeout management
    --------------------------------------------------------------------
    fsm_sync_timeout_proc : process(clk, resetn)
    begin
        if resetn = '0' then
			s_timeout_cnt   <= 0;
			s_timeout       <= '0';
			s_timeout_reg   <= '0';

        elsif rising_edge(clk) then

			----------------------------------------------------------------
			-- Timeout counter
			----------------------------------------------------------------
			if state_current = rd_r then
				if rvalid = '1' and s_rready = '1' then
					s_timeout_cnt <= 0;
					s_timeout <= '0';
				elsif s_timeout_cnt < C_MAX_AXI_TIMEOUT and s_timeout = '0' then
					s_timeout_cnt <= s_timeout_cnt + 1;
					s_timeout <= '0';
				elsif s_timeout_cnt = C_MAX_AXI_TIMEOUT then
					s_timeout_cnt <= 0;
					s_timeout <= '1';
				else
					s_timeout_cnt <= 0;
					s_timeout <= '0';
				end if;

			elsif state_current = wr_resp then
				if bvalid = '1' and s_bready = '1' then
					s_timeout_cnt <= 0;
					s_timeout <= '0';
				elsif s_timeout_cnt < C_MAX_AXI_TIMEOUT and s_timeout = '0' then
					s_timeout_cnt <= s_timeout_cnt + 1;
					s_timeout <= '0';
				elsif s_timeout_cnt = C_MAX_AXI_TIMEOUT then
					s_timeout_cnt <= 0;
					s_timeout <= '1';
				else
					s_timeout_cnt <= 0;
					s_timeout <= '0';
				end if;

			else
				s_timeout_cnt <= 0;
				s_timeout <= '0';
			end if;

			----------------------------------------------------------------
			-- ⭐ LATCH TIMEOUT PER IL BEAT
			----------------------------------------------------------------
			if s_timeout = '1' then
				-- TIMEOUT SCATTATO → LATCH
				s_timeout_reg <= '1';

			elsif s_beat_done = '1' then
				-- BEAT CONSUMATO → CLEAR DEL TIMEOUT
				s_timeout_reg <= '0';

			end if;

		end if;
    end process;

	--------------------------------------------------------------------
	-- Latch parametri comando + timeout + registri dati READ + WRITE addr update
	--------------------------------------------------------------------
	fsm_sync_data_proc : process(clk, resetn)
		variable v_len       : integer;
		variable beat_bytes  : integer;
		variable wrap_mask   : unsigned(C_ADDR_WIDTH-1 downto 0);
		variable wrap_base_u : unsigned(C_ADDR_WIDTH-1 downto 0);
		variable addr_u      : unsigned(C_ADDR_WIDTH-1 downto 0);
		variable offset      : integer;
		variable next_addr   : unsigned(C_ADDR_WIDTH-1 downto 0);
	begin
		if resetn = '0' then

			s_cmd_id_cur    <= (others => '0');
			s_addr_cur      <= (others => '0');
			s_addr_start    <= (others => '0');
			s_data_cur      <= (others => '0');

			s_burst_len_cur <= 1;
			s_cmd_is_write  <= '0';

			s_burst_kind    <= BK_SINGLE;

			s_wrap_size     <= 0;
			s_wrap_base     <= (others => '0');
			s_start_offset  <= 0;

			s_rd_valid  <= '0';
			s_rd_last   <= '0';
			s_rd_data   <= (others => '0');
			s_rd_id     <= (others => '0');
			s_r_index   <= 0;
			s_err_r_index <= 0;

		elsif rising_edge(clk) then


			----------------------------------------------------------------
			-- Latch del comando (solo se valido e check OK)
			----------------------------------------------------------------
			if state_current = idle and valid = '1' and s_ready = '1' then

				if s_4k_check_ok = '1' and s_burst_check_ok = '1' then

					v_len := cmd.cmd_len;
					if v_len < 1 then
						v_len := 1;
					elsif v_len > 256 then
						v_len := 256;
					end if;

					s_burst_len_cur <= v_len;
					beat_bytes := C_DATA_WIDTH / 8;

					s_cmd_is_write <= cmd.cmd_write;
					s_cmd_id_cur   <= std_logic_vector(cmd.cmd_id);
					s_addr_start   <= std_logic_vector(cmd.cmd_addr);
					s_addr_cur     <= std_logic_vector(cmd.cmd_addr);
					s_data_cur     <= cmd.cmd_data(0);

					s_r_index      <= 0;

					if cmd.cmd_burst = '0' then
						s_burst_kind <= BK_SINGLE;
					elsif cmd.cmd_fifo = '1' then
						s_burst_kind <= BK_FIFO;
					elsif cmd.cmd_wrap = '1' then
						s_burst_kind <= BK_WRAP;
					else
						s_burst_kind <= BK_INCR;
					end if;

					if cmd.cmd_wrap = '1' then
						s_wrap_size <= v_len * beat_bytes;

						wrap_mask   := not to_unsigned((v_len * beat_bytes) - 1, C_ADDR_WIDTH);
						addr_u      := unsigned(cmd.cmd_addr);
						wrap_base_u := addr_u and wrap_mask;

						s_wrap_base    <= std_logic_vector(wrap_base_u);
						s_start_offset <= to_integer(addr_u - wrap_base_u);
					else
						s_wrap_size    <= 0;
						s_wrap_base    <= (others => '0');
						s_start_offset <= 0;
					end if;

				end if;
			end if;

			----------------------------------------------------------------
			-- Registri dati di ritorno (solo READ)
			----------------------------------------------------------------
			s_rd_valid <= '0';

			if (state_current = rd_r and rvalid = '1' and s_rready = '1') or
			    (state_current = rd_r and s_timeout = '1') then
			    s_err_r_index <= s_r_index;
				s_rd_valid <= '1';
				if s_timeout = '1' then
					-- beat di TIMEOUT → dato sintetico
					s_rd_data <= x"DEADBEEF";
				else
					-- beat normale
					s_rd_data <= rdata;
				end if;
				s_rd_id    <= s_cmd_id_cur;

				if s_count_beat = 1 then
					s_rd_last <= '1';
				else
					s_rd_last <= '0';
				end if;

				----------------------------------------------------------------
				-- Aggiornamento indirizzo per INCR/WRAP/FIFO (READ)
				----------------------------------------------------------------
				if s_burst_len_cur > 1 then

					case s_burst_kind is

						when BK_INCR =>
							next_addr := unsigned(s_addr_cur) +
										to_unsigned(C_DATA_WIDTH/8, C_ADDR_WIDTH);
							s_addr_cur <= std_logic_vector(next_addr);

						when BK_WRAP =>
							offset := s_start_offset + (s_r_index + 1) * (C_DATA_WIDTH/8);

							if s_wrap_size > 0 then
								offset := offset mod s_wrap_size;
							else
								offset := 0;
							end if;

							next_addr := unsigned(s_wrap_base) +
										to_unsigned(offset, C_ADDR_WIDTH);

							s_addr_cur <= std_logic_vector(next_addr);

						when BK_FIFO =>
							null;

						when BK_SINGLE =>
							null;

					end case;

					if s_r_index < s_burst_len_cur - 1 then
						s_r_index <= s_r_index + 1;
					end if;
				end if;

			else
				s_rd_last <= '0';
			end if;

			----------------------------------------------------------------
			-- Aggiornamento indirizzo per INCR/WRAP/FIFO (WRITE)
			----------------------------------------------------------------
			if (state_current = wr_resp and bvalid='1' and s_bready='1') or
			    (state_current = wr_resp and s_timeout = '1') then

				if s_burst_len_cur > 1 then

					case s_burst_kind is

						when BK_INCR =>
							s_addr_cur <= std_logic_vector(
								unsigned(s_addr_cur) + to_unsigned(C_DATA_WIDTH/8, C_ADDR_WIDTH)
							);

						when BK_WRAP =>
							offset := s_start_offset + (s_w_index + 1) * (C_DATA_WIDTH/8);

							if s_wrap_size > 0 then
								offset := offset mod s_wrap_size;
							else
								offset := 0;
							end if;

							next_addr := unsigned(s_wrap_base) +
										to_unsigned(offset, C_ADDR_WIDTH);

							s_addr_cur <= std_logic_vector(next_addr);

						when BK_FIFO =>
							null;

						when BK_SINGLE =>
							null;

					end case;

				end if;

			end if;

		end if;
	end process;


	--------------------------------------------------------------------
	-- Generazione beat_done (solo impulso per beat)
	--------------------------------------------------------------------
	beat_done_proc : process(clk, resetn)
	begin
		if resetn = '0' then
			s_beat_done <= '0';
			s_last_beat  <= '0';

		elsif rising_edge(clk) then

			s_beat_done <= '0';

			-- beat normale WRITE
			if state_current = wr_resp and bvalid='1' and s_bready='1' then
				s_beat_done <= '1';
			end if;

			-- beat normale READ
			if state_current = rd_r and rvalid='1' and s_rready='1' then
				s_beat_done <= '1';
			end if;

			-- ⭐ beat “virtuale” per TIMEOUT READ
			if state_current = rd_r and s_timeout = '1' then
				s_beat_done <= '1';
			end if;

			-- ⭐ (opzionale) beat “virtuale” per TIMEOUT WRITE
			if state_current = wr_resp and s_timeout = '1' then
				s_beat_done <= '1';
			end if;

			if s_count_beat = 1 then
				s_last_beat <= '1';
			else
				s_last_beat <= '0';
			end if;

		end if;
	end process;

    --------------------------------------------------------------------
    -- Beat counter (len → 0)
    --------------------------------------------------------------------
	beat_counter_proc : process(clk, resetn)
		variable v_len : integer;
	begin
		if resetn='0' then
			s_count_beat <= 0;

		elsif rising_edge(clk) then

			-- Latch iniziale del burst simulato
			if state_current = idle and valid='1' and s_ready='1'
			and s_4k_check_ok='1' and s_burst_check_ok='1' then

				v_len := cmd.cmd_len;
				if v_len < 1 then
					v_len := 1;
				elsif v_len > 256 then
					v_len := 256;
				end if;

				s_count_beat <= v_len;
			end if;

			----------------------------------------------------------------
			-- Decremento beat normale WRITE
			----------------------------------------------------------------
			if state_current = wr_resp and bvalid='1' and s_bready='1' then
				if s_count_beat > 0 then
					s_count_beat <= s_count_beat - 1;
				end if;
			end if;

			----------------------------------------------------------------
			-- Decremento beat normale READ
			----------------------------------------------------------------
			if state_current = rd_r and rvalid='1' and s_rready='1' then
				if s_count_beat > 0 then
					s_count_beat <= s_count_beat - 1;
				end if;
			end if;

			----------------------------------------------------------------
			-- ⭐ Decremento beat per TIMEOUT (READ)
			----------------------------------------------------------------
			if state_current = rd_r and s_timeout = '1' then
				if s_count_beat > 0 then
					s_count_beat <= s_count_beat - 1;
				end if;
			end if;

			----------------------------------------------------------------
			-- ⭐ Decremento beat per TIMEOUT (WRITE) – opzionale
			----------------------------------------------------------------
			if state_current = wr_resp and s_timeout = '1' then
				if s_count_beat > 0 then
					s_count_beat <= s_count_beat - 1;
				end if;
			end if;

		end if;
	end process;

	--------------------------------------------------------------------
	-- Generazione risposte (ERRORI + OKAY + cmd_done)
	--------------------------------------------------------------------
	fsm_sync_resp_proc : process(clk, resetn)
	begin
		if resetn = '0' then

			s_err_valid <= '0';
			s_err_code  <= (others => '0');
			s_err_addr  <= (others => '0');
			s_err_id    <= (others => '0');
			s_err_beat  <= (others => '0');
			s_cmd_done  <= '0';

		elsif rising_edge(clk) then

			-- default
			s_err_valid <= '0';
			s_cmd_done  <= '0';

			----------------------------------------------------------------
			-- BOUNDARY_ERR
			----------------------------------------------------------------
			if state_current = idle and valid='1' and s_ready='1' and s_4k_check_ok='0' then
				s_err_valid <= '1';
				s_err_code  <= x"16";
				s_err_addr  <= s_addr_cur;
				s_err_id    <= s_cmd_id_cur;
				s_err_beat  <= (others => '0');
				s_cmd_done  <= '1';
			end if;

			----------------------------------------------------------------
			-- BURST_ERR
			----------------------------------------------------------------
			if state_current = idle and valid='1' and s_ready='1' and s_burst_check_ok='0' then
				s_err_valid <= '1';
				s_err_code  <= x"17";
				s_err_addr  <= s_addr_cur;
				s_err_id    <= s_cmd_id_cur;
				s_err_beat  <= (others => '0');
				s_cmd_done  <= '1';
			end if;

			----------------------------------------------------------------
			-- TIMEOUT WRITE (parallel path)
			----------------------------------------------------------------
			if s_cmd_is_write='1' and s_timeout_reg='1' then
				s_err_valid <= '1';
				s_err_code  <= x"14";  -- TIMEOUT
				s_err_addr  <= s_addr_cur;
				s_err_id    <= s_cmd_id_cur;
				s_err_beat  <= std_logic_vector(to_unsigned(s_err_w_index, 8));

				if s_last_beat='1' then
					s_cmd_done <= '1';
				end if;
			end if;

			----------------------------------------------------------------
			-- TIMEOUT READ (parallel path)
			----------------------------------------------------------------
			if s_cmd_is_write='0' and s_timeout_reg='1' then
				s_err_valid <= '1';
				s_err_code  <= x"14";  -- TIMEOUT
				s_err_addr  <= s_addr_cur;
				s_err_id    <= s_cmd_id_cur;
				s_err_beat  <= std_logic_vector(to_unsigned(s_err_r_index, 8));

				if s_last_beat='1' then
					s_cmd_done <= '1';
				end if;
			end if;

			----------------------------------------------------------------
			-- WRITE-family (OKAY/SLVERR/DECERR)
			----------------------------------------------------------------
			if s_cmd_is_write='1' then
				if state_current = wr_resp and bvalid='1' and s_bready='1' then

					s_err_id   <= s_cmd_id_cur;
					s_err_addr <= s_addr_cur;
					s_err_beat <= std_logic_vector(to_unsigned(s_w_index, 8));

					case bresp is
						when "00" => s_err_valid <= '1'; s_err_code <= x"10";
						when "10" => s_err_valid <= '1'; s_err_code <= x"12";
						when "11" => s_err_valid <= '1'; s_err_code <= x"13";
						when others => s_err_valid <= '1'; s_err_code <= x"11";
					end case;

					if s_last_beat='1' then
						s_cmd_done <= '1';
					end if;

				end if;
			end if;

			----------------------------------------------------------------
			-- READ-family (OKAY/SLVERR/DECERR)
			----------------------------------------------------------------
			if s_cmd_is_write='0' then

				-- latch codice nel ciclo di rvalid
				if state_current = rd_r and rvalid='1' and s_rready='1' then

					s_err_id   <= s_cmd_id_cur;
					s_err_addr <= s_addr_cur;
					s_err_beat <= std_logic_vector(to_unsigned(s_r_index, 8));

					case rresp is
						when "00" => s_err_code <= x"10";
						when "10" => s_err_code <= x"12";
						when "11" => s_err_code <= x"13";
						when others => s_err_code <= x"11";
					end case;

				end if;

				-- risposta READ ritardata
				if state_current = rd_r and s_beat_done='1' then
					s_err_valid <= '1';

					if s_last_beat='1' then
						s_cmd_done <= '1';
					end if;
				end if;

				-- clear
				if s_cmd_done='1' then
					s_err_valid <= '0';
					s_cmd_done  <= '0';
				end if;

			end if;

		end if;
	end process;









	fsm_comb_proc : process(
		state_current,
		valid,
		cmd,
		s_ready,
		s_4k_check_ok,
		awready,
		wready,
		arready,
		s_beat_done,
		s_cmd_done,
		s_last_beat
	)
	begin
		state_next <= state_current;

		case state_current is

			----------------------------------------------------------------
			-- IDLE → decide WRITE o READ
			----------------------------------------------------------------
			when idle =>
				if valid='1' and s_ready='1' then
					if s_4k_check_ok='0' then
						state_next <= idle;
					else
						if cmd.cmd_write='1' then
							state_next <= wr_aw;
						else
							state_next <= rd_ar;
						end if;
					end if;
				end if;

			----------------------------------------------------------------
			-- WRITE ADDRESS
			----------------------------------------------------------------
			when wr_aw =>
				if awready='1' then
					state_next <= wr_w;
				end if;

			----------------------------------------------------------------
			-- WRITE DATA
			----------------------------------------------------------------
			when wr_w =>
				if wready='1' then
					state_next <= wr_resp;   -- ex wr_b
				end if;

			----------------------------------------------------------------
			-- WRITE RESP (ex wr_b)
			-- beat AXI-Lite → s_beat_done
			-- ultimo beat → wr_resp → idle
			-- non ultimo beat → wr_aw
			----------------------------------------------------------------
			when wr_resp =>

				if s_beat_done='1' then

					if s_cmd_done='1' then
						-- ultimo beat → chiusura comando
						state_next <= idle;

					else
						-- prossimo beat
						state_next <= wr_aw;
					end if;

				end if;

			----------------------------------------------------------------
			-- READ ADDRESS
			----------------------------------------------------------------
			when rd_ar =>
				if arready='1' then
					state_next <= rd_r;
				end if;

			----------------------------------------------------------------
			-- READ DATA (beat AXI-Lite)
			-- rvalid arriva nello stesso ciclo del beat
			-- ma la chiusura comando deve avvenire un ciclo dopo → rd_resp
			----------------------------------------------------------------
			when rd_r =>

				if s_beat_done='1' then

					if s_last_beat = '1' then
						state_next <= rd_resp;
					else
						state_next <= rd_ar;
					end if;

				end if;

			----------------------------------------------------------------
			-- READ RESP (nuovo stato)
			-- chiusura comando READ un ciclo dopo il beat
			----------------------------------------------------------------
			when rd_resp =>
				state_next <= idle;

			----------------------------------------------------------------
			when others =>
				state_next <= idle;

		end case;
	end process;


    --------------------------------------------------------------------
    -- Canale AXI WRITE DATA (W): wdata, wvalid, index
    --------------------------------------------------------------------
    axi_w_proc : process(clk, resetn)
    begin
        if resetn='0' then
            s_wvalid_reg <= '0';
            s_wdata_cur  <= (others => '0');
            s_wstrb_cur  <= (others => '0');
            s_w_index    <= 0;
            s_err_w_index    <= 0;

        elsif rising_edge(clk) then

            if state_current = wr_w then

                if s_wvalid_reg = '0' then
                    s_wdata_cur  <= cmd.cmd_data(s_w_index);
                    s_wstrb_cur  <= cmd.cmd_wstrb;
                    s_wvalid_reg <= '1';
                end if;

                if s_wvalid_reg='1' and wready='1' then
                    s_wvalid_reg <= '0';
                end if;

            elsif state_current = wr_resp then

				s_err_w_index <= s_w_index;

                if bvalid='1' and s_bready='1' then
                    if s_burst_len_cur > 1 and s_w_index < s_burst_len_cur - 1 then
                        s_w_index <= s_w_index + 1;
                    end if;
                end if;

                if s_cmd_done='1' then
                    s_w_index <= 0;
                end if;

            else
                if s_wvalid_reg='1' and wready='1' then
                    s_wvalid_reg <= '0';
                end if;
            end if;

        end if;
    end process;

	--------------------------------------------------------------------
	-- Copia WRITE → parser (LOG con impulso s_wr_log_pulse)
	--------------------------------------------------------------------
	wr_copy_proc : process(clk, resetn)
	begin
		if resetn='0' then
			s_wr_valid <= '0';
			s_wr_last  <= '0';
			s_wr_data  <= (others => '0');
			s_wr_id    <= (others => '0');

		elsif rising_edge(clk) then

			s_wr_valid <= '0';
			s_wr_last  <= '0';

			-- LOG WRITE: un solo ciclo, dati già registrati
			if s_cmd_is_write='1' and s_wr_log_pulse='1' then
				s_wr_valid <= '1';
				s_wr_id    <= s_cmd_id_cur;

				----------------------------------------------------------------
				-- Dato WRITE verso parser:
				-- - normale: s_wdata_cur
				-- - timeout: DEADBEEF
				----------------------------------------------------------------
				if s_timeout = '1' then
					s_wr_data <= x"DEADBEEF";
				else
					s_wr_data <= s_wdata_cur;
				end if;

				if s_w_index = s_burst_len_cur - 1 then
					s_wr_last <= '1';
				end if;
			end if;

		end if;
	end process;

	--------------------------------------------------------------------
	-- Processo AXI OUT pipelinato (solo segnali AXI)
	--------------------------------------------------------------------
	axi_out_proc : process(clk, resetn)
	begin
		if resetn = '0' then

			awvalid <= '0';
			awaddr  <= (others => '0');
			awprot  <= (others => '0');

			arvalid <= '0';
			araddr  <= (others => '0');
			arprot  <= (others => '0');

			s_bready  <= '0';
			s_rready  <= '0';

		elsif rising_edge(clk) then

			-- default: nessun segnale AXI attivo
			awvalid <= '0';
			arvalid <= '0';
			s_bready  <= '0';
			s_rready  <= '0';

			case state_current is

				----------------------------------------------------------------
				-- WRITE ADDRESS
				----------------------------------------------------------------
				when wr_aw =>
					awvalid <= '1';
					awaddr  <= s_addr_cur;
					awprot  <= cmd.cmd_prot;

				----------------------------------------------------------------
				-- WRITE RESPONSE (ex wr_b)
				-- beat AXI WRITE → bready = 1
				----------------------------------------------------------------
				when wr_resp =>
					s_bready <= '1';

				----------------------------------------------------------------
				-- READ ADDRESS
				----------------------------------------------------------------
				when rd_ar =>
					arvalid <= '1';
					araddr  <= s_addr_cur;
					arprot  <= cmd.cmd_prot;

				----------------------------------------------------------------
				-- READ DATA (beat AXI READ)
				-- rready = 1 SOLO nel ciclo del beat
				----------------------------------------------------------------
				when rd_r =>
					s_rready <= '1';

				----------------------------------------------------------------
				-- READ RESP (nuovo stato)
				-- nessun segnale AXI → tutto default
				----------------------------------------------------------------
				when rd_resp =>
					null;

				----------------------------------------------------------------
				when others =>
					null;

			end case;
		end if;
	end process;


    --------------------------------------------------------------------
    -- Handshake verso parser
    --------------------------------------------------------------------
    s_ready <= '1' when state_current = idle else '0';
    ready   <= s_ready;

    --------------------------------------------------------------------
    -- Uscite canale W
    --------------------------------------------------------------------
    wstrb  <= s_wstrb_cur;
    wdata  <= s_wdata_cur;
    wvalid <= s_wvalid_reg;

    --------------------------------------------------------------------
    -- Uscite canale R/B
    --------------------------------------------------------------------
    rready <= s_rready;
    bready <= s_bready;

    --------------------------------------------------------------------
    -- Uscite verso wrapper: RECORD rsp
    --------------------------------------------------------------------
	rsp_out.rsp_valid <= s_rd_valid when s_cmd_is_write = '0'
						else s_wr_valid;

	rsp_out.rsp_last  <= s_rd_last  when s_cmd_is_write = '0'
						else s_wr_last;

	rsp_out.rsp_data  <= s_rd_data  when s_cmd_is_write = '0'
						else s_wr_data;

	rsp_out.rsp_id    <= s_rd_id    when s_cmd_is_write = '0'
						else s_wr_id;

	rsp_out.rsp_end_cmd   <= s_cmd_done;
	rsp_out.rsp_err_valid <= s_err_valid;
	rsp_out.rsp_err_code  <= s_err_code;
	rsp_out.rsp_err_addr  <= s_err_addr;
	rsp_out.rsp_err_beat  <= s_err_beat;
	rsp_out.rsp_err_id    <= s_err_id;

end architecture rtl;
