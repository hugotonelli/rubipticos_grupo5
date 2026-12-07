# Tabla de posiciones. Es pública: se ve aunque no se haya elegido un nombre.
class PosicionesController < ApplicationController
  allow_unauthenticated_access

  def index
    @pestana = TablaDePosiciones::PESTANAS.include?(params[:pestana].to_s) ? params[:pestana].to_s : "historico"
    @dificultad = params[:dificultad].to_s.presence
    filas = TablaDePosiciones.call(pestana: @pestana, dificultad: @dificultad)

    @primeros = filas.first(TablaDePosiciones::PRIMEROS)
    # El jugador actual va al pie si no está entre los primeros.
    @mi_fila = filas.find { |fila| fila.jugador == jugador_actual } if jugador_actual
    @reiniciada_at = Configuracion.actual.tabla_reiniciada_at
  end
end
