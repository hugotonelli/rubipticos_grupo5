class CalculoDePuntos
  # puntos = base × tiempo × pistas × racha, redondeado. Un críptico resuelto da como mínimo 10.
  PUNTOS_MINIMOS = 10
  FACTOR_TIEMPO_MINIMO = 0.25
  FACTOR_RACHA_MAXIMO = 1.5

  # Cada pista resta 0,2.
  FACTORES_PISTAS = {
    0 => 1.0,
    1 => 0.8,
    2 => 0.6,
    3 => 0.4,
    4 => 0.2
  }.freeze

  def self.call(puntos_tipo:, multiplicador:, segundos:, tiempo_referencia:, pistas:, racha:)
    new(puntos_tipo:, multiplicador:, segundos:, tiempo_referencia:, pistas:, racha:).call
  end

  def initialize(puntos_tipo:, multiplicador:, segundos:, tiempo_referencia:, pistas:, racha:)
    @puntos_tipo = puntos_tipo
    @multiplicador = multiplicador
    @segundos = segundos.to_f
    @tiempo_referencia = tiempo_referencia
    @pistas = pistas
    @racha = racha
  end

  def call
    base = @puntos_tipo * @multiplicador
    puntos = base * factor_tiempo * FACTORES_PISTAS.fetch(@pistas) * factor_racha

    [ puntos.round, PUNTOS_MINIMOS ].max
  end

  private

  # Dentro del tiempo de referencia vale 1; si tarda más, referencia ÷ tiempo, nunca menos de 0,25.
  def factor_tiempo
    return 1.0 if @segundos <= @tiempo_referencia

    [ @tiempo_referencia / @segundos, FACTOR_TIEMPO_MINIMO ].max
  end

  # Cada día de racha suma 0,05, hasta 1,5.
  def factor_racha
    [ 1 + (@racha * 0.05), FACTOR_RACHA_MAXIMO ].min
  end
end
