module Admin
  class JugadoresController < BaseController
    FILTROS = %i[visibilidad].freeze

    def index
      @filtros = params.permit(*FILTROS).to_h.symbolize_keys
      @jugadores = Jugador.filtrar(**@filtros).ordenados
    end
  end
end
