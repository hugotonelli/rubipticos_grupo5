require "test_helper"

class TablaDePosicionesTest < ActiveSupport::TestCase
  # Pedrito (fixture): resolvió MORA (fácil) hoy, con 100 puntos en 60 segundos y racha de 4.

  def terminar(jugador, criptico, puntos:, segundos: 60, pistas: 0, estado: :resuelta, fin: Time.current)
    Partida.create!(jugador: jugador, criptico: criptico, estado: estado, puntos: puntos, pistas_usadas: pistas,
                    iniciada_at: fin - segundos, finalizada_at: fin)
  end

  def nombres(filas)
    filas.map { |fila| fila.jugador.nombre }
  end

  test "ordena por puntos y numera las posiciones" do
    terminar(Jugador.create!(nombre: "Ana"), cripticos(:camisa), puntos: 300)

    filas = TablaDePosiciones.call(pestana: "historico")

    assert_equal [ "Ana", "Pedrito" ], nombres(filas)
    assert_equal [ 1, 2 ], filas.map(&:posicion)
  end

  test "si empatan en puntos, gana el de menor tiempo promedio" do
    terminar(Jugador.create!(nombre: "Rapida"), cripticos(:camisa), puntos: 100, segundos: 30)

    assert_equal [ "Rapida", "Pedrito" ], nombres(TablaDePosiciones.call(pestana: "historico"))
  end

  test "los jugadores bloqueados no aparecen" do
    terminar(jugadores(:bloqueado), cripticos(:camisa), puntos: 999)

    assert_not_includes nombres(TablaDePosiciones.call(pestana: "historico")), "Ofensivo"
  end

  test "esta semana no cuenta las partidas de semanas anteriores" do
    vieja = Jugador.create!(nombre: "Vieja")
    terminar(vieja, cripticos(:camisa), puntos: 500, fin: 10.days.ago)

    assert_not_includes nombres(TablaDePosiciones.call(pestana: "semana")), "Vieja"
    assert_includes nombres(TablaDePosiciones.call(pestana: "historico")), "Vieja"
  end

  test "el filtro de dificultad solo cuenta las partidas de esa dificultad" do
    terminar(Jugador.create!(nombre: "Ana"), cripticos(:camisa), puntos: 200)

    assert_equal [ "Ana" ], nombres(TablaDePosiciones.call(pestana: "historico", dificultad: "medio"))
  end

  test "porcentaje resuelto sin pistas, sobre las partidas terminadas" do
    ana = Jugador.create!(nombre: "Ana")
    terminar(ana, cripticos(:mora), puntos: 100)
    terminar(ana, cripticos(:camisa), puntos: 0, estado: :rendida)

    fila = TablaDePosiciones.call(pestana: "historico").find { |f| f.jugador == ana }
    assert_equal 50, fila.porcentaje_sin_pistas
    assert_equal 1, fila.resueltos
  end

  test "mejores rachas ordena por racha actual y deja afuera a quien no tiene racha" do
    Jugador.create!(nombre: "Constante", racha_actual: 7, mejor_racha: 7, ultimo_dia_jugado: Date.current)
    Jugador.create!(nombre: "Cortada", racha_actual: 9, mejor_racha: 9, ultimo_dia_jugado: 5.days.ago)

    assert_equal [ "Constante", "Pedrito" ], nombres(TablaDePosiciones.call(pestana: "rachas"))
  end

  test "después de reiniciar la tabla solo cuentan las partidas posteriores" do
    assert TablaDePosiciones.call(pestana: "historico").any? { |fila| fila.jugador == jugadores(:pedrito) }

    Configuracion.actual.reiniciar_tabla!

    assert_empty TablaDePosiciones.call(pestana: "historico")
    assert_equal 1, Partida.where(jugador: jugadores(:pedrito)).count, "no se borra ninguna partida"
  end
end
