# Flujo de partida del sitio público (escrito a mano, no es un ABM).
class PartidasController < ApplicationController
  allow_unauthenticated_access
  before_action :requerir_jugador
  before_action :set_partida_en_curso, only: %i[intentar pedir_pista rendirse]

  def new
    # Si dejó una partida abierta, la retoma.
    en_curso = jugador_actual.partida_en_curso
    return redirect_to partida_path(en_curso) if en_curso

    @dificultad = Dificultad.find_by(nombre: params[:dificultad].to_s)
    @dificultades = Dificultad.order(:multiplicador)
    @quedan_cripticos = @dificultad && Criptico.disponibles_para(jugador_actual, @dificultad).exists?
  end

  def create
    partida = IniciadorDePartida.call(jugador: jugador_actual, dificultad: params.expect(:dificultad))

    if partida.persisted?
      redirect_to partida_path(partida), status: :see_other
    else
      redirect_to new_partida_path, alert: partida.errors.full_messages.to_sentence, status: :see_other
    end
  end

  def show
    # Solo sus propias partidas: la de otro jugador (o un id que no existe) da 404.
    @partida = jugador_actual.partidas.includes(criptico: %i[tipo dificultad]).find(params.expect(:id))
    @criptico = @partida.criptico
  end

  def intentar
    # La hora se toma al llegar el intento: es la que cuenta para el tiempo oficial.
    hora_intento = Time.current
    if NormalizadorDeTexto.call(params[:respuesta]).empty?
      return redirect_to partida_path(@partida), alert: "Escribí una respuesta.", status: :see_other
    end

    acierto = RealizarIntento.call(partida: @partida, respuesta: params[:respuesta].to_s, hora: hora_intento)

    if acierto
      redirect_to partida_path(@partida), notice: "¡Acertaste! Sumaste #{@partida.puntos} puntos.", status: :see_other
    elsif @partida.terminada?
      redirect_to partida_path(@partida), alert: "Se terminaron los intentos.", status: :see_other
    else
      redirect_to partida_path(@partida), alert: "Respuesta incorrecta. ¡Probá de nuevo!", status: :see_other
    end
  end

  def pedir_pista
    if @partida.pedir_pista!
      redirect_to partida_path(@partida), status: :see_other
    else
      redirect_to partida_path(@partida), alert: "No quedan más pistas.", status: :see_other
    end
  end

  def rendirse
    @partida.rendirse!
    redirect_to partida_path(@partida), status: :see_other
  end

  private

  # Solo sus propias partidas, y solo si siguen en curso.
  def set_partida_en_curso
    @partida = jugador_actual.partidas.find(params.expect(:id))
    redirect_to partida_path(@partida), alert: "Esta partida ya terminó.", status: :see_other unless @partida.en_curso?
  end
end
