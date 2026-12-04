# Tabla de posiciones. Es pública: se ve aunque no se haya elegido un nombre.
class PosicionesController < ApplicationController
  allow_unauthenticated_access

  def index
    @pestana = TablaDePosiciones::PESTANAS.include?(params[:pestana]) ? params[:pestana] : "historico"
    @dificultad = params[:dificultad]
    filas = TablaDePosiciones.call(pestana: @pestana, dificultad: @dificultad)

    @primeros = filas.first(TablaDePosiciones::PRIMEROS)
    # El jugador actual va al pie si no está entre los primeros.
    @mi_fila = filas.find { |fila| fila.jugador == jugador_actual } if jugador_actual
  end
end
