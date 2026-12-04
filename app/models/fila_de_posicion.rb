# Una fila de la tabla de posiciones: un jugador y sus números, calculados con las partidas que
# cuentan (las de la pestaña y la dificultad elegidas). No es de Active Record: no tiene tabla.
class FilaDePosicion
  attr_reader :jugador, :terminadas, :puntos, :resueltos, :tiempo_promedio, :porcentaje_sin_pistas
  attr_accessor :posicion

  def initialize(jugador, partidas)
    @jugador = jugador
    @terminadas = partidas.size
    resueltas = partidas.select { |partida| partida.resuelta? }

    @puntos = resueltas.sum { |partida| partida.puntos }
    @resueltos = resueltas.size
    @tiempo_promedio = resueltas.empty? ? nil : resueltas.sum { |partida| partida.segundos } / resueltas.size

    # Resueltas sin pedir pistas, sobre todas las terminadas (resueltas y rendidas).
    sin_pistas = resueltas.count { |partida| partida.pistas_usadas.zero? }
    @porcentaje_sin_pistas = terminadas.zero? ? nil : sin_pistas * 100 / terminadas
  end

  def racha
    jugador.racha_vigente
  end

  # Insignia según la mejor racha del jugador. A los 10 días se llega al bonus máximo de racha.
  def insignia
    case jugador.mejor_racha
    when 0..2 then nil
    when 3..6 then "Bronce"
    when 7..9 then "Plata"
    else "Oro"
    end
  end
end
