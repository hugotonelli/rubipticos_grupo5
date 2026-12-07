module Admin
  module PuntajesHelper
    def multiplicador_legible(multiplicador)
      "×#{number_with_precision(multiplicador, precision: 2, strip_insignificant_zeros: true)}"
    end
  end
end
