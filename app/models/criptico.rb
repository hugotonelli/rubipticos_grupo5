class Criptico < ApplicationRecord
  # No cuentan para iniciales o finales: en cr-021, «álbum, casa y amor» da MAR.
  PALABRAS_DE_UNION = %w[Y E O U NI].freeze

  FORMATO_ENUMERACION = /\A\(\d+(,\d+)*\)\z/


  belongs_to :tipo
  belongs_to :dificultad
  # No se borran crípticos jugados: se desactivan.
  has_many :partidas, dependent: :restrict_with_error

  scope :activos, -> { where(activo: true) }
  scope :inactivos, -> { where(activo: false) }
  scope :ordenados, -> { order(:id_fuente) }
  # Los que un jugador puede jugar en una dificultad: activos y que todavía no jugó.
  scope :disponibles_para, lambda { |jugador, dificultad|
    activos.where(dificultad: dificultad).where.not(id: jugador.partidas.select(:criptico_id))
  }

  # Host de la fuente desde la que se sincronizó.
  validates :origen, presence: true

  # Filtros del listado del backend. Los vacíos se ignoran.
  def self.filtrar(dificultad: nil, tipo: nil, estado: nil, origen: nil)
    cripticos = all
    cripticos = cripticos.joins(:dificultad).where(dificultades: { nombre: dificultad }) if dificultad.present?
    cripticos = cripticos.joins(:tipo).where(tipos: { nombre: tipo }) if tipo.present?
    cripticos = cripticos.activos if estado == "activos"
    cripticos = cripticos.inactivos if estado == "inactivos"
    cripticos = cripticos.where(origen: origen) if origen.present?
    cripticos
  end

  # Si lo cambia un admin, la sincronización ya no lo reactiva sola.
  def cambiar_activo(activo)
    update(activo: activo, desactivado_por_sincronizacion: false)
  end

  def estadisticas
    Partida.estadisticas_por_criptico([ id ]).fetch(id, Partida::SIN_ESTADISTICAS)
  end

  # Tipo y dificultad ya los exige belongs_to.
  validates :enunciado, :respuesta, presence: true
  validates :id_fuente, presence: true, uniqueness: true

  # La enumeración coincide con el largo de la respuesta, sin contar tildes ni espacios.
  validates :enumeracion, presence: true,
                          format: { with: FORMATO_ENUMERACION, message: "debe tener la forma (6) o (3,4)" }
  validate :coincide_enumeracion_y_largo_respuesta,
           if: -> { enumeracion.to_s.match?(FORMATO_ENUMERACION) && respuesta.present? }

  # Cada definición, indicador y material aparece textualmente en el enunciado.
  validate :fragmentos_aparecen_en_el_enunciado, if: -> { enunciado.present? }

  validate :doble_definicion_tiene_dos_definiciones, if: -> { tipo_es?("doble_definicion") }

  validate :respuesta_oculta_en_el_material, if: -> { tipo_es?("oculta") && respuesta.present? }
  validate :material_es_anagrama_de_la_respuesta, if: -> { tipo_es?("anagrama") && respuesta.present? }
  validate :iniciales_o_finales_forman_la_respuesta, if: -> { tipo_es?("iniciales", "finales") && respuesta.present? }

  # "(3,4)" son 7 letras.
  def largo_enumeracion
    enumeracion.to_s.scan(/\d+/).sum(&:to_i)
  end

  private

  def tipo_es?(*nombres)
    nombres.include?(tipo&.nombre)
  end

  def respuesta_normalizada
    NormalizadorDeTexto.call(respuesta)
  end

  def material_normalizado
    NormalizadorDeTexto.call(materiales.join)
  end

  def coincide_enumeracion_y_largo_respuesta
    if largo_enumeracion != respuesta_normalizada.length
      errors.add(:enumeracion, "debe coincidir con el largo de la respuesta")
    end
  end

  def fragmentos_aparecen_en_el_enunciado
    { definiciones: definiciones, indicadores: indicadores, materiales: materiales }.each do |campo, fragmentos|
      Array(fragmentos).each do |fragmento|
        if fragmento.to_s.strip.empty?
          errors.add(campo, "no pueden tener fragmentos vacíos")
        elsif !enunciado.include?(fragmento.to_s)
          errors.add(campo, "«#{fragmento}» no aparece textualmente en el enunciado")
        end
      end
    end
  end

  def doble_definicion_tiene_dos_definiciones
    if Array(definiciones).size != 2
      errors.add(:definiciones, "de una doble definición tienen que ser 2")
    end
    errors.add(:indicadores, "tienen que estar vacíos en una doble definición") if Array(indicadores).any?
    errors.add(:materiales, "tiene que estar vacío en una doble definición") if Array(materiales).any?
  end

  def respuesta_oculta_en_el_material
    fragmentos = Array(materiales).map { |fragmento| NormalizadorDeTexto.call(fragmento.to_s) }
    unless fragmentos.any? { |fragmento| fragmento.include?(respuesta_normalizada) }
      errors.add(:respuesta, "no está oculta en el material")
    end
  end

  def material_es_anagrama_de_la_respuesta
    if material_normalizado.chars.sort != respuesta_normalizada.chars.sort
      errors.add(:materiales, "no tiene exactamente las mismas letras que la respuesta")
    end
  end

  # Se acepta contando todas las palabras o salteando las de unión.
  def iniciales_o_finales_forman_la_respuesta
    palabras = palabras_del_material
    sin_union = palabras - PALABRAS_DE_UNION

    unless [ letras_de(palabras), letras_de(sin_union) ].include?(respuesta_normalizada)
      errors.add(:respuesta, "no se forma con las #{tipo_es?("iniciales") ? "primeras" : "últimas"} letras del material")
    end
  end

  # Primera o última letra de cada palabra, según el tipo.
  def letras_de(palabras)
    palabras.map { |palabra| tipo_es?("iniciales") ? palabra[0] : palabra[-1] }.join
  end

  def palabras_del_material
    Array(materiales).flat_map { |fragmento| fragmento.to_s.split }
                     .map { |palabra| NormalizadorDeTexto.call(palabra) }
                     .reject(&:empty?)
  end
end
