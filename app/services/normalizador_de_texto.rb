# Sin tildes, sin mayúsculas, sin espacios ni signos. La Ñ se distingue de la N.
class NormalizadorDeTexto
  def self.call(texto)
    new(texto).call
  end

  def initialize(texto)
    @texto = texto.to_s
  end

  def call
    @texto.upcase.tr("ÁÉÍÓÚÜ", "AEIOUU").gsub(/[^A-Z0-9Ñ]/, "")
  end
end
