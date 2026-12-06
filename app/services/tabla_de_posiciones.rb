# Arma la tabla de posiciones: una FilaDePosicion por jugador, ordenadas y numeradas.
# Los jugadores bloqueados no aparecen, y si se reinició la tabla solo cuentan las partidas posteriores.
class TablaDePosiciones
  PESTANAS = %w[semana historico rachas].freeze
  PRIMEROS = 20

  def self.call(pestana:, dificultad: nil)
    new(pestana: pestana, dificultad: dificultad).call
  end

  def initialize(pestana:, dificultad:)
    @pestana = PESTANAS.include?(pestana) ? pestana : "historico"
    @dificultad = Dificultad.find_by(nombre: dificultad) unless @pestana == "rachas"
    @reiniciada_at = Configuracion.actual.tabla_reiniciada_at
  end

  def call
    jugadores = Jugador.visibles.includes(partidas: :criptico)
    filas = jugadores.map { |jugador| FilaDePosicion.new(jugador, partidas_que_cuentan(jugador)) }

    filas = @pestana == "rachas" ? ordenar_por_racha(filas) : ordenar_por_puntos(filas)
    filas.each_with_index { |fila, indice| fila.posicion = indice + 1 }
    filas
  end

  private

  def partidas_que_cuentan(jugador)
    partidas = jugador.partidas.select { |partida| partida.resuelta? || partida.rendida? }
    partidas = partidas.select { |partida| partida.finalizada_at >= @reiniciada_at } if @reiniciada_at
    partidas = partidas.select { |partida| partida.finalizada_at >= inicio_de_semana } if @pestana == "semana"
    partidas = partidas.select { |partida| partida.criptico.dificultad_id == @dificultad.id } if @dificultad
    partidas
  end

  # La semana empieza el lunes.
  def inicio_de_semana
    Date.current.beginning_of_week.beginning_of_day
  end

  # Solo los que tienen partidas terminadas. Primero más puntos; si empatan, menor tiempo promedio
  # (el que no resolvió ninguno va al final del empate).
  def ordenar_por_puntos(filas)
    filas = filas.select { |fila| fila.terminadas.positive? }
    filas.sort_by { |fila| [ -fila.puntos, fila.tiempo_promedio || Float::INFINITY ] }
  end

  # Solo los que tienen una racha activa. Si empatan, la mejor racha histórica.
  def ordenar_por_racha(filas)
    filas = filas.select { |fila| fila.racha.positive? }
    filas.sort_by { |fila| [ -fila.racha, -fila.jugador.mejor_racha ] }
  end
end
