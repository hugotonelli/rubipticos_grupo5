# Centraliza en un service el checkeo de si la respuesta del intento del usuario es correcta.
class ComparadorDeRespuestaCorrecta
  def self.call(respuesta_intento, respuesta_criptico)
    new(respuesta_intento, respuesta_criptico).call
  end

  def initialize(respuesta_intento, respuesta_criptico)
    @respuesta_intento = NormalizadorDeTexto.call(respuesta_intento).squish
    @respuesta_criptico = NormalizadorDeTexto.call(respuesta_criptico).squish
  end

  def call
    # Devuelve true si la respuesta normalizada coincide
    return @respuesta_intento == @respuesta_criptico
  end
end