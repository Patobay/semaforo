library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_semaforo is
end entity;

architecture test of tb_semaforo is

    -- Señales para el DUT (Device Under Test)
    signal clk_tb      : std_logic := '0';
    signal reset_tb    : std_logic := '0';
    signal verde_tb    : std_logic;
    signal amarillo_tb : std_logic;
    signal rojo_tb     : std_logic;

    -- Tiempo del clock
    constant CLK_PERIOD : time := 10 ns;

begin

    --------------------------------------------------------------------
    -- Generador de clock
    --------------------------------------------------------------------
    clk_process : process
    begin
        clk_tb <= '0';
        wait for CLK_PERIOD/2;
        clk_tb <= '1';
        wait for CLK_PERIOD/2;
    end process;


    --------------------------------------------------------------------
    -- Instanciación del semáforo
    --------------------------------------------------------------------
    DUT : entity work.Semaforo_FSM
        port map(
            clk      => clk_tb,
            reset    => reset_tb,
            verde    => verde_tb,
            amarillo => amarillo_tb,
            rojo     => rojo_tb
        );


    --------------------------------------------------------------------
    -- Estímulos de prueba
    --------------------------------------------------------------------
    stim_proc : process
    begin

        -- Reset inicial
        reset_tb <= '1';
        wait for 30 ns;
        reset_tb <= '0';

        -- Dejamos correr la simulación
        -- lo suficiente para varias transiciones:
        -- VERDE (5 ciclos) → AMARILLO (2 ciclos)
        -- → ROJO (5 ciclos) → VERDE...
        wait for 300 ns;

        -- Final
        wait;
    end process;

end architecture;
