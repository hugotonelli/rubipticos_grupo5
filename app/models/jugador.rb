# Lo identifica el token, no el nombre: puede cambiarlo sin perder historial, racha ni puntos.
class Jugador < ApplicationRecord
  has_secure_token :token
  has_many :partidas, dependent: :restrict_with_error

  # Espacios invisibles (no separable, ancho cero) que strip no saca.
  INVISIBLES = "\u00A0\u200B\u200C\u200D\u2060\uFEFF".freeze

  normalizes :nombre, with: ->(nombre) { nombre.gsub(/\A[[:space:]#{INVISIBLES}]+|[[:space:]#{INVISIBLES}]+\z/, "") }

  # El lower() de SQLite no entiende la Ñ ni las tildes: la clave en minúsculas se arma en Ruby.
  before_validation { self.nombre_clave = nombre.to_s.downcase }

  validates :nombre, presence: true, length: { in: 3..20 }
  validates :nombre, format: { without: /[#{INVISIBLES}]/, message: "no puede tener caracteres invisibles" }
  validate :nombre_disponible

  # Los bloqueados no aparecen en la tabla de posiciones.
  scope :visibles, -> { where(bloqueado: false) }
  scope :bloqueados, -> { where(bloqueado: true) }

  scope :ordenados, -> { order(:nombre) }

  def self.filtrar(visibilidad: nil)
    jugadores = all
    jugadores = jugadores.visibles if visibilidad == "activos"
    jugadores = jugadores.bloqueados if visibilidad == "bloqueados"
    jugadores
  end

  def self.nombre_tomado?(nombre)
    exists?(nombre_clave: nombre.to_s.strip.downcase)
  end

  # Si dos personas eligen el mismo nombre a la vez, la base rechaza una: se informa como error.
  def guardar
    save
  rescue ActiveRecord::RecordNotUnique
    errors.add(:nombre, :taken)
    false
  end

  # La partida que dejó abierta (si cerró la pestaña, al volver la retoma).
  def partida_en_curso
    partidas.en_curso.first
  end

  # Racha para mostrar: si no jugó ni hoy ni ayer, se cortó y vale 0.
  def racha_vigente(hoy = Date.current)
    return 0 if ultimo_dia_jugado.nil? || ultimo_dia_jugado < hoy - 1

    racha_actual
  end

  # Cuenta el día de hoy en la racha. Se llama al resolver un críptico (rendirse no cuenta).
  def registrar_dia_jugado(hoy = Date.current)
    return if ultimo_dia_jugado == hoy

    if ultimo_dia_jugado == hoy - 1
      self.racha_actual += 1
    else
      self.racha_actual = 1
    end
    self.mejor_racha = racha_actual if racha_actual > mejor_racha
    self.ultimo_dia_jugado = hoy
    save!
  end

  def puntos_totales
    partidas.resuelta.sum(:puntos)
  end

  def cripticos_resueltos
    partidas.resuelta.count
  end

  def cambiar_bloqueado(bloqueado)
    update(bloqueado: bloqueado)
  end

  private

  def nombre_disponible
    otros = Jugador.where(nombre_clave: nombre_clave)
    otros = otros.where.not(id: id) if persisted?
    errors.add(:nombre, :taken) if nombre_clave.present? && otros.exists?
  end
end
