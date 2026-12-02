module Admin
  module PuntajesHelper
    # 2.0 => "×2"; 1.5 => "×1,5".
    def multiplicador_legible(multiplicador)
      "×#{number_with_precision(multiplicador, precision: 2, strip_insignificant_zeros: true)}"
    end
  end
end
