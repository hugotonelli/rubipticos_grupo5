# Flujo de partida del sitio público (escrito a mano, no es un ABM):
#   new    → elegir dificultad; con ?dificultad=… muestra el botón «Jugar»
#   create → «Jugar»: asigna el críptico al azar y arranca el reloj (IniciadorDePartida)
#   show   → la partida: enunciado y enumeración (nunca la respuesta antes de terminar)
#
# TODO: intentos, pistas, rendirse y resolver.
class PartidasController < ApplicationController
  allow_unauthenticated_access
  before_action :requerir_jugador
  before_action :requerir_partida_en_curso, only: [:intentar, :mostrar_pista, :rendirse]

  def new
    # Si dejó una partida abierta, la retoma.
    en_curso = jugador_actual.partida_en_curso
    return redirect_to partida_path(en_curso) if en_curso

    @dificultad = Dificultad.find_by(nombre: params[:dificultad])
    @dificultades = Dificultad.order(:multiplicador)
    # Antes de mostrar «Jugar», se verifica que le queden crípticos de esa dificultad.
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
    # Solo sus propias partidas: la de otro jugador da 404.
    # TODO: Arreglar ActiveRecord::RecordNotFound cuando se pasa un id que no existe
    @partida = jugador_actual.partidas.includes(criptico: %i[tipo dificultad]).find(params.expect(:id))
    @criptico = @partida.criptico
    @enunciado_a_mostrar = @criptico.enunciado
    @pistas_a_mostrar = Array.new

    # TODO: Refactor a un lugar mejor?
    @pistas_a_mostrar << "Tipo de críptico: #{@criptico.tipo.to_s}" if @partida.pistas_usadas > 0

    # TODO: Mejorar para evitar problemas si un substring matchea con un tag ya aplicado.
    if @partida.pistas_usadas > 1
      logger.debug "Definiciones: #{@criptico.definiciones.to_s}"
      @criptico.definiciones.each do |definicion|
        @enunciado_a_mostrar.gsub!(definicion, "<mark>#{definicion}</mark>")
      end
    end

    if @partida.pistas_usadas > 2
      logger.debug "Indicadores: #{@criptico.indicadores.to_s}"
      @criptico.indicadores.each do |indicador|
        @enunciado_a_mostrar.gsub!(indicador, "<em>#{indicador}</em>")
      end

      logger.debug "Materiales: #{@criptico.materiales.to_s}"
      @criptico.materiales.each do |material|
        @enunciado_a_mostrar.gsub!(material, "<strong>#{material}</strong>")
      end
    end

    @pistas_a_mostrar << "Ayuda: #{@criptico.ayuda.to_s}" if @partida.pistas_usadas > 3
  end

  # Intentar, rendirse y mostrar pista modifican la partida. Son post, pero implementados custom.
  def intentar
    # Antes de procesar me quedo en qué momento llegó el intento, por si es la respuesta correcta.
    hora_intento = Time.current

    # TODO: Definir si el usuario debe obligatoriamente rendirse si no quedan intentos.
    return redirect_to partidas_path, alert: "Mala suerte! Ya no quedan intentos." if !@partida.quedan_intentos?

    acierto = RealizarIntento.call(params[:respuesta], @partida, hora_intento, jugador_actual)

    # TODO: Llevar a alguna pantalla mejor si fue correcta
    return redirect_to new_partida_path, notice: "Acertaste! Sumaste #{@partida.puntos} puntos. Felicitaciones!" if acierto
    return redirect_to partidas_path, alert: "Respuesta incorrecta. Ya no quedan intentos." if !@partida.quedan_intentos?
    redirect_to partidas_path, alert: "Respuesta incorrecta. Intentá nuevamente!"
  end

  def mostrar_pista
    return redirect_to partidas_path, alert: "No quedan más pistas." if !@partida.quedan_pistas?

    @partida.increment!(:pistas_usadas)
    redirect_to partidas_path, notice: "Nueva pista!"
  end

  def rendirse
    @partida.update!(estado: :rendida, puntos: 0, finalizada_at: Time.current)
    redirect_to partidas_path, notice: "Qué pena! Mejor suerte la próxima!"
  end

  private
  def requerir_partida_en_curso
    @partida = jugador_actual.partida_en_curso
    return redirect_to new_partida_path, alert: "No hay partida en curso." if !@partida
  end
end
