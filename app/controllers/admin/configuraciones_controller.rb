# Configuración general (URL de la fuente y bienvenida). Solo administradores.
module Admin
  class ConfiguracionesController < BaseController
    def edit
      @configuracion = Configuracion.actual
    end

    def update
      @configuracion = Configuracion.actual

      if @configuracion.update(params.expect(configuracion: [ :url_fuente, :texto_bienvenida ]))
        redirect_to edit_admin_configuracion_path, notice: "La configuración se guardó.", status: :see_other
      else
        render :edit, status: :unprocessable_content
      end
    end
  end
end
