# Si el nombre está tomado, propone Pedrito_2, Pedrito_3... sin pasarse de 20 caracteres.
class SugeridorDeNombre
  LARGO_MAXIMO = 20

  def self.call(nombre)
    new(nombre).call
  end

  def initialize(nombre)
    @nombre = nombre.to_s.strip
  end

  def call
    (2..).each do |numero|
      sufijo = "_#{numero}"
      candidato = "#{@nombre.first(LARGO_MAXIMO - sufijo.length)}#{sufijo}"
      return candidato unless Jugador.nombre_tomado?(candidato)
    end
  end
end
