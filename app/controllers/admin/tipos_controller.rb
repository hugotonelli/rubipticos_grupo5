# Puntos de cada tipo de críptico. También lo usa el editor de puntajes.
module Admin
  class TiposController < BaseController
    permitir_editor_de_puntajes

    before_action :set_tipo

    def edit
    end

    def update
      if @tipo.update(params.expect(tipo: [ :puntos ]))
        redirect_to admin_puntajes_path, notice: "#{@tipo} ahora vale #{@tipo.puntos} puntos.", status: :see_other
      else
        render :edit, status: :unprocessable_content
      end
    end

    private

    def set_tipo
      @tipo = Tipo.find(params.expect(:id))
    end
  end
end
