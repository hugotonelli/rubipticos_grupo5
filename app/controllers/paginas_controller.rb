# Páginas estáticas del sitio público.
class PaginasController < ApplicationController
  allow_unauthenticated_access

  def como_se_juega
    @tipos = Tipo.order(:id)
    @dificultades = Dificultad.order(:multiplicador)
  end
end
