# Dificultad de un críptico. Su multiplicador y su tiempo de referencia se usan en el puntaje.
class Dificultad < ApplicationRecord
  # Nombre para mostrar de cada dificultad.
  NOMBRES = {
    "facil" => "Fácil",
    "medio" => "Medio",
    "avanzado" => "Avanzado"
  }.freeze

  has_many :cripticos, dependent: :restrict_with_error

  validates :nombre, presence: true, uniqueness: true, inclusion: { in: NOMBRES.keys }
  validates :multiplicador, numericality: { greater_than: 0, less_than_or_equal_to: 5 }
  validates :tiempo, numericality: { only_integer: true, greater_than: 0 }

  def to_s
    NOMBRES.fetch(nombre, nombre)
  end
end
