require "test_helper"

class RealizarIntentoTest < ActiveSupport::TestCase
  setup do
    @jugador = Jugador.create!(nombre: "Juana")
    @inicio = Time.current
    @partida = Partida.create!(jugador: @jugador, criptico: cripticos(:camisa), iniciada_at: @inicio)
  end

  test "una respuesta incorrecta suma un intento y la partida sigue" do
    assert_not RealizarIntento.call(partida: @partida, respuesta: "remera", hora: @inicio + 30)

    assert_equal 1, @partida.reload.intentos
    assert @partida.en_curso?
    assert_equal 0, @jugador.reload.racha_actual
  end

  test "la respuesta correcta resuelve la partida y empieza la racha" do
    assert RealizarIntento.call(partida: @partida, respuesta: "camisa", hora: @inicio + 30)

    @partida.reload
    assert @partida.resuelta?
    assert_equal 30, @partida.segundos
    assert_equal 1, @jugador.reload.racha_actual
  end

  test "el puntaje usa la racha contando el día de hoy" do
    # Medio (100 × 2), dentro del tiempo, sin pistas y con 1 día de racha: 200 × 1,05 = 210.
    RealizarIntento.call(partida: @partida, respuesta: "CAMISA", hora: @inicio + 30)

    assert_equal 210, @partida.reload.puntos
  end
end
