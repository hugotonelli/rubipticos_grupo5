class RealizarIntento
  # Centraliza el intento en un servicio. La llamada a `call` devuelve si acertó o no.
  def self.call(respuesta_intento, partida, hora_intento, jugador)
    new(respuesta_intento, partida, hora_intento, jugador).call
  end

  def initialize(respuesta_intento, partida, hora_intento, jugador)
    @respuesta_intento = respuesta_intento
    @partida = partida
    @hora_intento = hora_intento
    @jugador = jugador
  end

  def call
    es_respuesta_correcta = false

    # with_lock: dos intentos a la vez se procesan de a uno, así no se pasa de 5.
    @partida.with_lock do
      next unless @partida.en_curso? && @partida.quedan_intentos?

      @partida.increment(:intentos)
      criptico = @partida.criptico
      es_respuesta_correcta = ComparadorDeRespuestaCorrecta.call(@respuesta_intento, criptico.respuesta)

      if es_respuesta_correcta
        # Primero se suma el día a la racha: el puntaje usa la racha contando hoy.
        @jugador.registrar_dia_jugado
        puntos = CalculoDePuntos.call(criptico.tipo.puntos, criptico.dificultad.multiplicador, @partida.iniciada_at, @hora_intento, criptico.dificultad.tiempo, @partida.pistas_usadas, @jugador.racha_actual)
        @partida.assign_attributes(estado: :resuelta, puntos: puntos, finalizada_at: @hora_intento)
      elsif !@partida.quedan_intentos?
        # Agotó los 5 intentos: termina como si se hubiera rendido (0 puntos, se muestra la respuesta).
        @partida.assign_attributes(estado: :rendida, puntos: 0, finalizada_at: @hora_intento)
      end

      @partida.save!
    end

    es_respuesta_correcta
  end
end
