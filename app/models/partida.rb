# El tiempo oficial sale de iniciada_at y finalizada_at, que pone el servidor.
class Partida < ApplicationRecord
  MAXIMO_INTENTOS = 5
  MAXIMO_PISTAS = 4

  PISTAS = {
    tipo: "Tipo",
    definiciones: "Definición",
    indicadores_y_material: "Indicador y material",
    ayuda: "Ayuda"
  }.freeze

  belongs_to :jugador
  belongs_to :criptico

  enum :estado, { en_curso: 0, resuelta: 1, rendida: 2 }, validate: true

  validates :iniciada_at, presence: true
  validates :finalizada_at, presence: true, unless: :en_curso?
  validates :criptico_id, uniqueness: { scope: :jugador_id, message: "ya fue jugado por este jugador" }
  # Una sola partida en curso: si cierra la pestaña, al volver retoma esa.
  validates :jugador_id, uniqueness: { conditions: -> { en_curso }, message: "ya tiene una partida en curso" },
                         if: :en_curso?
  validates :intentos, numericality: { only_integer: true, in: 0..MAXIMO_INTENTOS }
  validates :pistas_usadas, numericality: { only_integer: true, in: 0..MAXIMO_PISTAS }
  validates :puntos, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :finalizadas, -> { where.not(estado: :en_curso) }

  SIN_ESTADISTICAS = { jugadas: 0, porcentaje_resuelto: nil, tiempo_promedio: nil }.freeze

  # Para el listado de crípticos del backend. El porcentaje resuelto es sobre las terminadas.
  def self.estadisticas_por_criptico(criptico_ids)
    partidas = where(criptico_id: criptico_ids).group(:criptico_id)
    jugadas = partidas.count
    resueltas = partidas.resuelta.count
    terminadas = partidas.finalizadas.count
    # julianday (SQLite) da la diferencia en días; × 86400 pasa a segundos.
    promedios = partidas.resuelta.average(Arel.sql("(julianday(finalizada_at) - julianday(iniciada_at)) * 86400"))

    jugadas.to_h do |criptico_id, cantidad|
      total_terminadas = terminadas.fetch(criptico_id, 0)
      [ criptico_id, {
        jugadas: cantidad,
        porcentaje_resuelto: total_terminadas.positive? ? (resueltas.fetch(criptico_id, 0) * 100.0 / total_terminadas).round : nil,
        tiempo_promedio: promedios[criptico_id]&.round
      } ]
    end
  end

  def segundos
    return if finalizada_at.nil?

    (finalizada_at - iniciada_at).round
  end

  # Termina la partida sin puntos. No cuenta para la racha: solo resolver la mantiene.
  # with_lock: si llegan dos pedidos a la vez (dos pestañas), se procesan de a uno.
  def rendirse!
    with_lock do
      next false unless en_curso?

      update!(estado: :rendida, puntos: 0, finalizada_at: Time.current)
    end
  end

  def terminada?
    !en_curso?
  end

  def quedan_intentos?
    intentos < MAXIMO_INTENTOS
  end

  # Las pistas vacías (por ejemplo, indicador y material en una doble definición) se saltean
  # y no restan puntos, como respondió la cátedra.
  def pistas_disponibles
    [
      :tipo,
      (:definiciones if criptico.definiciones.any?),
      (:indicadores_y_material if criptico.indicadores.any? || criptico.materiales.any?),
      (:ayuda if criptico.ayuda.present?)
    ].compact
  end

  def pista_mostrada?(pista)
    pistas_disponibles.first(pistas_usadas).include?(pista)
  end

  def siguiente_pista
    pistas_disponibles[pistas_usadas]
  end

  def quedan_pistas?
    siguiente_pista.present?
  end

  def pedir_pista!
    with_lock do
      next false unless en_curso? && quedan_pistas?

      increment!(:pistas_usadas)
    end
  end
end
