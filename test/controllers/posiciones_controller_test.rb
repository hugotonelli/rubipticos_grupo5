require "test_helper"

class PosicionesControllerTest < ActionDispatch::IntegrationTest
  test "es pública: se ve sin haber elegido un nombre" do
    get posiciones_path

    assert_response :success
    assert_select "td", /Pedrito/
    assert_select ".nav-link.active", "Histórico"
  end

  test "muestra las tres pestañas y el filtro de dificultad" do
    get posiciones_path(pestana: "semana")

    assert_select ".nav-link", "Esta semana"
    assert_select ".nav-link", "Mejores rachas"
    assert_select "select[name=dificultad]"
  end

  test "en mejores rachas no hay filtro de dificultad" do
    get posiciones_path(pestana: "rachas")

    assert_select ".nav-link.active", "Mejores rachas"
    assert_select "select[name=dificultad]", count: 0
  end

  test "resalta al jugador actual" do
    jugar_como jugadores(:pedrito)
    get posiciones_path

    assert_select "tr.table-warning td", /Pedrito/
  end

  test "si el jugador actual no está entre los 20 primeros, aparece al pie con su posición" do
    20.times do |numero|
      jugador = Jugador.create!(nombre: "Jugador#{numero + 1}")
      Partida.create!(jugador: jugador, criptico: cripticos(:mora), estado: :resuelta, puntos: 500,
                      iniciada_at: 2.minutes.ago, finalizada_at: 1.minute.ago)
    end
    jugar_como jugadores(:pedrito)

    get posiciones_path

    assert_select "tbody tr", 20
    assert_select "tfoot tr.table-warning td", "21"
  end

  test "una dificultad con formato raro en la URL no rompe la página" do
    get posiciones_path, params: { dificultad: { a: "b" }, pestana: { c: "d" } }

    assert_response :success
  end
end
