require "test_helper"

class FilaDePosicionTest < ActiveSupport::TestCase
  test "la insignia depende de la mejor racha" do
    { 3 => "Bronce", 7 => "Plata", 10 => "Oro", 25 => "Oro" }.each do |mejor_racha, insignia|
      fila = FilaDePosicion.new(Jugador.new(mejor_racha: mejor_racha), [])
      assert_equal insignia, fila.insignia, "con mejor racha #{mejor_racha}"
    end
  end

  test "con una mejor racha de menos de 3 días no hay insignia" do
    assert_nil FilaDePosicion.new(Jugador.new(mejor_racha: 2), []).insignia
  end

  test "sin partidas no hay tiempo promedio ni porcentaje" do
    fila = FilaDePosicion.new(jugadores(:pedrito), [])

    assert_equal 0, fila.puntos
    assert_nil fila.tiempo_promedio
    assert_nil fila.porcentaje_sin_pistas
  end
end
