# Jugadores: listado con puntos y racha, y bloquear nombres ofensivos. Solo administradores.
module Admin
  class JugadoresController < BaseController
    FILTROS = %i[visibilidad].freeze

    before_action :set_jugador, only: :update

    def index
      @filtros = params.permit(*FILTROS).to_h.symbolize_keys
      @jugadores = Jugador.filtrar(**@filtros).ordenados
      # Los puntos de todos en una sola consulta, en lugar de una por jugador.
      @puntos = Partida.resuelta.group(:jugador_id).sum(:puntos)
    end

    def update
      bloqueado = params.expect(jugador: [ :bloqueado ])[:bloqueado] == "true"

      if @jugador.cambiar_bloqueado(bloqueado)
        redirect_back_or_to admin_jugadores_path,
                            notice: "El jugador #{@jugador.nombre} quedó #{bloqueado ? "bloqueado" : "activo"}.",
                            status: :see_other
      else
        redirect_back_or_to admin_jugadores_path,
                            alert: "No se pudo cambiar: #{@jugador.errors.full_messages.to_sentence}",
                            status: :see_other
      end
    end

    private

    def set_jugador
      @jugador = Jugador.find(params.expect(:id))
    end
  end
end
