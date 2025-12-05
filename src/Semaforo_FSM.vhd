library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Semaforo_FSM is
    port(
        clk     : in  std_logic;
        reset   : in  std_logic;
        verde   : out std_logic;
        amarillo: out std_logic;
        rojo    : out std_logic
    );
end Semaforo_FSM;

architecture Behavioral of Semaforo_FSM is

    -- Estados
    type state_type is (S_VERDE, S_AMARILLO, S_ROJO);
    signal state, next_state : state_type;

    -- Señales del temporizador
    signal timer_reload : std_logic_vector(3 downto 0);
    signal timer_enable : std_logic;
    signal timer_clear  : std_logic;
    signal timer_Z      : std_logic;
    signal timer_T      : std_logic;

begin

    -------------------------------------------------------------------
    -- Instanciación del temporizador EXACTAMENTE como lo enviaste
    -------------------------------------------------------------------
    TEMP0 : entity work.temporizador
        generic map ( N => 4 )
        port map (
            clk    => clk,
            clear  => timer_clear,
            reload => timer_reload,
            enable => timer_enable,
            Z      => timer_Z,
            T      => timer_T
        );

    -------------------------------------------------------------------
    -- Parte secuencial de la FSM
    -------------------------------------------------------------------
    process(clk, reset)
    begin
        if reset = '1' then
            state <= S_VERDE;
        elsif rising_edge(clk) then
            state <= next_state;
        end if;
    end process;

    -------------------------------------------------------------------
    -- Parte combinacional de la FSM
    -------------------------------------------------------------------
    process(state, timer_T)
    begin
        -- Valores por defecto
        verde        <= '0';
        amarillo     <= '0';
        rojo         <= '0';
        timer_enable <= '1';
        timer_clear  <= '0';
        timer_reload <= "0000";      -- valor por defecto
        next_state   <= state;

        case state is

            -------------------------------------------------------
            when S_VERDE =>
                verde <= '1';
                timer_reload <= "0101";   -- 5 ciclos
                if timer_T = '1' then
                    timer_clear <= '1';
                    next_state <= S_AMARILLO;
                end if;

            -------------------------------------------------------
            when S_AMARILLO =>
                amarillo <= '1';
                timer_reload <= "0010";   -- 2 ciclos
                if timer_T = '1' then
                    timer_clear <= '1';
                    next_state <= S_ROJO;
                end if;

            -------------------------------------------------------
            when S_ROJO =>
                rojo <= '1';
                timer_reload <= "0101";   -- 5 ciclos
                if timer_T = '1' then
                    timer_clear <= '1';
                    next_state <= S_VERDE;
                end if;
        end case;
    end process;

end Behavioral;
