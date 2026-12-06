# Procesa un intento de respuesta. Devuelve true si acertó.
class RealizarIntento
  def self.call(partida:, respuesta:, hora:)
    new(partida: partida, respuesta: respuesta, hora: hora).call
  end

  def initialize(partida:, respuesta:, hora:)
    @partida = partida
    @respuesta = respuesta
    @hora = hora
  end

  def call
    acierto = false

    # with_lock: dos intentos a la vez se procesan de a uno, así no se pasa de 5.
    @partida.with_lock do
      next unless @partida.en_curso? && @partida.quedan_intentos?

      @partida.increment(:intentos)
      criptico = @partida.criptico
      acierto = ComparadorDeRespuestaCorrecta.call(@respuesta, criptico.respuesta)

      if acierto
        # Primero se suma el día a la racha: el puntaje usa la racha contando hoy.
        jugador = @partida.jugador
        jugador.registrar_dia_jugado
        puntos = CalculoDePuntos.call(
          puntos_tipo: criptico.tipo.puntos,
          multiplicador: criptico.dificultad.multiplicador,
          segundos: @hora - @partida.iniciada_at,
          tiempo_referencia: criptico.dificultad.tiempo,
          pistas: @partida.pistas_usadas,
          racha: jugador.racha_actual
        )
        @partida.assign_attributes(estado: :resuelta, puntos: puntos, finalizada_at: @hora)
      elsif !@partida.quedan_intentos?
        # Agotó los intentos: termina como si se hubiera rendido.
        @partida.assign_attributes(estado: :rendida, puntos: 0, finalizada_at: @hora)
      end

      @partida.save!
    end

    acierto
  end
end
