require "test_helper"

class RachasControllerTest < ActionDispatch::IntegrationTest
  test "muestra la racha, la mejor racha, los puntos y el historial" do
    jugar_como jugadores(:pedrito)
    get racha_path

    assert_response :success
    assert_select "div", "4 días"     # racha actual
    assert_select "div", "6 días"     # mejor racha
    assert_select "td a", cripticos(:mora).enunciado
    assert_select ".badge", "Resuelta"
  end

  test "un jugador nuevo ve su racha en 0 y una invitación a jugar" do
    jugar_como Jugador.create!(nombre: "Nuevo")
    get racha_path

    assert_select "div", "0 días"
    assert_select "a", "¡A jugar!"
  end

  test "sin jugador, primero pide elegir un nombre" do
    get racha_path
    assert_redirected_to new_jugador_path
  end
end
