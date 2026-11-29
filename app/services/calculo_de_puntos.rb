class CalculoDePuntos

  # TODO: Agregar tests

  # El factor podría ser calculado como 1 - (pistas * 0.2), pero este hash simplifica el código.
  FACTOR_TIEMPO_MINIMO = Float(0.25)

  FACTORES_PISTAS = {
    0 => Float(1),
    1 => Float(0.8),
    2 => Float(0.6),
    3 => Float(0.4),
    4 => Float(0.2)
  }

  FACTOR_RACHA_MAXIMO = Float(1.5)

  def self.call(puntos_tipo, multiplicador_dificultad, tiempo_inicio, tiempo_fin, tiempo_referencia, pistas_usadas, dias_racha)
    new(puntos_tipo, multiplicador_dificultad, tiempo_inicio, tiempo_fin, tiempo_referencia, pistas_usadas, dias_racha).call
  end

  def initialize(puntos_tipo, multiplicador_dificultad, tiempo_inicio, tiempo_fin, tiempo_referencia, pistas_usadas, dias_racha)
    @puntos_tipo = puntos_tipo
    @multiplicador_dificultad = multiplicador_dificultad
    @tiempo_inicio = tiempo_inicio
    @tiempo_fin = tiempo_fin
    @tiempo_referencia = tiempo_referencia
    @pistas_usadas = pistas_usadas
    @dias_racha = dias_racha
  end

  def call
    Rails.logger.debug "Comienza el cálculo de puntos"
    # Base
    base = @puntos_tipo * @multiplicador_dificultad
    Rails.logger.debug "base (#{base}) = puntos tipo (#{@puntos_tipo}) * multiplicador dificultad (#{@multiplicador_dificultad})"

    # Factor de tiempo
    # El resultado de la resta de fin - inicio ya está en segundos
    tiempo_final = (@tiempo_fin - @tiempo_inicio).to_f
    Rails.logger.debug "tiempo final (#{tiempo_final} segundos); tiempo referencia (#{@tiempo_referencia} segundos)"

    if tiempo_final <= @tiempo_referencia
      factor_tiempo = Float(1)
    else
      factor_tiempo = @tiempo_referencia / tiempo_final
    end

    factor_tiempo = FACTOR_TIEMPO_MINIMO if factor_tiempo < FACTOR_TIEMPO_MINIMO
    Rails.logger.debug "factor tiempo (#{factor_tiempo})"

    # Factor de pistas
    Rails.logger.debug "pistas usadas (#{@pistas_usadas})"
    factor_pistas = FACTORES_PISTAS[@pistas_usadas]
    Rails.logger.debug "factor pistas (#{factor_pistas})"

    # Factor de racha
    Rails.logger.debug "días racha (#{@dias_racha})"
    factor_racha = 1 + (@dias_racha * Float(0.05))
    factor_racha = FACTOR_RACHA_MAXIMO if factor_racha > FACTOR_RACHA_MAXIMO
    Rails.logger.debug "factor racha (#{factor_racha})"

    # puntos = base * tiempo * pistas * racha
    puntos = base * factor_tiempo * factor_pistas * factor_racha
    Rails.logger.debug "puntos = #{base} * #{factor_tiempo} * #{factor_pistas} * #{factor_racha}"
    Rails.logger.debug "Puntos sin redondeo: #{puntos}"
    puntos = puntos.round
    Rails.logger.debug "Puntos finales: #{puntos}"
    return puntos
  end
end