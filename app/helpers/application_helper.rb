module ApplicationHelper
  # Segundos en minutos y segundos, o un guion si no hay dato.
  def duracion(segundos)
    return "—" if segundos.nil?

    minutos, resto = segundos.divmod(60)
    minutos.positive? ? "#{minutos} min #{resto} s" : "#{resto} s"
  end

  def porcentaje(valor)
    valor.nil? ? "—" : "#{valor} %"
  end

  # 1 => "1 día"; 4 => "4 días".
  def dias(cantidad)
    cantidad == 1 ? "1 día" : "#{cantidad} días"
  end
end
