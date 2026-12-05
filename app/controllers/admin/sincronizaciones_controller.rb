# Solo administradores: el editor de puntajes no puede sincronizar.
module Admin
  class SincronizacionesController < BaseController
    def index
      @configuracion = Configuracion.actual
      @sincronizaciones = Sincronizacion.includes(:user).recientes.limit(20)
    end

    def create
      sincronizacion = SincronizadorDeCripticos.call(usuario: Current.user)

      if sincronizacion.fallida?
        redirect_to admin_sincronizacion_path(sincronizacion), alert: "La sincronización falló: #{sincronizacion.mensaje}", status: :see_other
      else
        redirect_to admin_sincronizacion_path(sincronizacion), notice: "Sincronización terminada: #{sincronizacion.resumen}.", status: :see_other
      end
    end

    def show
      @sincronizacion = Sincronizacion.find(params.expect(:id))
    end
  end
end
