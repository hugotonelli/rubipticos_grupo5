# Flujo de partida del sitio público (escrito a mano, no es un ABM):
#   new    → elegir dificultad; con ?dificultad=… muestra el botón «Jugar»
#   create → «Jugar»: asigna el críptico al azar y arranca el reloj (IniciadorDePartida)
#   show   → la partida: enunciado y enumeración (nunca la respuesta antes de terminar)
#
# TODO: intentos, pistas, rendirse y resolver.
class PartidasController < ApplicationController
  allow_unauthenticated_access
  before_action :requerir_jugador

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
    @partida = jugador_actual.partidas.includes(criptico: %i[tipo dificultad]).find(params.expect(:id))
    @criptico = @partida.criptico
  end

  # Intentar, rendirse y mostrar pista modifican la partida. Son post, pero implementados custom.
  # TODO: Mover lógica a service para reducir complejidad del controller
  def intentar
    # Antes de procesar me quedo en qué momento llegó el intento, por si es la respuesta correcta.
    hora_intento = Time.current

    en_curso = jugador_actual.partida_en_curso
    return redirect_to new_partida_path, alert: "No hay partida en curso." if !en_curso

    # TODO: Definir si el usuario debe obligatoriamente rendirse si no quedan intentos.
    return redirect_to partidas_path, alert: "Mala suerte! Ya no quedan intentos." if !en_curso.quedan_intentos?

    en_curso.increment(:intentos)

    criptico = en_curso.criptico
    es_respuesta_correcta = ComparadorDeRespuestaCorrecta.call(params[:respuesta], criptico.respuesta)

    if es_respuesta_correcta
      puntos = CalculoDePuntos.call(criptico.tipo.puntos, criptico.dificultad.multiplicador, en_curso.iniciada_at, hora_intento, criptico.dificultad.tiempo, en_curso.pistas_usadas, jugador_actual.racha_vigente)
      en_curso.update(estado: :resuelta, puntos: puntos, finalizada_at: hora_intento)
    end

    en_curso.save

    # TODO: Actualizar racha si respuesta fue correcta? o alcanza con intentar/rendirse?

    # TODO: Llevar a alguna pantalla mejor con puntaje y mostrar mensaje de éxito con puntaje si fue correcta
    return redirect_to new_partida_path, notice: "Acertaste! Sumaste #{puntos} puntos. Felicitaciones!" if es_respuesta_correcta
    return redirect_to partidas_path, alert: "Respuesta incorrecta. Ya no quedan intentos." if !en_curso.quedan_intentos?
    return redirect_to partidas_path, alert: "Respuesta incorrecta. Intentá nuevamente!"
  end
end
