# Empieza una partida con un críptico al azar de la dificultad elegida que el jugador no jugó.
# Se asigna al apretar «Jugar», así no hay que guardar nada en el navegador mientras elige.
class IniciadorDePartida
  def self.call(jugador:, dificultad:)
    new(jugador: jugador, dificultad: dificultad).call
  end

  def initialize(jugador:, dificultad:)
    @jugador = jugador
    @dificultad = Dificultad.find_by(nombre: dificultad)
  end

  def call
    # Si dejó una partida abierta, se retoma esa en lugar de empezar otra.
    en_curso = @jugador.partida_en_curso
    return en_curso if en_curso

    partida = Partida.new(jugador: @jugador, estado: :en_curso)
    criptico = criptico_al_azar

    if @dificultad.nil?
      partida.errors.add(:base, "Elegí una dificultad.")
    elsif criptico.nil?
      partida.errors.add(:base, "Ya jugaste todos los crípticos de dificultad #{@dificultad}. ¡Probá otra!")
    else
      partida.criptico = criptico
      partida.iniciada_at = Time.current
      partida.save
    end
    partida
  rescue ActiveRecord::RecordNotUnique
    # Dos «Jugar» a la vez (otra pestaña): la base rechaza la segunda y se retoma la primera.
    Partida.en_curso.find_by(jugador: @jugador) || partida
  end

  private

  def criptico_al_azar
    return if @dificultad.nil?

    Criptico.find_by(id: Criptico.disponibles_para(@jugador, @dificultad).pluck(:id).sample)
  end
end
