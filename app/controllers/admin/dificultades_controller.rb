# Multiplicador de cada dificultad. También lo usa el editor de puntajes.
module Admin
  class DificultadesController < BaseController
    permitir_editor_de_puntajes

    before_action :set_dificultad

    def edit
    end

    def update
      if @dificultad.update(params.expect(dificultad: [ :multiplicador ]))
        redirect_to admin_puntajes_path, notice: "Se guardó el multiplicador de #{@dificultad}.", status: :see_other
      else
        render :edit, status: :unprocessable_content
      end
    end

    private

    def set_dificultad
      @dificultad = Dificultad.find(params.expect(:id))
    end
  end
end
