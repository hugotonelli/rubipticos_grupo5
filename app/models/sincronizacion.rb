# Registro de una sincronización del catálogo de crípticos (la hace SincronizadorDeCripticos).
class Sincronizacion < ApplicationRecord
  belongs_to :user

  enum :estado, { exitosa: 0, sin_cambios: 1, fallida: 2 }, validate: true

  validates :url, presence: true
  validates :version, presence: true, unless: :fallida?
  validates :mensaje, presence: true, if: :fallida?
  validates :creados, :actualizados, :desactivados, :rechazados,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :recientes, -> { order(created_at: :desc) }

  # La última sincronización que procesó el catálogo, para saber si hay cambios.
  def self.ultima_exitosa
    exitosa.order(:created_at, :id).last
  end

  # Si cambia la versión o la URL, hay que volver a sincronizar (lo sugirió la cátedra).
  def self.ya_sincronizada?(version:, url:)
    ultima = ultima_exitosa
    ultima.present? && ultima.version == version && ultima.url == url
  end

  def resumen
    if sin_cambios?
      "Sin cambios"
    elsif fallida?
      "Falló: #{mensaje}"
    else
      "#{creados} creados, #{actualizados} actualizados, #{desactivados} desactivados, #{rechazados} rechazados"
    end
  end
end
