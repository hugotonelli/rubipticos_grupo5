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
    @partida.increment(:intentos)
    criptico = @partida.criptico
    es_respuesta_correcta = ComparadorDeRespuestaCorrecta.call(@respuesta_intento, criptico.respuesta)

    Partida.transaction do
      if es_respuesta_correcta
        # Primero se suma el día a la racha: el puntaje usa la racha contando hoy.
        @jugador.registrar_dia_jugado
        puntos = CalculoDePuntos.call(criptico.tipo.puntos, criptico.dificultad.multiplicador, @partida.iniciada_at, @hora_intento, criptico.dificultad.tiempo, @partida.pistas_usadas, @jugador.racha_actual)
        @partida.assign_attributes(estado: :resuelta, puntos: puntos, finalizada_at: @hora_intento)
      end

      @partida.save!
    end

    es_respuesta_correcta
  end
end
