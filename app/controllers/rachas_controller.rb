# Mi racha: la racha, los puntos y el historial de partidas del jugador actual.
class RachasController < ApplicationController
  allow_unauthenticated_access
  before_action :requerir_jugador

  def show
    @jugador = jugador_actual
    @partidas = @jugador.partidas.finalizadas.includes(criptico: :dificultad).order(finalizada_at: :desc)
  end
end
