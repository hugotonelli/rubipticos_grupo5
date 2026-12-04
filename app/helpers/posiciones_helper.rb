module PosicionesHelper
  PESTANAS = {
    "semana" => "Esta semana",
    "historico" => "Histórico",
    "rachas" => "Mejores rachas"
  }.freeze

  COLORES_DE_INSIGNIA = {
    "Bronce" => "text-bg-warning bg-opacity-50",
    "Plata" => "text-bg-secondary",
    "Oro" => "text-bg-warning"
  }.freeze

  def insignia_de_racha(fila)
    return if fila.insignia.nil?

    tag.span(fila.insignia, class: "badge #{COLORES_DE_INSIGNIA[fila.insignia]}",
                            title: "Mejor racha: #{dias(fila.jugador.mejor_racha)}")
  end
end
