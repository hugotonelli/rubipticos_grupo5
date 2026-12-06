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
      @reiniciada_at = Configuracion.actual.tabla_reiniciada_at
    end

    def update
      if @jugador.update(params.expect(jugador: [ :bloqueado ]))
        redirect_back_or_to admin_jugadores_path,
                            notice: "El jugador #{@jugador.nombre} quedó #{@jugador.bloqueado? ? "bloqueado" : "activo"}.",
                            status: :see_other
      else
        redirect_back_or_to admin_jugadores_path,
                            alert: "No se pudo cambiar: #{@jugador.errors.full_messages.to_sentence}",
                            status: :see_other
      end
    end

    # Botón «Reiniciar tabla de posiciones».
    def reiniciar_tabla
      Configuracion.actual.reiniciar_tabla!
      redirect_to admin_jugadores_path, notice: "La tabla de posiciones empezó de nuevo.", status: :see_other
    end

    private

    def set_jugador
      @jugador = Jugador.find(params.expect(:id))
    end
  end
end
