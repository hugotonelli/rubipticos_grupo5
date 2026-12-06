require "test_helper"

class PartidaTest < ActiveSupport::TestCase
  test "un jugador no puede jugar dos veces el mismo críptico" do
    repetida = Partida.new(jugador: jugadores(:pedrito), criptico: cripticos(:mora), iniciada_at: Time.current)
    assert_not repetida.valid?
    assert repetida.errors[:criptico_id].any?
  end

  test "como máximo 5 intentos y 4 pistas" do
    partida = partidas(:pedrito_mora)
    partida.intentos = 6
    assert_not partida.valid?
    partida.intentos = 5
    partida.pistas_usadas = 5
    assert_not partida.valid?
  end

  test "una partida terminada tiene fecha de fin" do
    partida = partidas(:pedrito_mora)
    partida.finalizada_at = nil
    assert_not partida.valid?
  end

  test "el tiempo lo calculan los timestamps del servidor" do
    inicio = Time.current
    partida = Partida.new(iniciada_at: inicio, finalizada_at: inicio + 240)
    assert_equal 240, partida.segundos
  end

  test "la base rechaza más de 5 intentos aunque se saltee la validación" do
    assert_raises(ActiveRecord::CheckViolation) do
      partidas(:pedrito_mora).update_column(:intentos, 9)
    end
  end

  test "estadísticas por críptico: jugadas, porcentaje resuelto y tiempo promedio" do
    inicio = 1.hour.ago
    rendida = Jugador.create!(nombre: "Rendido")
    en_curso = Jugador.create!(nombre: "Pensando")
    Partida.create!(jugador: rendida, criptico: cripticos(:mora), estado: :rendida,
                    iniciada_at: inicio, finalizada_at: inicio + 30)
    Partida.create!(jugador: en_curso, criptico: cripticos(:mora), iniciada_at: inicio)

    estadisticas = Partida.estadisticas_por_criptico([ cripticos(:mora).id ])[cripticos(:mora).id]

    assert_equal 3, estadisticas[:jugadas]
    assert_equal 50, estadisticas[:porcentaje_resuelto] # 1 resuelta de 2 terminadas
    assert_equal 60, estadisticas[:tiempo_promedio]     # la resuelta del fixture tardó 1 minuto
  end

  test "rendirse termina la partida con 0 puntos y no cuenta para la racha" do
    jugador = Jugador.create!(nombre: "Rendido")
    partida = Partida.create!(jugador: jugador, criptico: cripticos(:camisa), iniciada_at: 1.minute.ago)

    partida.rendirse!

    assert partida.reload.rendida?
    assert_equal 0, partida.puntos
    assert_not_nil partida.finalizada_at
    assert_equal 0, jugador.reload.racha_actual
  end

  test "un críptico sin partidas no tiene estadísticas" do
    assert_equal Partida::SIN_ESTADISTICAS, cripticos(:camisa).estadisticas
  end

  test "las pistas vacías se saltean y no se cobran" do
    doble = Criptico.create!(id_fuente: "prueba-dd", enunciado: "Felino o herramienta para cambiar la rueda",
                             enumeracion: "(4)", respuesta: "GATO", definiciones: [ "Felino", "herramienta para cambiar la rueda" ],
                             indicadores: [], materiales: [], ayuda: "Pensá en el auto.", origen: "ecorrons.github.io",
                             tipo: tipos(:doble_definicion), dificultad: dificultades(:avanzado))
    partida = Partida.create!(jugador: jugadores(:pedrito), criptico: doble, iniciada_at: Time.current)

    assert_equal %i[tipo definiciones ayuda], partida.pistas_disponibles
    2.times { partida.pedir_pista! }
    assert_equal :ayuda, partida.siguiente_pista

    partida.pedir_pista!
    assert_equal 3, partida.pistas_usadas
    assert partida.pista_mostrada?(:ayuda)
    assert_not partida.pedir_pista!, "no quedan más pistas"
  end

  test "dos pedidos de pista a la vez no cobran una pista de más" do
    partida = Partida.create!(jugador: jugadores(:pedrito), criptico: cripticos(:camisa), iniciada_at: Time.current, pistas_usadas: 3)
    pestana_a = Partida.find(partida.id)
    pestana_b = Partida.find(partida.id)

    assert pestana_a.pedir_pista!
    assert_not pestana_b.pedir_pista!, "la segunda pestaña ve que ya no quedan"
    assert_equal 4, partida.reload.pistas_usadas
  end

  test "si se rindió en otra pestaña, un acierto tardío no la resuelve" do
    partida = Partida.create!(jugador: jugadores(:pedrito), criptico: cripticos(:camisa), iniciada_at: Time.current)
    pestana_b = Partida.find(partida.id)

    partida.rendirse!

    assert_not RealizarIntento.call(partida: pestana_b, respuesta: "CAMISA", hora: Time.current)
    assert partida.reload.rendida?
  end
end
