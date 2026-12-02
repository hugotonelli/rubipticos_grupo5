# Puntos por tipo y multiplicadores por dificultad. También lo usa el editor de puntajes.
module Admin
  class PuntajesController < BaseController
    permitir_editor_de_puntajes

    def index
      @tipos = Tipo.order(:nombre)
      @dificultades = Dificultad.order(:id)
    end
  end
end
