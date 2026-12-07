# Compara la respuesta del jugador con la del críptico, normalizadas.
class ComparadorDeRespuestaCorrecta
  def self.call(respuesta_intento, respuesta_criptico)
    new(respuesta_intento, respuesta_criptico).call
  end

  def initialize(respuesta_intento, respuesta_criptico)
    @respuesta_intento = NormalizadorDeTexto.call(respuesta_intento)
    @respuesta_criptico = NormalizadorDeTexto.call(respuesta_criptico)
  end

  def call
    @respuesta_intento == @respuesta_criptico
  end
end
