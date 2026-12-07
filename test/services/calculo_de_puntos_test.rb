require "test_helper"

class CalculoDePuntosTest < ActiveSupport::TestCase
  def puntos(segundos:, pistas: 0, racha: 1, tipo: 100, multiplicador: 2, referencia: 180)
    CalculoDePuntos.call(puntos_tipo: tipo, multiplicador: multiplicador, segundos: segundos,
                         tiempo_referencia: referencia, pistas: pistas, racha: racha)
  end

  test "el ejemplo del enunciado da 144" do
    # Medio, 240 segundos, 1 pista, 4 días de racha: 200 × 0,75 × 0,8 × 1,2
    assert_equal 144, puntos(segundos: 240, pistas: 1, racha: 4)
  end

  test "dentro del tiempo de referencia no pierde puntos" do
    assert_equal 240, puntos(segundos: 120, racha: 4)
  end

  test "el factor de tiempo nunca baja de 0,25 y la racha no pasa de 1,5" do
    assert_equal 75, puntos(segundos: 100_000, racha: 20)
  end

  test "un críptico resuelto da como mínimo 10 puntos" do
    assert_equal 10, puntos(segundos: 100_000, pistas: 4, tipo: 10, multiplicador: 1)
  end
end
